# Halo Alert on Firebase Free Tier (Spark Plan)

## ✅ What Works Without Upgrading

You can implement **90% of Halo Alert functionality** on the free tier by moving all logic to the **client-side** (Flutter app).

### Client-Side Architecture

Instead of Cloud Functions triggering notifications, each user's app:
1. **Monitors their own location** (already implemented in ProximityService)
2. **Queries Firestore** for nearby stolen vehicles (using geohash indexes)
3. **Triggers local notifications** when within 20m
4. **Sends alerts to vehicle owners** via Firestore documents (not FCM)

---

## 🔧 Changes Needed

### Change 1: Remove Cloud Functions Dependency

**What we skip:**
- ❌ Cloud Functions (requires Blaze plan)
- ❌ Server-side FCM push notifications

**What we use instead:**
- ✅ Firestore real-time listeners (free tier: 50k reads/day)
- ✅ Local notifications (no server needed)
- ✅ Client-side proximity detection
- ✅ Firestore documents for owner alerts

---

### Change 2: Modify Vehicle Owner Notification System

Instead of FCM push notifications from Cloud Functions, use **Firestore listeners**.

**Current flow (requires Blaze):**
```
Vehicle stolen → Cloud Function → FCM → Push notification
```

**Free tier flow:**
```
Vehicle stolen → Firestore document → Real-time listener → Local notification
```

---

## 📝 Implementation Steps (Free Tier)

### Step 1: Mark Vehicle as Stolen (Already Works)

When user marks vehicle as stolen in the app:

**Create document in `stolen_vehicles` collection:**

```dart
// In your vehicle service
Future<void> markVehicleAsStolen(String vehicleId) async {
  final vehicle = await getVehicle(vehicleId);
  final user = FirebaseAuth.instance.currentUser!;

  // Create stolen vehicle document
  await FirebaseFirestore.instance
      .collection('stolen_vehicles')
      .doc(vehicleId)
      .set({
    'vehicleId': vehicleId,
    'ownerId': user.uid,
    'vin': vehicle.vin,
    'licensePlate': vehicle.licensePlate,
    'make': vehicle.make,
    'model': vehicle.model,
    'year': vehicle.year,
    'color': vehicle.color,
    'lastSeenLocation': GeoPoint(vehicle.latitude, vehicle.longitude),
    'geohash': GeohashHelper.generateGeohashFromCoordinates(
      vehicle.latitude,
      vehicle.longitude
    ),
    'reportedDate': FieldValue.serverTimestamp(),
    'status': 'active',
    'photoURL': vehicle.photoURL ?? '',
    'description': 'Reported stolen by owner',
  });

  // Update vehicle status
  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('vehicles')
      .doc(vehicleId)
      .update({'status': 'stolen'});
}
```

---

### Step 2: ProximityService Monitors Nearby Stolen Vehicles (Already Implemented)

Your `ProximityService` already does this! No changes needed.

When a stolen vehicle is detected within 20m:
- ✅ Local notification plays
- ✅ Siren sound plays
- ✅ Alert stored in user's Firestore alerts

---

### Step 3: Notify Vehicle Owner via Firestore

Instead of FCM, create an alert document that the owner's app will pick up via real-time listener.

**Modify ProximityService._triggerHaloAlert():**

