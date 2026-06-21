import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'notification_service.dart';

/// Proximity detection service for Halo Alert system
///
/// Monitors user location and triggers alerts when stolen vehicles
/// are detected within 20 meters radius.
class ProximityService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static bool _isMonitoring = false;
  static StreamSubscription<Position>? _locationSubscription;
  static Timer? _periodicCheckTimer;
  static const double _criticalRadiusMeters = 20;
  static const Duration _alertCooldown = Duration(minutes: 15);
  // Cooldown: track when each vehicleId was last alerted to prevent duplicates
  static final Map<String, DateTime> _lastAlertTimes = {};

  /// Start monitoring for nearby stolen vehicles
  ///
  /// This begins real-time location tracking and checks proximity
  /// every time location updates or every 30 seconds (whichever is more frequent)
  static Future<void> startMonitoring() async {
    if (_isMonitoring) {
      debugPrint('[ProximityService] Already monitoring');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('[ProximityService] No authenticated user, cannot start monitoring');
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[ProximityService] Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[ProximityService] Location permission permanently denied');
        return;
      }

      _isMonitoring = true;

      // Immediately sync current position so user_locations is fresh before
      // any server-side proximity check runs (prevents stale home-address distance)
      try {
        final initialPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        await _syncUserLocation(initialPosition);
        await _checkProximity(initialPosition);
      } catch (e) {
        debugPrint('[ProximityService] Initial position sync failed: $e');
      }

      // Listen to location updates
      _locationSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      ).listen((Position position) {
        _syncUserLocation(position);
        _checkProximity(position);
      });

      // Also check periodically every 30 seconds (in case location doesn't change)
      _periodicCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
        try {
          final position = await Geolocator.getCurrentPosition();
          _checkProximity(position);
        } catch (e) {
          debugPrint('[ProximityService] Periodic check failed: $e');
        }
      });

      debugPrint('[ProximityService] Monitoring started');
    } catch (e) {
      debugPrint('[ProximityService] Failed to start monitoring: $e');
      _isMonitoring = false;
    }
  }

  /// Stop monitoring for nearby stolen vehicles
  static Future<void> stopMonitoring() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    _isMonitoring = false;
    _lastAlertTimes.clear();
    debugPrint('[ProximityService] Monitoring stopped');
  }

  /// Check if any stolen vehicles are within 20m radius
  ///
  /// Uses geohash-based queries for efficiency, then filters by exact distance
  static Future<void> _checkProximity(Position userPosition) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Query stolen vehicles using geohash (approximate 50km radius, then filter)
      // GeoFlutterFire will handle the geohash logic
      final collectionRef = _firestore
          .collection('stolen_vehicles')
          .where('status', isEqualTo: 'active');

      // Get all active stolen vehicles (we'll filter by distance client-side)
      // For production, you'd use GeoFlutterFire's geo collection for efficient queries
      final snapshot = await collectionRef.get();

      if (snapshot.docs.isEmpty) {
        debugPrint('[ProximityService] No active stolen vehicles found');
        return;
      }

      debugPrint('[ProximityService] Checking ${snapshot.docs.length} stolen vehicles');

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final notificationSettings =
          userDoc.data()?['notificationSettings'] as Map<String, dynamic>?;
      if (notificationSettings?['stolenNearby'] == false) return;

      // Check distance to each stolen vehicle
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final vehicleLocation = data['lastSeenLocation'] as GeoPoint? ??
            data['location'] as GeoPoint? ??
            data['lastKnownLocation'] as GeoPoint?;

        if (vehicleLocation == null) {
          debugPrint('[ProximityService] Vehicle ${doc.id} has no location');
          continue;
        }

        // Calculate exact distance
        final distance = Geolocator.distanceBetween(
          userPosition.latitude,
          userPosition.longitude,
          vehicleLocation.latitude,
          vehicleLocation.longitude,
        );

        debugPrint('[ProximityService] Vehicle ${doc.id} is ${distance.toStringAsFixed(1)}m away');

        // Critical proximity alerts only fire inside 20m.
        if (distance <= _criticalRadiusMeters) {
          // Cooldown: skip repeated alerts so flares stay urgent but not annoying.
          final lastAlert = _lastAlertTimes[doc.id];
          if (lastAlert != null &&
              DateTime.now().difference(lastAlert) < _alertCooldown) {
            debugPrint('[ProximityService] Skipping duplicate alert for ${doc.id} (cooldown active)');
            continue;
          }
          _lastAlertTimes[doc.id] = DateTime.now();
          await _triggerHaloAlert(doc.id, data, distance);
        }
      }
    } catch (e) {
      debugPrint('[ProximityService] Proximity check failed: $e');
    }
  }

  /// Sync user location to Firestore for server-side proximity queries
  ///
  /// Writes to user_locations/{userId} so Cloud Functions can find nearby users
  /// when a stolen vehicle's location updates (Amber Alert System).
  static Future<void> _syncUserLocation(Position position) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final geoPoint = GeoFirePoint(
        GeoPoint(position.latitude, position.longitude),
      );
      // Use first 7 chars of geohash for ~1.2km accuracy (sufficient for 10km queries)
      final geohash7 = geoPoint.geohash.substring(0, 7);

      await _firestore.collection('user_locations').doc(user.uid).set({
        'lat': position.latitude,
        'lng': position.longitude,
        'geohash': geohash7,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      debugPrint('[ProximityService] User location synced to Firestore');
    } catch (e) {
      debugPrint('[ProximityService] Failed to sync user location: $e');
    }
  }

  /// Trigger a Halo Alert notification for nearby stolen vehicle
  static Future<void> _triggerHaloAlert(
    String vehicleId,
    Map<String, dynamic> vehicleData,
    double distance,
  ) async {
    try {
      debugPrint('[ProximityService] 🚨 HALO ALERT TRIGGERED for vehicle $vehicleId at ${distance.toStringAsFixed(1)}m');

      // Show local notification immediately
      await NotificationService.showLocalNotification(
        title: '🔴 FLARE ALERT • STOLEN VEHICLE NEARBY',
        body: '${vehicleData['licensePlate']} • ${vehicleData['make']} ${vehicleData['model']} • ${distance.toStringAsFixed(0)}m away',
        payload: vehicleId,
      );

      // TODO: Play alert sound (AudioService not yet implemented)

      // Store alert in user's Firestore alerts subcollection
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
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
          'year': vehicleData['year'],
          'color': vehicleData['color'],
          'distance': distance,
          'proximityRadiusMeters': _criticalRadiusMeters,
          'proximityTier': 'critical_20m',
          'cooldownMinutes': _alertCooldown.inMinutes,
          'lastSeenLocation': vehicleData['lastSeenLocation'],
          'severity': 'critical',
          'title': 'Stolen Vehicle Nearby',
          'message': '${vehicleData['licensePlate']} • ${vehicleData['make']} ${vehicleData['model']}',
          'timestamp': FieldValue.serverTimestamp(),
          'isRead': false,
          'processed': true, // Already shown locally, Railway server should skip
        });

        debugPrint('[ProximityService] Alert stored in Firestore');

        // Notify vehicle owner via Firestore (Railway server will send FCM)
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
            'reportedByName': 'Community Member',
            'severity': 'high',
            'title': 'Your Stolen Vehicle Was Spotted!',
            'message': 'A Trackr user detected your ${vehicleData['make']} ${vehicleData['model']} nearby',
            'timestamp': FieldValue.serverTimestamp(),
            'isRead': false,
            'processed': false, // Railway server will send FCM push notification
          });

          debugPrint('[ProximityService] Notified owner $ownerId via Firestore alert');
        }
      }
    } catch (e) {
      debugPrint('[ProximityService] Failed to trigger Halo Alert: $e');
    }
  }

  /// Check if monitoring is active
  static bool get isMonitoring => _isMonitoring;

  /// Manually trigger proximity check (useful for testing)
  static Future<void> manualCheck() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      await _checkProximity(position);
    } catch (e) {
      debugPrint('[ProximityService] Manual check failed: $e');
    }
  }
}
