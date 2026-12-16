import '../../domain/entities/device_profile.dart';
import '../../domain/entities/user.dart';

enum ProfileStatus { loading, ready, error }

class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.user,
    this.device,
    this.errorMessage,
    this.isUpdatingPhoto = false,
  });

  final ProfileStatus status;
  final User? user;
  final DeviceProfile? device;
  final String? errorMessage;
  final bool isUpdatingPhoto;

  ProfileState copyWith({
    ProfileStatus? status,
    User? user,
    DeviceProfile? device,
    String? errorMessage,
    bool? isUpdatingPhoto,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      device: device ?? this.device,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isUpdatingPhoto: isUpdatingPhoto ?? this.isUpdatingPhoto,
    );
  }
}
