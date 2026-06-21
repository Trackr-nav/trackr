import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/map_vehicle.dart';

class VehicleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get real user vehicles from Firestore as a live stream
  Stream<List<MapVehicle>> getUserVehiclesStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('vehicles')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final geoPoint = data['lastKnownLocation'] as GeoPoint?;
        final rawLat = data['latitude'];
        final rawLng = data['longitude'];
        final latitude = rawLat is num
            ? rawLat.toDouble()
            : geoPoint?.latitude ?? 0.0;
        final longitude = rawLng is num
            ? rawLng.toDouble()
            : geoPoint?.longitude ?? 0.0;
        final rawSpeed = data['currentSpeed'] ?? data['speed'] ?? 0;
        final rawHeading = data['heading'] ?? 0;
        final status = _getVehicleStatus(data['status'] ?? 'parked');

        return MapVehicle(
          id: doc.id,
          name: data['name'] ?? '${data['make']} ${data['model']}',
          model: data['model'] ?? 'Unknown',
          location: LatLng(
            latitude,
            longitude,
          ),
          heading: rawHeading is num ? rawHeading.toDouble() : 0.0,
          status: status,
          speed: rawSpeed is num ? rawSpeed.toDouble() : 0.0,
          batteryLevel: (data['batteryLevel'] ?? 100).toInt(),
          lastUpdated:
              (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
          trackerImei: data['trackerImei'],
          trackerStatus: data['trackerStatus'] ?? 'none',
        );
      }).toList();
    });
  }

  // Get vehicle count for stats
  Future<int> getUserVehicleCount() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('vehicles')
        .get();

    return snapshot.docs.length;
  }

  // Search vehicle records by VIN, engine number, or license plate.
  Future<MapVehicle?> getPublicVehicleByIdentifier(String identifier) async {
    final rawQuery = identifier.trim();
    final upperQuery = rawQuery.toUpperCase();
    final fields = ['vin', 'licensePlate', 'engineNumber', 'engineNo', 'engine'];
    final user = _auth.currentUser;

    QueryDocumentSnapshot<Map<String, dynamic>>? doc;
    Map<String, dynamic>? data;

    for (final field in fields) {
      final publicSnap = await _findInCollection(
        collection: 'public_vehicles',
        field: field,
        rawQuery: rawQuery,
        upperQuery: upperQuery,
      );
      if (publicSnap != null) {
        doc = publicSnap;
        data = publicSnap.data();
        break;
      }

      if (user != null) {
        final userVehicleSnap = await _findInUserVehicles(
          uid: user.uid,
          field: field,
          rawQuery: rawQuery,
          upperQuery: upperQuery,
        );
        if (userVehicleSnap != null) {
          doc = userVehicleSnap;
          data = userVehicleSnap.data();
          break;
        }

        final globalSnap = await _findInCollection(
          collection: 'global_vehicles',
          field: field,
          rawQuery: rawQuery,
          upperQuery: upperQuery,
        );
        if (globalSnap != null) {
          doc = globalSnap;
          data = globalSnap.data();
          break;
        }
      }
    }

    if (doc == null || data == null) return null;

    final geoPoint = data['lastKnownLocation'] as GeoPoint?;

    return MapVehicle(
      id: doc.id,
      name: '${data['make'] ?? ''} ${data['model'] ?? ''}'.trim(),
      model: '${data['make'] ?? 'Unknown'} ${data['model'] ?? ''}'.trim(),
      location: LatLng(
        geoPoint?.latitude ?? 0.0,
        geoPoint?.longitude ?? 0.0,
      ),
      heading: 0.0,
      status: _getVehicleStatus(data['status'] ?? 'parked'),
      speed: 0.0,
      batteryLevel: 0,
      lastUpdated:
          (data['reportedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findInCollection({
    required String collection,
    required String field,
    required String rawQuery,
    required String upperQuery,
  }) async {
    final values = [upperQuery, rawQuery]
        .where((value) => value.isNotEmpty)
        .toSet();
    for (final value in values) {
      final snapshot = await _firestore
          .collection(collection)
          .where(field, isEqualTo: value)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first;
      }
    }
    return null;
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findInUserVehicles({
    required String uid,
    required String field,
    required String rawQuery,
    required String upperQuery,
  }) async {
    final values = [upperQuery, rawQuery]
        .where((value) => value.isNotEmpty)
        .toSet();
    for (final value in values) {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('vehicles')
          .where(field, isEqualTo: value)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first;
      }
    }
    return null;
  }

  /// Get location trail for current active trip only (from current_route).
  /// This shows only the active trip, not the entire day's history.
  Future<List<LatLng>> getVehicleTrail(String vehicleId, {int limit = 1000}) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('current_route')
          .where('vehicleId', isEqualTo: vehicleId)
          .orderBy('sequenceNumber', descending: false)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return LatLng(
          (data['latitude'] ?? 0.0).toDouble(),
          (data['longitude'] ?? 0.0).toDouble(),
        );
      }).toList(); // Already in correct order (oldest first)
    } catch (e) {
      debugPrint('[VehicleService] Error fetching current route: $e');
      return [];
    }
  }

  /// Get trip history for analytics and past trips viewing.
  Future<List<Map<String, dynamic>>> getTripHistory({int limit = 50}) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('trip_history')
          .orderBy('endTime', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('[VehicleService] Error fetching trip history: $e');
      return [];
    }
  }

  /// Register a GPS tracker device and link it to a vehicle.
  Future<void> registerTracker(String vehicleId, String imei) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final batch = _firestore.batch();

    // Create device document keyed by IMEI
    batch.set(_firestore.collection('devices').doc(imei), {
      'imei': imei,
      'userId': user.uid,
      'vehicleId': vehicleId,
      'status': 'pending',
      'lastSeen': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update vehicle with tracker IMEI
    batch.update(
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('vehicles')
          .doc(vehicleId),
      {
        'trackerImei': imei,
        'trackerStatus': 'disconnected',
      },
    );

    await batch.commit();
  }

  /// Unregister a GPS tracker from a vehicle.
  Future<void> unregisterTracker(String vehicleId, String imei) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final batch = _firestore.batch();

    // Delete device document
    batch.delete(_firestore.collection('devices').doc(imei));

    // Clear tracker fields from vehicle
    batch.update(
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('vehicles')
          .doc(vehicleId),
      {
        'trackerImei': FieldValue.delete(),
        'trackerStatus': 'none',
        'lastTrackerUpdate': FieldValue.delete(),
      },
    );

    await batch.commit();
  }

  // Helper to convert status string to VehicleStatus enum
  VehicleStatus _getVehicleStatus(String status) {
    switch (status.toLowerCase()) {
      case 'moving':
      case 'active':
        return VehicleStatus.moving;
      case 'parked':
        return VehicleStatus.parked;
      case 'stolen':
      case 'alert':
        return VehicleStatus.alert;
      default:
        return VehicleStatus.parked;
    }
  }
}
