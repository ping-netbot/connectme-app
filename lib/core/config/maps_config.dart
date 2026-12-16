/// Whether a Google Maps API key has been added to the Android manifest.
///
/// The key belongs to the person running the app (it is tied to their Google
/// Cloud project and billing account), so the repository ships a placeholder and
/// the map screen says so until it is replaced. Set this to true once
/// `android/app/src/main/res/values/strings.xml` holds a real key.
const bool kMapsApiKeyConfigured = false;

const String kMapsKeyNotice =
    'Google Maps needs an API key. Add yours to '
    'android/app/src/main/res/values/strings.xml and set kMapsApiKeyConfigured '
    'in lib/core/config/maps_config.dart. The steps are in the README.';
