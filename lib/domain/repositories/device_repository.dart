import '../entities/device_profile.dart';

/// The device facts the profile screen shows, behind an interface so the cubit
/// never touches a plugin and the tests can supply their own answer.
abstract class DeviceRepository {
  Future<DeviceProfile> read();
}
