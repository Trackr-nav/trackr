import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) {
        // Try to create user document if it doesn't exist
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser?.uid == uid) {
          await _authService.ensureUserDocumentExists(currentUser!);
          // Try again after creating
          final newDoc = await _db.collection('users').doc(uid).get();
          return newDoc.exists ? newDoc.data() : null;
        }
        return null;
      }
      return doc.data();
    } catch (e) {
      debugPrint('Error getting user data: $e');
      return null;
    }
  }

  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving user data: $e');
      rethrow;
    }
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).update(data);
    } catch (e) {
      debugPrint('Error updating user data: $e');
      rethrow;
    }
  }

  Future<void> deleteUserData(String uid) async {
    try {
      // Delete all vehicles for this user (from subcollection)
      final vehiclesQuery =
          await _db.collection('users').doc(uid).collection('vehicles').get();

      for (var doc in vehiclesQuery.docs) {
        // Delete vehicle subcollections (location history, etc.)
        final locationHistoryQuery =
            await doc.reference.collection('locationHistory').get();

        for (var historyDoc in locationHistoryQuery.docs) {
          await historyDoc.reference.delete();
        }

        // Delete the vehicle document
        await doc.reference.delete();
      }

      // Delete top-level collections if they exist
      final topLevelVehiclesQuery = await _db
          .collection('vehicles')
          .where('userId', isEqualTo: uid)
          .get();

      for (var doc in topLevelVehiclesQuery.docs) {
        await doc.reference.delete();
      }

      // Delete all trips for this user
      final tripsQuery =
          await _db.collection('trips').where('userId', isEqualTo: uid).get();

      for (var doc in tripsQuery.docs) {
        await doc.reference.delete();
      }

      // Delete all maintenance records for this user
      final maintenanceQuery = await _db
          .collection('maintenance')
          .where('userId', isEqualTo: uid)
          .get();

      for (var doc in maintenanceQuery.docs) {
        await doc.reference.delete();
      }

      // Delete all alerts for this user
      final alertsQuery =
          await _db.collection('alerts').where('userId', isEqualTo: uid).get();

      for (var doc in alertsQuery.docs) {
        await doc.reference.delete();
      }

      // Clear user document (but keep the document for account purposes)
      await _db.collection('users').doc(uid).update({
        'vehicles': [],
        'trips': [],
        'maintenance': [],
        'alerts': [],
        'dataDeletedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Successfully deleted all user data for UID: $uid');
    } catch (e) {
      debugPrint('Error deleting user data: $e');
      rethrow;
    }
  }

  // Delete all user data and the user document (for account deletion)
  Future<void> deleteAllUserData(String uid) async {
    try {
      // Delete all vehicles for this user (from subcollection)
      final vehiclesQuery =
          await _db.collection('users').doc(uid).collection('vehicles').get();

      for (var doc in vehiclesQuery.docs) {
        // Delete vehicle subcollections
        final locationHistoryQuery =
            await doc.reference.collection('locationHistory').get();

        for (var historyDoc in locationHistoryQuery.docs) {
          await historyDoc.reference.delete();
        }

        await doc.reference.delete();
      }

      // Delete user subcollections
      final subcollections = [
        'alerts',
        'geofences',
        'notifications',
        'settings',
        'subscription'
      ];
      for (var subcollection in subcollections) {
        final subcollQuery = await _db
            .collection('users')
            .doc(uid)
            .collection(subcollection)
            .get();

        for (var doc in subcollQuery.docs) {
          await doc.reference.delete();
        }
      }

      // Delete top-level collections
      final topLevelVehiclesQuery = await _db
          .collection('vehicles')
          .where('userId', isEqualTo: uid)
          .get();

      for (var doc in topLevelVehiclesQuery.docs) {
        await doc.reference.delete();
      }

      final tripsQuery =
          await _db.collection('trips').where('userId', isEqualTo: uid).get();

      for (var doc in tripsQuery.docs) {
        await doc.reference.delete();
      }

      final maintenanceQuery = await _db
          .collection('maintenance')
          .where('userId', isEqualTo: uid)
          .get();

      for (var doc in maintenanceQuery.docs) {
        await doc.reference.delete();
      }

      final alertsQuery =
          await _db.collection('alerts').where('userId', isEqualTo: uid).get();

      for (var doc in alertsQuery.docs) {
        await doc.reference.delete();
      }

      // Delete the user document itself
      await _db.collection('users').doc(uid).delete();

      debugPrint('Successfully deleted all user data and account for UID: $uid');
    } catch (e) {
      debugPrint('Error deleting all user data: $e');
      rethrow;
    }
  }
}
