import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'injection.dart';
import 'presentation/blocs/auth_cubit.dart';
import 'presentation/blocs/post_cubit.dart';
import 'presentation/screens/auth_gate.dart';
import 'services/firebase_bootstrap.dart';

/// Entry point.
///
/// Order matters: Firebase starts first (when a project is attached), then the
/// container is built, then the app runs. Both steps are awaited so no screen ever
/// reads a half-built container.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bool firebaseReady = await FirebaseBootstrap.initialize();
  await configureDependencies(firebaseReady: firebaseReady);
  runApp(const ConnectMeApp());
}

class ConnectMeApp extends StatelessWidget {
  const ConnectMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(
            watchAuthStateUseCase: sl(),
            signInUseCase: sl(),
            signUpUseCase: sl(),
            signOutUseCase: sl(),
          )..start(),
        ),
        BlocProvider<PostCubit>(
          create: (_) => PostCubit(
            getPosts: sl(),
            createPost: sl(),
            sourceLabel: postSourceLabel(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'ConnectMe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const AuthGate(),
      ),
    );
  }
}
