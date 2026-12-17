import '../entities/user.dart';

/// Sign-in, sign-up, sign-out and the persisted session.
abstract class AuthRepository {
  /// Emits the signed-in user, or null when nobody is signed in. Firebase Auth
  /// keeps this alive across restarts, which is what makes the app skip the login
  /// screen on relaunch.
  Stream<User?> authStateChanges();

  User? get currentUser;

  Future<User> signIn({required String email, required String password});

  Future<User> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
