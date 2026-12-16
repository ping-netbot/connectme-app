import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/failures.dart';
import '../domain/entities/device_profile.dart';

/// Reads the phone's model and OS version with device_info_plus.
///
/// It returns a [DeviceProfile] rather than a plugin object, so the cubit above it
/// has nothing platform-specific to deal with.
class DeviceService {
  DeviceService({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfo;

  Future<DeviceProfile> readDevice() async {
    try {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo info = await _deviceInfo.androidInfo;
        return DeviceProfile(
          model: '${info.manufacturer} ${info.model}',
          operatingSystem: 'Android',
          osVersion: info.version.release,
          biometricsAvailable: false,
        );
      }
      if (Platform.isIOS) {
        final IosDeviceInfo info = await _deviceInfo.iosInfo;
        return DeviceProfile(
          model: info.utsname.machine,
          operatingSystem: 'iOS',
          osVersion: info.systemVersion,
          biometricsAvailable: false,
        );
      }
      return DeviceProfile(
        model: 'Unknown device',
        operatingSystem: Platform.operatingSystem,
        osVersion: '',
        biometricsAvailable: false,
      );
    } catch (error) {
      throw AppException(
        DeviceFailure('The device details could not be read: $error'),
      );
    }
  }
}
