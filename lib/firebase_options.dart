// Placeholder for the file FlutterFire generates.
//
// Do not hand-edit this file. With a Firebase project of your own, run:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// That command overwrites this file with your project's real options, then you
// set `kFirebaseConfigured = true` in lib/core/config/firebase_config.dart.
//
// It stays a valid Dart file so the project compiles and analyses cleanly before
// anyone connects a project.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  /// Never called while `kFirebaseConfigured` is false: FirebaseBootstrap checks
  /// the flag first and skips initialisation entirely.
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure` to replace '
      'lib/firebase_options.dart with your project options, then set '
      'kFirebaseConfigured = true in lib/core/config/firebase_config.dart.',
    );
  }
}
