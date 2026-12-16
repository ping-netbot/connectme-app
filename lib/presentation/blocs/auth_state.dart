import '../../domain/entities/user.dart';

enum AuthStatus {
  /// The saved session has not been read yet, so the app shows a splash.
  unknown,
  unauthenticated,
  authenticated,

  /// A sign-in or sign-up call is in flight.
  busy,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
  });

  const AuthState.unauthenticated()
    : status = AuthStatus.unauthenticated,
      user = null,
      errorMessage = null;

  final AuthStatus status;
  final User? user;

  /// Set when the last attempt failed; the login and sign-up screens show it.
  final String? errorMessage;

  bool get isBusy => status == AuthStatus.busy;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