```dart
static Future<void> _triggerHaloAlert(
  String vehicleId,
  Map<String, dynamic> vehicleData,
  double distance,
) async {
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    debugPrint('[ProximityService] 🚨 HALO ALERT TRIGGERED for vehicle $vehicleId');

    // Show local notification to witness
    await NotificationService._showLocalNotification(
      title: '⚠️ HALO ALERT • STOLEN VEHICLE NEARBY',
      body: '${vehicleData['licensePlate']} • ${vehicleData['make']} ${vehicleData['model']} • ${distance.toStringAsFixed(0)}m away',
      payload: vehicleId,
    );

    // Play alert sound
    await AudioService.playHaloAlert();

    // Store alert in witness's Firestore
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('alerts')
        .add({
      'type': 'halo_alert',
      'vehicleId': vehicleId,
      'vin': vehicleData['vin'],
      'licensePlate': vehicleData['licensePlate'],
      'make': vehicleData['make'],
      'model': vehicleData['model'],
      'distance': distance,
      'lastSeenLocation': vehicleData['lastSeenLocation'],
      'severity': 'critical',
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 🆕 NOTIFY VEHICLE OWNER VIA FIRESTORE (not FCM)
    final ownerId = vehicleData['ownerId'];
    if (ownerId != null && ownerId != user.uid) {
      await _firestore
          .collection('users')
          .doc(ownerId)
          .collection('alerts')
          .add({
        'type': 'sighting',
        'vehicleId': vehicleId,
        'licensePlate': vehicleData['licensePlate'],
        'make': vehicleData['make'],
        'model': vehicleData['model'],
        'distance': distance,
        'location': vehicleData['lastSeenLocation'],
        'reportedByName': 'Community Member', // or user.displayName
        'severity': 'high',
        'title': 'Your Stolen Vehicle Was Spotted!',
        'message': 'A Trackr user detected your ${vehicleData['make']} ${vehicleData['model']} nearby',
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      debugPrint('[ProximityService] Notified owner $ownerId via Firestore alert');
    }
  } catch (e) {
    debugPrint('[ProximityService] Failed to trigger Halo Alert: $e');
  }
}
```

---

### Step 4: Add Real-Time Alert Listener in App

When the app starts, listen for new alerts in the user's `alerts` subcollection.

**Create:** `lib/services/alert_listener_service.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'notification_service.dart';
import 'audio_service.dart';

/// Real-time listener for user alerts (Firestore-based notifications)
///
/// This replaces Cloud Functions + FCM for the free tier.
/// Listens to users/{userId}/alerts collection and shows notifications.
class AlertListenerService {
  static StreamSubscription<QuerySnapshot>? _alertSubscription;
  static DateTime _lastAlertTime = DateTime.now();

  /// Start listening for new alerts
  static Future<void> startListening() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('[AlertListener] No user logged in, cannot start listening');
      return;
    }

    // Listen to alerts created in the last 5 seconds (avoid triggering old alerts)
    _lastAlertTime = DateTime.now().subtract(const Duration(seconds: 5));

    _alertSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('alerts')
        .where('isRead', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .listen((snapshot) {
      _handleAlertChanges(snapshot);
    });

    debugPrint('[AlertListener] Started listening for alerts (user: ${user.uid})');
  }

  /// Stop listening for alerts
  static Future<void> stopListening() async {
    await _alertSubscription?.cancel();
    _alertSubscription = null;
    debugPrint('[AlertListener] Stopped listening for alerts');
  }

  /// Handle new alerts from Firestore
  static Future<void> _handleAlertChanges(QuerySnapshot snapshot) async {
    for (final change in snapshot.docChanges) {
      if (change.type == DocumentChangeType.added) {
        final alert = change.doc.data() as Map<String, dynamic>;
        final timestamp = (alert['timestamp'] as Timestamp?)?.toDate();

        // Only show notification for alerts created AFTER we started listening
        // (prevents showing old alerts when app opens)
        if (timestamp == null || timestamp.isBefore(_lastAlertTime)) {
          continue;
        }

        final alertType = alert['type'] as String?;

        if (alertType == 'sighting') {
          // Vehicle owner receiving sighting notification
          await _showSightingAlert(alert);
        } else if (alertType == 'halo_alert') {
          // Witness receiving proximity alert (already shown by ProximityService)
          // This is redundant but kept for consistency
          debugPrint('[AlertListener] Halo alert already shown by ProximityService');
        }
      }
    }
  }

  /// Show notification for vehicle sighting
  static Future<void> _showSightingAlert(Map<String, dynamic> alert) async {
    try {
      debugPrint('[AlertListener] 🚨 Vehicle sighting alert received!');

      // Play alert sound
      await AudioService.playHaloAlert();

      // Show local notification
      await NotificationService._showLocalNotification(
        title: '🚨 Your Stolen Vehicle Was Spotted!',
        body: '${alert['licensePlate']} • ${alert['make']} ${alert['model']} detected by community member',
        payload: alert['vehicleId'],
      );
    } catch (e) {
      debugPrint('[AlertListener] Failed to show sighting alert: $e');
    }
  }
}
```

