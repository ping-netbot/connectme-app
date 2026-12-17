import '../repositories/biometric_repository.dart';

/// The result of asking to open the profile screen.
class ProfileAccessResult {
  const ProfileAccessResult.granted() : granted = true, message = null;

  const ProfileAccessResult.denied(this.message) : granted = false;

  final bool granted;

  /// Why access was refused, ready to show. Null when it was granted.
  final String? message;
}

/// Runs the biometric check that guards the profile screen.
///
/// On a device with no sensor or no enrolment there is nothing to check, so the
/// result says so instead of pretending a scan happened; the screen then asks the
/// person to acknowledge that the gate could not run.
class AuthorizeProfileAccess {
  const AuthorizeProfileAccess(this._repository);

  final BiometricRepository _repository;

  Future<ProfileAccessResult> call() async {
    final bool available = await _repository.isAvailable();
    if (!available) {
      return const ProfileAccessResult.denied(
        'This device has no fingerprint or face unlock set up, so the biometric '
        'gate cannot run.',
      );
    }
    final bool passed = await _repository.authenticate(
      reason: 'Confirm it is you to open your profile',
    );
    if (!passed) {
      return const ProfileAccessResult.denied(
        'The biometric check did not pass.',
      );
    }
    return const ProfileAccessResult.granted();
  }
}
