import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/failures.dart';

/// Fingerprint and face checks through local_auth.
///
/// Every platform exception is turned into a [BiometricFailure] here, and the
/// failure says whether the device simply cannot do biometrics, because the UI
/// treats "no sensor" differently from "you failed the scan".
class BiometricService {
  BiometricService({LocalAuthentication? localAuthentication})
    : _localAuthentication = localAuthentication ?? LocalAuthentication();

  final LocalAuthentication _localAuthentication;

  Future<bool> isAvailable() async {
    try {
      final bool supported = await _localAuthentication.isDeviceSupported();
      if (!supported) {
        return false;
      }
      final bool enrolled = await _localAuthentication.canCheckBiometrics;
      if (!enrolled) {
        return false;
      }
      final List<BiometricType> available = await _localAuthentication
          .getAvailableBiometrics();
      return available.isNotEmpty;
    } on PlatformException {
      return false;
    }
  }

  /// Returns true only when the scan passed.
  Future<bool> authenticate({String reason = 'Confirm it is you'}) async {
    try {
      return await _localAuthentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (error) {
      throw AppException(
        BiometricFailure(
          _messageFor(error),
          notAvailable:
              error.code == 'NotAvailable' || error.code == 'NotEnrolled',
        ),
      );
    }
  }

  String _messageFor(PlatformException error) {
    switch (error.code) {
      case 'NotAvailable':
        return 'This device has no biometric sensor.';
      case 'NotEnrolled':
        return 'Set up a fingerprint or face unlock in the device settings first.';
      case 'LockedOut':
      case 'PermanentlyLockedOut':
        return 'Too many attempts. Unlock the device, then try again.';
      default:
        return error.message ?? 'The fingerprint check could not run.';
    }
  }
}
