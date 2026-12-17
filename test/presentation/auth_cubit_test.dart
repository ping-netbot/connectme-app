import 'package:connectme_app/core/errors/app_exception.dart';
import 'package:connectme_app/core/errors/failures.dart';
import 'package:connectme_app/domain/entities/user.dart';
import 'package:connectme_app/domain/usecases/sign_in.dart';
import 'package:connectme_app/domain/usecases/sign_out.dart';
import 'package:connectme_app/domain/usecases/sign_up.dart';
import 'package:connectme_app/domain/usecases/watch_auth_state.dart';
import 'package:connectme_app/presentation/blocs/auth_cubit.dart';
import 'package:connectme_app/presentation/blocs/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

AuthCubit buildCubit(FakeAuthRepository repository) {
  return AuthCubit(
    watchAuthStateUseCase: WatchAuthState(repository),
    signInUseCase: SignIn(repository),
    signUpUseCase: SignUp(repository),
    signOutUseCase: SignOut(repository),
  );
}

void main() {
  test('starts unauthenticated when there is no session', () async {
    final FakeAuthRepository repository = FakeAuthRepository();
    final AuthCubit cubit = buildCubit(repository);

    cubit.start();
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, AuthStatus.unauthenticated);
    await cubit.close();
    await repository.dispose();
  });

  test(
    'restores a saved session, which is what skips the login screen',
    () async {
      final FakeAuthRepository repository = FakeAuthRepository();
      final AuthCubit cubit = buildCubit(repository);

      cubit.start();
      repository.emit(
        const User(id: 'uid-1', fullName: 'Amr', email: 'amr@example.com'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.fullName, 'Amr');
      await cubit.close();
      await repository.dispose();
    },
  );

  test('a failed sign-in keeps the error message for the screen', () async {
    final FakeAuthRepository repository = FakeAuthRepository()
      ..signInFailure = const AppException(
        AuthFailure('No account matches that email and password.'),
      );
    final AuthCubit cubit = buildCubit(repository);

    await cubit.signInWithEmail(email: 'amr@example.com', password: '123456');

    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(
      cubit.state.errorMessage,
      'No account matches that email and password.',
    );
    await cubit.close();
    await repository.dispose();
  });

  test('a successful sign-up leaves the user signed in', () async {
    final FakeAuthRepository repository = FakeAuthRepository();
    final AuthCubit cubit = buildCubit(repository);

    await cubit.signUpWithEmail(
      fullName: 'Amr Elsherif',
      email: 'amr@example.com',
      password: '123456',
    );

    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user?.email, 'amr@example.com');
    await cubit.close();
    await repository.dispose();
  });
}
