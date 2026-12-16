import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/auth_cubit.dart';
import '../blocs/auth_state.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Chooses the first screen from the session.
///
/// While the saved session is being read it shows a splash, then the app goes
/// straight to Home when someone is signed in. That is the brief's "skip the login
/// screen on restart" requirement, and it costs no navigation call.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (BuildContext context, AuthState state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.authenticated:
            return const HomeScreen();
          case AuthStatus.unauthenticated:
          case AuthStatus.busy:
            return const LoginScreen();
        }
      },
    );
  }
}
