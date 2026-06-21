import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum SubscriptionPlan { free, premium, enterprise }

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user's subscription status
  Future<SubscriptionPlan> getUserSubscriptionPlan() async {
    final user = _auth.currentUser;
    if (user == null) return SubscriptionPlan.free;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      final data = doc.data();
      
      if (data != null && data['subscriptionPlan'] != null) {
        switch (data['subscriptionPlan']) {
          case 'premium':
            return SubscriptionPlan.premium;
          case 'enterprise':
            return SubscriptionPlan.enterprise;
          default:
            return SubscriptionPlan.free;
        }
      }
      
      return SubscriptionPlan.free;
    } catch (e) {
      return SubscriptionPlan.free;
    }
  }

  // Check if user has premium features
  Future<bool> isPremiumUser() async {
    final plan = await getUserSubscriptionPlan();
    return plan == SubscriptionPlan.premium || plan == SubscriptionPlan.enterprise;
  }

  // Update user subscription plan
  Future<void> updateSubscriptionPlan(SubscriptionPlan plan) async {
    final user = _auth.currentUser;
    if (user == null) return;

    String planString;
    switch (plan) {
      case SubscriptionPlan.premium:
        planString = 'premium';
        break;
      case SubscriptionPlan.enterprise:
        planString = 'enterprise';
        break;
      default:
        planString = 'free';
    }

    await _firestore.collection('users').doc(user.uid).update({
      'subscriptionPlan': planString,
      'subscriptionUpdated': FieldValue.serverTimestamp(),
    });
  }

  // Get user's premium features usage
  Future<Map<String, dynamic>> getPremiumUsage() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('usage')
          .doc('current')
          .get();
      
      return doc.data() ?? {};
    } catch (e) {
      return {};
    }
  }

  // Update premium feature usage
  Future<void> updatePremiumUsage(String feature, int count) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('usage')
        .doc('current')
        .set({
      feature: FieldValue.increment(count),
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Check if user can access premium feature
  Future<bool> canAccessPremiumFeature(String featureName) async {
    final isPremium = await isPremiumUser();
    if (isPremium) return true;

    // Check if user has exceeded free limits
    final usage = await getPremiumUsage();
    switch (featureName) {
      case 'live_tracking':
        return (usage['live_tracking'] ?? 0) < 5; // 5 free uses per month
      case 'vehicle_history':
        return (usage['vehicle_history'] ?? 0) < 3; // 3 free reports per month
      case 'advanced_search':
        return (usage['advanced_search'] ?? 0) < 10; // 10 free searches per month
      default:
        return false;
    }
  }

  // Get feature limits for current plan
  Map<String, int> getFeatureLimits(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return {
          'live_tracking': 5,
          'vehicle_history': 3,
          'advanced_search': 10,
          'vehicles': 2,
        };
      case SubscriptionPlan.premium:
        return {
          'live_tracking': -1, // unlimited
          'vehicle_history': -1, // unlimited
          'advanced_search': -1, // unlimited
          'vehicles': 25,
        };
      case SubscriptionPlan.enterprise:
        return {
          'live_tracking': -1, // unlimited
          'vehicle_history': -1, // unlimited
          'advanced_search': -1, // unlimited
          'vehicles': -1, // unlimited
        };
    }
  }
}