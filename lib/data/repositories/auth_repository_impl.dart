import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../core/errors/app_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../mappers/firebase_error_mapper.dart';
import '../models/user_model.dart';

/// Firebase Authentication behind the domain's [AuthRepository].
///
/// On sign-up the new account is written to the `users` collection with the
/// builder, so only the name and email the person typed are stored.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.authService,
    required this.firestoreService,
  });

  final AuthService authService;
  final FirestoreService firestoreService;

  @override
  Stream<User?> authStateChanges() {
    return authService.authStateChanges().map(
      (fb.User? user) => user == null ? null : _toUser(user),
    );
  }

  @override
  User? get currentUser {
    final fb.User? user = authService.currentUser;
    return user == null ? null : _toUser(user);
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    try {
      final fb.User user = await authService.signIn(
        email: email,
        password: password,
      );
      return await _withStoredPhoto(_toUser(user));
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  @override
  Future<User> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final fb.User user = await authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      final UserModel model = UserModel.builder()
          .setId(user.uid)
          .setFullName(fullName)
          .setEmail(email)
          .setCreatedAt(DateTime.now())
          .build();
      await firestoreService.users.doc(user.uid).set(model.toJson());
      return model.toEntity();
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await authService.signOut();
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  /// The photo lives on the user document, so it is read once per sign-in.
  Future<User> _withStoredPhoto(User user) async {
    try {
      final snapshot = await firestoreService.users.doc(user.id).get();
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        return user;
      }
      return UserModel.fromJson(data, id: user.id).toEntity();
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  User _toUser(fb.User user) {
    return User(
      id: user.uid,
      fullName: user.displayName ?? user.email?.split('@').first ?? 'Member',
      email: user.email ?? '',
    );
  }
}
