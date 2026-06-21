import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'audio_service.dart';

/// Notification service for Halo Alert system
///
/// Handles:
/// - FCM token registration
/// - Push notification reception (foreground, background, terminated)
/// - Local notifications for foreground alerts
/// - Alert sound playback
class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  /// Initialize FCM and request permissions
  ///
  /// Call this once at app startup in main()
  static Future<void> initialize() async {
    if (_initialized) {
      debugPrint('[NotificationService] Already initialized');
      return;
    }

    try {
      // Request notification permissions (iOS requires explicit prompt)
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('[NotificationService] Notification permissions granted');
      } else {
        debugPrint(
            '[NotificationService] Notification permissions denied: ${settings.authorizationStatus}');
        return;
      }

      // Initialize local notifications for foreground alerts
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      // Pre-create Android notification channels so background FCM messages
      // are shown by the OS even when the app is closed (Android 8+ drops
      // notifications if the referenced channel doesn't exist yet).
      if (Platform.isAndroid) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'flare_alerts',
              'Flare Alerts',
              description: 'Critical stolen vehicle proximity alerts',
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
            ),
          );
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'amber_alerts',
              'Amber Alerts',
              description: 'Stolen vehicle proximity alerts',
              importance: Importance.high,
              playSound: true,
            ),
          );
          debugPrint('[NotificationService] Android notification channels registered');
        }
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages (app minimized but not terminated)
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

      // Get and store FCM token
      await _registerFCMToken();

      // Listen for token refresh
      _fcm.onTokenRefresh.listen(_onTokenRefresh);

      // Re-register token whenever auth state changes (covers the case where
      // initialize() runs before Firebase Auth restores the persisted session)
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          _registerFCMToken();
        }
      });

      _initialized = true;
      debugPrint('[NotificationService] Initialization complete');
    } catch (e) {
      debugPrint('[NotificationService] Initialization failed: $e');
    }
  }

  /// Register FCM token to Firestore for this user
  static Future<void> _registerFCMToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('[NotificationService] No authenticated user, skipping token registration');
        return;
      }

      final token = await _fcm.getToken();
      if (token == null) {
        debugPrint('[NotificationService] Failed to get FCM token');
        return;
      }

      // Store token in Firestore
      await FirebaseFirestore.instance
          .collection('fcm_tokens')
          .doc(user.uid)
          .set({
        'token': token,
        'platform': defaultTargetPlatform.name,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('[NotificationService] FCM token registered: ${token.substring(0, 20)}...');
    } catch (e) {
      debugPrint('[NotificationService] Failed to register FCM token: $e');
    }
  }

  /// Handle token refresh (FCM tokens can expire/change)
  static Future<void> _onTokenRefresh(String newToken) async {
    debugPrint('[NotificationService] FCM token refreshed');
    await _registerFCMToken();
  }

  /// Route notifier — set when user taps a notification.
  /// Consumed by MainNavigationScreen via addListener so it works even when
  /// the screen is already mounted (background & foreground tap cases).
  static final ValueNotifier<String?> routeNotifier = ValueNotifier(null);

  /// Handle foreground messages (app is open and visible)
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('[NotificationService] Foreground message received: ${message.notification?.title}');

    final data = message.data;
    final notification = message.notification;
    final type = data['type'];
    final vehicleId = data['vehicleId'];

    switch (type) {
      case 'halo_alert':
        await AudioService.playHaloAlert();
        await showLocalNotification(
          title: notification?.title ?? 'Flare Alert — Stolen vehicle nearby',
          body: notification?.body ?? 'A stolen vehicle was detected near you. Tap to help.',
          payload: '$type|${vehicleId ?? ''}',
          channelId: 'flare_alerts',
        );
        break;

      case 'amber_alert':
        await showLocalNotification(
          title: notification?.title ?? 'Trackr Network Alert',
          body: notification?.body ?? 'Stolen vehicle reported close by.',
          payload: '$type|${vehicleId ?? ''}',
          channelId: 'amber_alerts',
        );
        break;

      case 'awareness_alert':
        await showLocalNotification(
          title: notification?.title ?? 'Trackr — Heads up',
          body: notification?.body ?? 'A stolen vehicle has been reported in your area.',
          payload: '$type|${vehicleId ?? ''}',
          channelId: 'amber_alerts',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
        break;

      default:
        if (notification != null) {
          await showLocalNotification(
            title: notification.title ?? 'Trackr',
            body: notification.body ?? '',
            payload: vehicleId,
          );
        }
    }
  }

  /// Handle notification tap (app was backgrounded/terminated, user tapped notification)
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    debugPrint('[NotificationService] Background message opened: ${message.notification?.title}');

    final type = message.data['type'];
    final vehicleId = message.data['vehicleId'];

    if (vehicleId == null) return;

    switch (type) {
      case 'halo_alert':
        routeNotifier.value = '/halo-alert?vehicleId=$vehicleId';
        break;
      case 'amber_alert':
        routeNotifier.value = '/amber-alert?vehicleId=$vehicleId';
        break;
      case 'awareness_alert':
        routeNotifier.value = '/active-alerts';
        break;
    }

    debugPrint('[NotificationService] Route notifier set: ${routeNotifier.value}');
  }

  /// Show a local notification (for foreground alerts)
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = 'flare_alerts',
    Importance importance = Importance.max,
    Priority priority = Priority.high,
  }) async {
    final Color channelColor = channelId == 'amber_alerts'
        ? const Color(0xFFFF2D6E) // Trackr primary
        : const Color(0xFFE0371C); // Trackr ember (critical)

    final String channelName = channelId == 'amber_alerts'
        ? 'Amber Alerts'
        : 'Flare Alerts';

    final String channelDesc = channelId == 'amber_alerts'
        ? 'Stolen vehicle proximity alerts (amber & awareness tiers)'
        : 'Critical stolen vehicle proximity alerts';

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: importance,
      priority: priority,
      playSound: true,
      enableVibration: true,
      color: channelColor,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      channelId.hashCode, // Different ID per channel so they don't replace each other
      title,
      body,
      details,
      payload: payload,
    );

    debugPrint('[NotificationService] Local notification shown: $title');
  }

  /// Handle notification tap (user tapped a local notification while app was foreground)
  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('[NotificationService] Notification tapped with payload: ${response.payload}');

    final payload = response.payload;
    if (payload == null) return;

    // Payload format: "type|vehicleId" or just vehicleId (legacy)
    final parts = payload.split('|');
    final type = parts.length == 2 ? parts[0] : 'halo_alert';
    final vehicleId = parts.length == 2 ? parts[1] : payload;

    switch (type) {
      case 'halo_alert':
        routeNotifier.value = '/halo-alert?vehicleId=$vehicleId';
        break;
      case 'amber_alert':
        routeNotifier.value = '/amber-alert?vehicleId=$vehicleId';
        break;
      case 'awareness_alert':
        routeNotifier.value = '/active-alerts';
        break;
      default:
        routeNotifier.value = '/active-alerts';
    }

    debugPrint('[NotificationService] Route notifier set from tap: ${routeNotifier.value}');
  }

  /// Manually trigger a test Halo Alert notification (for debugging)
  static Future<void> sendTestHaloAlert() async {
    await showLocalNotification(
      title: 'Flare Alert — Stolen vehicle nearby',
      body: 'ABC-1234 · Toyota Corolla · Tap to report a sighting',
      payload: 'test_vehicle_id',
    );
    await AudioService.playHaloAlert();
  }
}

/// Background message handler (must be top-level function)
///
/// This handles FCM messages when the app is completely terminated.
/// Call this in main.dart before runApp():
///
/// ```dart
/// FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
/// ```
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM Background] Message received: ${message.notification?.title}');

  // Cannot show UI here — the pending route is stored in NotificationService.pendingRoute
  // and consumed when the app next opens. The FCM payload already wrote the alert to
  // user_alerts/{userId}/alerts via the Cloud Function, so no local storage needed.
  final type = message.data['type'];
  debugPrint('[FCM Background] Alert type: $type (will route on next app open)');
}
