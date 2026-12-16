/// The failure types the UI knows how to talk about.
///
/// Everything below the presentation layer throws an [AppException] carrying one
/// of these, so a screen never has to know that Firebase, a plugin or the network
/// produced the problem. Each failure already holds a sentence a person can read.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

/// Sign-in, sign-up and sign-out problems.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {this.code});

  /// The raw provider code, kept for logs and debugging only.
  final String? code;
}

/// Firestore read and write problems.
class FirestoreFailure extends Failure {
  const FirestoreFailure(super.message);
}

/// The user is signed in but not allowed to do this.
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// A device capability failed or is not available (camera, gallery, sensors).
class DeviceFailure extends Failure {
  const DeviceFailure(super.message);
}

/// Biometrics could not run, or the user failed the check.
class BiometricFailure extends Failure {
  const BiometricFailure(super.message, {this.notAvailable = false});

  /// True when the device has no usable biometric hardware or enrolment, which
  /// the UI treats differently from a failed scan.
  final bool notAvailable;
}

/// Anything that did not map to a known cause.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
