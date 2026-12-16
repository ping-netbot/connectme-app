import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

/// Photo storage for demo mode: the base64 string is kept on the device instead
/// of in Firestore, so the profile screen behaves the same without a project.
class DemoUserRepository implements UserRepository {
  static const String _photoKey = 'demo_profile_photo';

  @override
  Future<User> fetchProfile(String userId) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return User(
      id: userId,
      fullName: 'Demo member',
      email: 'demo@connectme.app',
      photoBase64: preferences.getString(_photoKey),
    );
  }

  @override
  Future<void> updatePhoto({
    required String userId,
    required String photoBase64,
  }) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_photoKey, photoBase64);
  }
}
