import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Reads the stored profile document, so the photo saved on a previous visit is
/// on screen the next time the profile opens.
class LoadProfile {
  const LoadProfile(this._repository);

  final UserRepository _repository;

  Future<User> call(String userId) => _repository.fetchProfile(userId);
}
