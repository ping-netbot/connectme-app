import 'package:connectme_app/domain/usecases/sign_in.dart';
import 'package:connectme_app/domain/usecases/sign_out.dart';
import 'package:connectme_app/domain/usecases/sign_up.dart';
import 'package:connectme_app/domain/usecases/watch_auth_state.dart';
import 'package:connectme_app/presentation/blocs/auth_cubit.dart';
import 'package:connectme_app/presentation/screens/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('signing in with empty fields shows both field messages', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repository = FakeAuthRepository();
    final AuthCubit cubit = AuthCubit(
      watchAuthStateUseCase: WatchAuthState(repository),
      signInUseCase: SignIn(repository),
      signUpUseCase: SignUp(repository),
      signOutUseCase: SignOut(repository),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthCubit>.value(
          value: cubit,
          child: const LoginScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);

    await cubit.close();
    await repository.dispose();
  });

  testWidgets(
    'the demo mode notice is visible while Firebase is not attached',
    (WidgetTester tester) async {
      final FakeAuthRepository repository = FakeAuthRepository();
      final AuthCubit cubit = AuthCubit(
        watchAuthStateUseCase: WatchAuthState(repository),
        signInUseCase: SignIn(repository),
        signUpUseCase: SignUp(repository),
        signOutUseCase: SignOut(repository),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthCubit>.value(
            value: cubit,
            child: const LoginScreen(),
          ),
        ),
      );

      expect(find.textContaining('Demo mode'), findsOneWidget);

      await cubit.close();
      await repository.dispose();
    },
  );
}
