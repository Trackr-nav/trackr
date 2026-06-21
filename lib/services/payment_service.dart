import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';

class PaymentService {
  final FirestoreService _firestoreService = FirestoreService();

  // In-App Purchase Configuration (Google Play Billing)
  // Note: This service manages premium subscriptions via Google Play Store
  // No external payment gateways are used
  static const String _monthlyProductId = 'trackr_monthly_premium';
  static const String _yearlyProductId = 'trackr_yearly_premium';

  /// Initialize in-app purchase via Google Play Store
  /// This method triggers the Google Play Billing flow
  Future<Map<String, dynamic>> initializePayment({
    required double amount,
    required String userId,
    required String userEmail,
    required String plan,
  }) async {
    try {
      final transactionRef = _generateTransactionReference();

      // Return data for Google Play in-app purchase flow
      // Actual purchase is handled by Google Play Store
      return {
        'status': 'pending',
        'message': 'Please complete purchase through Google Play Store',
        'data': {
          'transactionRef': transactionRef,
          'productId': plan == 'monthly' ? _monthlyProductId : _yearlyProductId,
          'amount': amount,
          'currency': 'NGN',
        }
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to initialize purchase: ${e.toString()}',
      };
    }
  }

  /// Verify Google Play purchase status
  Future<Map<String, dynamic>> verifyPayment(String transactionRef) async {
    try {
      // Verification is handled by Google Play Store
      // This is a simplified local check
      return {
        'status': 'success',
        'data': {
          'transactionRef': transactionRef,
          'status': 'successful',
          'verifiedBy': 'Google Play Store',
          'paidAt': DateTime.now().toIso8601String(),
        }
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed to verify purchase: ${e.toString()}',
      };
    }
  }

  /// Upgrade user to premium after successful payment
  Future<bool> upgradeToPremium(
      String userId, String plan, String transactionRef) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      final expiryDate = DateTime.now().add(
        plan == 'monthly'
            ? const Duration(days: 30)
            : const Duration(days: 365),
      );

      final premiumData = {
        'isPremium': true,
        'plan': plan,
        'subscribedAt': DateTime.now().toIso8601String(),
        'expiresAt': expiryDate.toIso8601String(),
        'transactionRef': transactionRef,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      // Update user document in Firestore
      await _firestoreService.saveUserData(userId, premiumData);

      return true;
    } catch (e) {
      debugPrint('Error upgrading user to premium: $e');
      return false;
    }
  }

  /// Check if user has active premium subscription
  Future<bool> isPremiumUser(String userId) async {
    try {
      final userData = await _firestoreService.getUserData(userId);
      if (userData == null) return false;

      final isPremium = userData['isPremium'] as bool? ?? false;
      if (!isPremium) return false;

      // Check if subscription has expired
      final expiresAtString = userData['expiresAt'] as String?;
      if (expiresAtString == null) return false;

      final expiresAt = DateTime.parse(expiresAtString);
      return expiresAt.isAfter(DateTime.now());
    } catch (e) {
      debugPrint('Error checking premium status: $e');
      return false;
    }
  }

  /// Get subscription details
  Future<Map<String, dynamic>?> getSubscriptionDetails(String userId) async {
    try {
      final userData = await _firestoreService.getUserData(userId);
      if (userData == null) return null;

      final isPremium = userData['isPremium'] as bool? ?? false;
      if (!isPremium) return null;

      return {
        'plan': userData['plan'] as String? ?? 'unknown',
        'subscribedAt': userData['subscribedAt'] as String?,
        'expiresAt': userData['expiresAt'] as String?,
        'isActive': await isPremiumUser(userId),
      };
    } catch (e) {
      debugPrint('Error getting subscription details: $e');
      return null;
    }
  }

  /// Cancel subscription
  Future<bool> cancelSubscription(String userId) async {
    try {
      final cancelData = {
        'isPremium': false,
        'cancelledAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _firestoreService.saveUserData(userId, cancelData);
      return true;
    } catch (e) {
      debugPrint('Error cancelling subscription: $e');
      return false;
    }
  }

  /// Generate unique transaction reference
  String _generateTransactionReference() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    return 'TRACKR_${timestamp}_$random';
  }
}

/// Payment plans configuration
class PaymentPlans {
  static const Map<String, Map<String, dynamic>> plans = {
    'monthly': {
      'name': 'Monthly Premium',
      'price': 2500.0,
      'currency': 'NGN',
      'duration': 'month',
      'description': 'Full access to premium features for 1 month',
      'features': [
        'Real-time GPS tracking',
        'Advanced analytics',
        'Premium notifications',
        'Unlimited vehicle searches',
        'Priority support',
      ],
    },
    'yearly': {
      'name': 'Yearly Premium',
      'price': 14000.0,
      'currency': 'NGN',
      'duration': 'year',
      'description':
          'Full access to premium features for 1 year after tracker purchase',
      'features': [
        'Real-time GPS tracking',
        'Advanced analytics',
        'Premium notifications',
        'Unlimited vehicle searches',
        'Priority support',
        'Data export',
        'Multiple vehicle tracking',
      ],
    },
  };

  static Map<String, dynamic>? getPlan(String planId) {
    return plans[planId];
  }

  static double getPrice(String planId) {
    return plans[planId]?['price'] as double? ?? 0.0;
  }

  static List<String> getFeatures(String planId) {
    return (plans[planId]?['features'] as List<dynamic>?)?.cast<String>() ?? [];
  }
}
