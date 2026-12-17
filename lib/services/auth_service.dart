import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper over Firebase Auth.
///
/// The repository calls this instead of the plugin directly, which keeps the
/// Firebase import out of every other file and gives the tests one seam to fake.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<User> signIn({required String email, required String password}) async {
    final UserCredential credential = await _firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password);
    return credential.user!;
  }

  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final UserCredential credential = await _firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);
    final User user = credential.user!;
    await user.updateDisplayName(fullName);
    return user;
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
