import '../repositories/user_repository.dart';

/// Stores the picked photo on the user document.
class UpdateProfilePhoto {
  const UpdateProfilePhoto(this._repository);

  final UserRepository _repository;

  Future<void> call({required String userId, required String photoBase64}) {
    if (photoBase64.isEmpty) {
      throw ArgumentError('The photo could not be read');
    }
    return _repository.updatePhoto(userId: userId, photoBase64: photoBase64);
  }
}
