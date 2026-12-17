import '../entities/user.dart';

/// Reading and updating the stored profile document.
abstract class UserRepository {
  Future<User> fetchProfile(String userId);

  Future<void> updatePhoto({
    required String userId,
    required String photoBase64,
  });
}
