/// Whether this build has a Firebase project attached.
///
/// The repository ships without one on purpose: the Firebase project belongs to
/// the person running the app. Follow "Connect your Firebase project" in the
/// README, run `flutterfire configure`, then flip this flag to true. Until then
/// the app runs in demo mode against an in-memory data source, so the UI can be
/// reviewed without anyone's credentials.
const bool kFirebaseConfigured = false;

/// Shown in the app and in the README while the flag above is false.
const String kDemoModeNotice =
    'Demo mode: no Firebase project is attached, so sign-in and posts use the '
    'local data source. See the README to connect your own Firebase project.';