---

### Step 5: Initialize Alert Listener in Main.dart

**Update:** `lib/main.dart`

```dart
// Add import
import 'services/alert_listener_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Halo Alert notification system (local only)
  try {
    await NotificationService.initialize();
    debugPrint('[Main] Halo Alert notification system initialized');
  } catch (e) {
    debugPrint('[Main] Failed to initialize notifications: $e');
  }

  // ... rest of main()
}
```

**Update:** `lib/screens/main_navigation_screen.dart`

```dart
import 'package:trackr/services/proximity_service.dart';
import 'package:trackr/services/alert_listener_service.dart';

@override
void initState() {
  super.initState();

  // Start Halo Alert proximity monitoring
  WidgetsBinding.instance.addPostFrameCallback((_) {
    ProximityService.startMonitoring();
    AlertListenerService.startListening(); // 🆕 Listen for owner alerts
  });
}

@override
void dispose() {
  ProximityService.stopMonitoring();
  AlertListenerService.stopListening(); // 🆕 Stop listening
  super.dispose();
}
```

---

## 📊 Free Tier Limitations & Workarounds

### Firestore Reads

**Free tier:** 50,000 reads/day

**Our usage:**
- Proximity checks: ~10 reads per check × 2 checks/min = 28,800 reads/day (single user)
- Alert listeners: ~100 reads/day

**Workaround:** Reduce proximity check frequency from 30s to 60s

```dart
// In proximity_service.dart
_periodicCheckTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
  // Check every 60 seconds instead of 30
```

---

### No Background Notifications

**Limitation:** When app is fully closed, you won't receive alerts.

**Workaround:** Use WorkManager (Android) for periodic background checks (requires battery optimization exemption)

---

### Owner Must Have App Open

**Limitation:** Vehicle owner only receives sighting alerts if app is open.

**Workaround:**
1. Encourage users to keep app in background
2. OR upgrade to Blaze plan later for FCM (costs ~$0-5/month for small apps)

---

## ✅ What You Get on Free Tier

- ✅ Real-time proximity detection (20m radius)
- ✅ Local notifications with siren sound
- ✅ Community-powered stolen vehicle reporting
- ✅ Sighting reports with photos
- ✅ Alert history in Firestore
- ✅ Owner notifications (when app is open/background)

## ❌ What You Don't Get (Until Blaze Upgrade)

- ❌ Push notifications when app is fully closed
- ❌ Cloud Functions automation
- ❌ Server-side geofencing

---

## 🚀 Implementation Checklist

- [x] ProximityService implemented (already done)
- [x] NotificationService implemented (already done)
- [x] AudioService implemented (already done)
- [x] Firestore rules deployed (already done)
- [x] Geohash indexes created (already done)
- [ ] Create AlertListenerService
- [ ] Update ProximityService._triggerHaloAlert() to notify owner via Firestore
- [ ] Initialize AlertListenerService in main_navigation_screen.dart
- [ ] Test: Mark vehicle stolen → App detects within 20m → Owner receives alert

---

## 💡 When to Upgrade to Blaze Plan

Upgrade when you need:
- Background push notifications (app fully closed)
- More than 50k Firestore reads/day
- Automated server-side logic
- Scale beyond ~100 active users

**Cost:** ~$0-5/month for <1000 users (free tier covers most usage)

---

## 🎯 Next Steps

1. I'll create the `AlertListenerService` for you
2. Update `ProximityService` to notify owner via Firestore
3. Wire up in `main_navigation_screen.dart`
4. Test the flow end-to-end

This gives you **fully functional Halo Alert** on the free tier!

Want me to implement these changes now?
