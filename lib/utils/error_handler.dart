import 'package:firebase_auth/firebase_auth.dart';

/// Translates any exception into a short, user-friendly message.
/// Use [AppErrorHandler.getMessage(e)] instead of [e.toString()] in UI code.
class AppErrorHandler {
  static String getMessage(dynamic error) {
    if (error is FirebaseAuthException) return _authMessage(error);
    if (error is FirebaseException) return _firestoreMessage(error);

    final raw = error?.toString() ?? '';
    // Pass through messages that are already clean (no brackets, no class names)
    if (!raw.contains('[') &&
        !raw.contains('Exception') &&
        !raw.contains('Error:') &&
        raw.isNotEmpty) {
      return raw;
    }
    return 'Something went wrong. Please try again.';
  }

  static String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found for that email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with that email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  static String _firestoreMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You don\'t have permission to do that.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again.';
      case 'deadline-exceeded':
        return 'Request timed out. Check your connection and try again.';
      case 'resource-exhausted':
        return 'Too many requests. Please wait a moment and try again.';
      case 'already-exists':
        return 'This record already exists.';
      case 'unauthenticated':
        return 'Please sign in to continue.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
