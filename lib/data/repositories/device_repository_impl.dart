import '../../domain/entities/device_profile.dart';
import '../../domain/repositories/device_repository.dart';
import '../../services/biometric_service.dart';
import '../../services/device_service.dart';

/// Joins the device facts and the biometric capability into one answer for the
/// profile screen.
class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl({
    required this.deviceService,
    required this.biometricService,
  });

  final DeviceService deviceService;
  final BiometricService biometricService;

  @override
  Future<DeviceProfile> read() async {
    final DeviceProfile facts = await deviceService.readDevice();
    final bool biometrics = await biometricService.isAvailable();
    return DeviceProfile(
      model: facts.model,
      operatingSystem: facts.operatingSystem,
      osVersion: facts.osVersion,
      biometricsAvailable: biometrics,
    );
  }
}
