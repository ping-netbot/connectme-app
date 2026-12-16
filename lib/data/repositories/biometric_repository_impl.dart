import '../../domain/repositories/biometric_repository.dart';
import '../../services/biometric_service.dart';

/// Wraps [BiometricService] so the gate above it only sees the domain interface.
class BiometricRepositoryImpl implements BiometricRepository {
  const BiometricRepositoryImpl(this._service);

  final BiometricService _service;

  @override
  Future<bool> isAvailable() => _service.isAvailable();

  @override
  Future<bool> authenticate({required String reason}) =>
      _service.authenticate(reason: reason);
}
