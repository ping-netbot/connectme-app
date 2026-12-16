import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// The session the app boots from.
class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<User?> call() => _repository.authStateChanges();
}
