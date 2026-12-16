/// What the phone reports about itself, in the app's own words.
class DeviceProfile {
  const DeviceProfile({
    required this.model,
    required this.operatingSystem,
    required this.osVersion,
    required this.biometricsAvailable,
  });

  final String model;
  final String operatingSystem;
  final String osVersion;
  final bool biometricsAvailable;
}
