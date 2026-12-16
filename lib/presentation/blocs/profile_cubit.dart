import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/device_profile.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/load_device_profile.dart';
import '../../domain/usecases/load_profile.dart';
import '../../domain/usecases/update_profile_photo.dart';
import '../../services/image_service.dart';
import 'profile_state.dart';

/// The profile screen's state: the signed-in user, the device facts and the
/// profile photo update.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this.loadDeviceProfile,
    required this.loadProfile,
    required this.updateProfilePhoto,
    required this.imageService,
  }) : super(const ProfileState());

  final LoadDeviceProfile loadDeviceProfile;
  final LoadProfile loadProfile;
  final UpdateProfilePhoto updateProfilePhoto;
  final ImageService imageService;

  Future<void> load(User user) async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        user: user,
        clearError: true,
      ),
    );
    try {
      final DeviceProfile device = await loadDeviceProfile();
      // The stored document is the authority on the photo, so a photo saved on an
      // earlier visit is on screen when the profile reopens. A missing document is
      // not worth failing the screen over, so the session's own details stand in.
      User profile = user;
      try {
        profile = await loadProfile(user.id);
      } on AppException {
        profile = user;
      }
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: profile,
          device: device,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          user: user,
          errorMessage: error.message,
        ),
      );
    }
  }

  /// Picks a photo and stores it. Returns true when the photo was saved.
  Future<bool> changePhoto() async {
    final User? user = state.user;
    if (user == null) {
      return false;
    }
    emit(state.copyWith(isUpdatingPhoto: true, clearError: true));
    try {
      final String? photo = await imageService.pickPhotoAsBase64();
      if (photo == null) {
        emit(state.copyWith(isUpdatingPhoto: false));
        return false;
      }
      await updateProfilePhoto(userId: user.id, photoBase64: photo);
      emit(
        state.copyWith(
          isUpdatingPhoto: false,
          user: user.copyWith(photoBase64: photo),
        ),
      );
      return true;
    } on AppException catch (error) {
      emit(state.copyWith(isUpdatingPhoto: false, errorMessage: error.message));
      return false;
    }
  }
}
