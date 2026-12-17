import 'package:firebase_core/firebase_core.dart';

import '../core/config/firebase_config.dart';
import '../firebase_options.dart';

/// Starts Firebase when a project is attached, and reports whether it did.
///
/// While `kFirebaseConfigured` is false this does nothing at all, so the app boots
/// into demo mode instead of crashing on a missing google-services file.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<bool> initialize() async {
    if (!kFirebaseConfigured) {
      return false;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return true;
    } catch (error) {
      // The app still runs: injection.dart falls back to the demo repositories,
      // and the login screen explains that Firebase could not start.
      // ignore: avoid_print
      print('Firebase could not start: $error');
      return false;
    }
  }
}
