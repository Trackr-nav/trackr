import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Manages the per-user alert inbox stored in user_alerts/{userId}/alerts
///
/// This collection is written by the onVehicleLocationUpdate Cloud Function
/// and serves as the data source for ActiveAlertsScreen.
class AlertService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  /// Stream of user alerts ordered by most recent first
  static Stream<QuerySnapshot<Map<String, dynamic>>> streamUserAlerts() {
    final uid = _userId;
    if (uid == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection('user_alerts')
        .doc(uid)
        .collection('alerts')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }

  /// Stream of unread alert count (for nav badge)
  static Stream<int> streamUnreadCount() {
    final uid = _userId;
    if (uid == null) return Stream.value(0);
    return _firestore
        .collection('user_alerts')
        .doc(uid)
        .collection('alerts')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.size);
  }

  /// Mark a single alert as read
  static Future<void> markAsRead(String alertId) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _firestore
          .collection('user_alerts')
          .doc(uid)
          .collection('alerts')
          .doc(alertId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('[AlertService] Failed to mark alert as read: $e');
    }
  }

  /// Mark all alerts as read
  static Future<void> markAllAsRead() async {
    final uid = _userId;
    if (uid == null) return;
    try {
      final unread = await _firestore
          .collection('user_alerts')
          .doc(uid)
          .collection('alerts')
          .where('isRead', isEqualTo: false)
          .get();
      final batch = _firestore.batch();
      for (final doc in unread.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('[AlertService] Failed to mark all alerts as read: $e');
    }
  }

  /// Returns the GoRouter path for a given FCM alert type
  static String routeForType(String type, String vehicleId) {
    switch (type) {
      case 'halo_alert':
        return '/halo-alert?vehicleId=$vehicleId';
      case 'amber_alert':
        return '/amber-alert?vehicleId=$vehicleId';
      case 'awareness_alert':
      default:
        return '/active-alerts';
    }
  }
}
