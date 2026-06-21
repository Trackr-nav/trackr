import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Initialize environment variables
  static Future<void> initialize() async {
    await dotenv.load(fileName: ".env");
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword(
      String email, String password,
      {String? displayName}) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile if displayName provided
      if (displayName != null && userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
      }

      // Create user document in Firestore
      if (userCredential.user != null) {
        await _createUserDocument(userCredential.user!, displayName);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Alias for createUserWithEmailAndPassword
  Future<UserCredential?> createUserWithEmailAndPassword(
      String email, String password) async {
    return signUpWithEmailAndPassword(email, password);
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(User user, String? displayName) async {
    final userData = {
      'uid': user.uid,
      'email': user.email,
      'displayName':
          displayName ?? user.displayName ?? user.email?.split('@')[0],
      'photoURL': user.photoURL,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
      'subscriptionType': 'free',
      'isActive': true,
      'settings': {
        'notifications': true,
        'locationTracking': true,
        'theme': 'system',
      },
    };

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userData, SetOptions(merge: true));
  }

  // Ensure user document exists in Firestore (public method)
  Future<bool> ensureUserDocumentExists(User user) async {
    try {
      // Check if document exists
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        // Create document if it doesn't exist
        await _createUserDocument(user, user.displayName);
        return true;
      }

      // Document exists
      return true;
    } catch (e) {
      debugPrint('Error ensuring user document exists: $e');
      return false;
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login time
      if (userCredential.user != null) {
        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .update({
          'lastLogin': FieldValue.serverTimestamp(),
        });
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final String? clientId = dotenv.env['GOOGLE_CLIENT_ID'];
      if (clientId == null) {
        throw Exception(
            'Google Client ID not found. Please check your .env file.');
      }

      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        clientId: clientId,
      ).signIn();
      if (googleUser == null) return null; // cancelled
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        await _createUserDocument(user, user.displayName);
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Apple
  Future<UserCredential?> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthProvider = OAuthProvider("apple.com");
      final oauthCredential = oauthProvider.credential(
        idToken: credential.identityToken,
        accessToken: credential.authorizationCode,
      );

      final userCredential = await _auth.signInWithCredential(oauthCredential);
      final user = userCredential.user;
      if (user != null) {
        final displayName = [
          credential.givenName,
          credential.familyName,
        ].where((e) => (e ?? '').isNotEmpty).join(' ');
        await _createUserDocument(
            user, displayName.isEmpty ? null : displayName);
      }
      return userCredential;
    } on SignInWithAppleAuthorizationException catch (_) {
      return null; // user cancelled or failed
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete user account permanently
  Future<void> deleteUserAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      debugPrint('Starting account deletion for user: ${user.uid}');

      // Import FirestoreService to use deleteAllUserData
      final firestoreService = FirestoreService();

      try {
        // Delete all Firestore data first (including user document)
        debugPrint('Deleting Firestore data...');
        await firestoreService.deleteAllUserData(user.uid);
        debugPrint('Firestore data deleted successfully');
      } catch (e) {
        debugPrint('Error deleting Firestore data: $e');
        // Continue with auth deletion even if Firestore deletion fails
      }

      try {
        // Then delete the Firebase Auth account
        debugPrint('Deleting Firebase Auth account...');
        await user.delete();
        debugPrint('Account deleted successfully');
      } on FirebaseAuthException catch (e) {
        debugPrint('Firebase Auth error: ${e.code} - ${e.message}');

        // Handle specific error cases
        if (e.code == 'requires-recent-login') {
          throw Exception(
              'Please sign out and sign in again before deleting your account for security reasons.');
        }

        final errorMessage = _handleAuthException(e);
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error deleting account: $e');
      rethrow; // Re-throw to preserve the original error message
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
