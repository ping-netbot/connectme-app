import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'auth_state.dart';

/// Owns the session.
///
/// It subscribes to the repository's auth stream once, which is what keeps the
/// user signed in across restarts: Firebase replays the saved session, the cubit
/// emits it, and the app skips the login screen.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this.watchAuthStateUseCase,
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.signOutUseCase,
  }) : super(const AuthState());

  final WatchAuthState watchAuthStateUseCase;
  final SignIn signInUseCase;
  final SignUp signUpUseCase;
  final SignOut signOutUseCase;

  StreamSubscription<User?>? _subscription;

  void start() {
    _subscription ??= watchAuthStateUseCase().listen(
      (User? user) {
        if (user == null) {
          emit(const AuthState.unauthenticated());
        } else {
          emit(AuthState(status: AuthStatus.authenticated, user: user));
        }
      },
      onError: (Object error) {
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            errorMessage: _messageFor(error),
          ),
        );
      },
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.busy, clearError: true));
    try {
      final User user = await signInUseCase(email: email, password: password);
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on AppException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    }
  }

  Future<void> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.busy, clearError: true));
    try {
      final User user = await signUpUseCase(
        fullName: fullName,
        email: email,
        password: password,
      );
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on AppException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    }
  }

  Future<void> signOut() async {
    try {
      await signOutUseCase();
      emit(const AuthState.unauthenticated());
    } on AppException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          user: state.user,
          errorMessage: error.message,
        ),
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  String _messageFor(Object error) {
    if (error is AppException) {
      return error.message;
    }
    return 'Something went wrong while checking your session.';
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
