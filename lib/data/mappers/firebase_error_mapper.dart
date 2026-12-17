import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

import '../../core/errors/failures.dart';

/// The one place a Firebase or plugin error becomes a [Failure] with a sentence
/// a person can read.
///
/// Keeping it here means the domain and presentation layers never import a
/// Firebase package, and every screen shows the same wording for the same cause.
class FirebaseErrorMapper {
  const FirebaseErrorMapper._();

  static Failure map(Object error) {
    if (error is FirebaseAuthException) {
      return AuthFailure(_authMessage(error), code: error.code);
    }
    if (error is FirebaseException) {
      return _firestoreFailure(error);
    }
    if (error is PlatformException) {
      return DeviceFailure(_deviceMessage(error));
    }
    return const UnknownFailure(
      'Something went wrong. Please try again in a moment.',
    );
  }

  static Failure _firestoreFailure(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return const PermissionFailure(
          'Your account is not allowed to do that. Check the Firestore rules.',
        );
      case 'unavailable':
      case 'deadline-exceeded':
        return const FirestoreFailure(
          'The community service is unreachable. Check your connection.',
        );
      case 'not-found':
        return const FirestoreFailure('That item no longer exists.');
      case 'failed-precondition':
        return const FirestoreFailure(
          'The community service needs an index before it can run this query.',
        );
      default:
        return FirestoreFailure(
          error.message ?? 'The community service could not complete that.',
        );
    }
  }

  static String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'No account matches that email and password.';
      case 'email-already-in-use':
        return 'An account already uses that email. Try signing in.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is switched off in the Firebase console.';
      default:
        return error.message ?? 'Sign-in failed. Please try again.';
    }
  }

  static String _deviceMessage(PlatformException error) {
    switch (error.code) {
      case 'NotAvailable':
      case 'not_available':
        return 'This device does not offer that feature.';
      case 'NotEnrolled':
      case 'not_enrolled':
        return 'Set up a fingerprint or face unlock in the device settings first.';
      case 'LockedOut':
      case 'locked_out':
        return 'Too many attempts. Unlock the device, then try again.';
      case 'no_available_camera':
        return 'No camera is available on this device.';
      default:
        return error.message ?? 'The device could not complete that action.';
    }
  }
}
