import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

/// Authentication for demo mode, used only while no Firebase project is attached.
///
/// It is deliberately obvious that this is not real authentication: there is no
/// password check, the session is stored on the device, and the login screen says
/// so. Its job is to let a reviewer walk the whole app before connecting their own
/// Firebase project, and it keeps the "already signed in, skip the login screen"
/// behaviour visible without Firebase.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository({this.preferences});

  static const String _sessionKey = 'demo_session_user';

  SharedPreferences? preferences;
  final StreamController<User?> _controller =
      StreamController<User?>.broadcast();
  User? _currentUser;

  @override
  Stream<User?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  User? get currentUser => _currentUser;

  Future<void> restore() async {
    preferences ??= await SharedPreferences.getInstance();
    final String? stored = preferences!.getString(_sessionKey);
    if (stored == null) {
      return;
    }
    _currentUser = User(
      id: stored.split('|').first,
      fullName: stored.split('|').elementAt(1),
      email: stored.split('|').last,
    );
    _controller.add(_currentUser);
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    if (password.length < 6) {
      throw const AppException(
        AuthFailure('Use at least 6 characters for the password.'),
      );
    }
    final User user = User(
      id: 'demo-${email.hashCode.abs()}',
      fullName: _nameFromEmail(email),
      email: email,
    );
    await _persist(user);
    return user;
  }

  @override
  Future<User> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (password.length < 6) {
      throw const AppException(
        AuthFailure('Use at least 6 characters for the password.'),
      );
    }
    final UserModel model = UserModel.builder()
        .setId('demo-${email.hashCode.abs()}')
        .setFullName(fullName)
        .setEmail(email)
        .setCreatedAt(DateTime.now())
        .build();
    final User user = model.toEntity();
    await _persist(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    preferences ??= await SharedPreferences.getInstance();
    await preferences!.remove(_sessionKey);
    _currentUser = null;
    _controller.add(null);
  }

  Future<void> _persist(User user) async {
    preferences ??= await SharedPreferences.getInstance();
    await preferences!.setString(
      _sessionKey,
      '${user.id}|${user.fullName}|${user.email}',
    );
    _currentUser = user;
    _controller.add(user);
  }

  String _nameFromEmail(String email) {
    final String raw = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ');
    if (raw.isEmpty) {
      return 'Community member';
    }
    return raw
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .map((String part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
