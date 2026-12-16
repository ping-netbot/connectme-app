import '../entities/device_profile.dart';
import '../repositories/device_repository.dart';

/// Reads the phone's model, OS version and biometric support for the profile.
class LoadDeviceProfile {
  const LoadDeviceProfile(this._repository);

  final DeviceRepository _repository;

  Future<DeviceProfile> call() => _repository.read();
}
