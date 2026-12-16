# ConnectMe

ConnectMe is the Sprint 3 capstone community app: Firebase sign-in, a live Firestore feed, a profile screen
with the phone's own camera, gallery and fingerprint hardware, and a Google map of members. It is built in
Clean Architecture with the design patterns the brief names, wired through GetIt, and it is ready to hand to
testers through Firebase App Distribution.

## Read this first: what runs today, and what needs your own accounts

Three things in this brief need credentials or hardware that belong to you, not to a repository. Everything
else is built, analysed, tested and ready.

| Area | Status in this repository | What it needs from you |
| --- | --- | --- |
| Sign-in, sign-up, live feed, profile, map UI, architecture, patterns | Built and tested. Runs in demo mode with no account at all | Nothing |
| Firebase Auth and Firestore | Code complete. Activated the moment a Firebase project is attached | Your Firebase project (about 10 minutes, steps below) |
| Google Maps tiles | Code complete. The map widget and markers are in place | Your Google Maps API key (steps below) |
| Fingerprint gate | Code complete. Runs on a device with a sensor | A phone or emulator with a fingerprint enrolled |
| Release APK, App Distribution, two testers | Documented step by step, not executed | Your machine's Android toolchain and your Firebase project |

Nothing here pretends otherwise. `lib/core/config/firebase_config.dart` holds one flag that is `false`, and the
app says "Demo mode" on the login screen while it is. No credentials, keys or testers are invented anywhere.

## Run it

```bash
flutter pub get
flutter run
```

The app opens on the login screen. Any email and a password of six characters or more signs you in, because
demo mode replaces Firebase with a local implementation of the same interfaces: the session is kept on the
device, the feed comes from the local data source, and a new post appears in it immediately. That is enough to
review every screen, every state and every transition before connecting a project.

With a Firebase project attached, the same screens call Firebase Authentication and Cloud Firestore instead.
Nothing in the presentation layer changes: the container in `lib/injection.dart` picks the implementation.

## Connect your Firebase project

1. Create a project at <https://console.firebase.google.com>.
2. Add an **Android** app with the package name `com.connectme.connectme_app`. Add an **iOS** app with the
   bundle id `com.connectme.connectmeApp` if you want to run on an iPhone.
3. In **Authentication -> Sign-in method**, enable **Email/Password**.
4. In **Firestore Database**, create a database, then paste the rules below in the **Rules** tab.
5. Install the CLI once and generate the options file from the project root:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Choose your project and the Android (and iOS) platforms. This overwrites `lib/firebase_options.dart`,
   which currently holds a placeholder that throws if anything tries to use it.
6. Set `kFirebaseConfigured = true` in `lib/core/config/firebase_config.dart`.
7. Run `flutter run` again. The demo notice disappears and the login screen now talks to your project.

### Firestore rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // A member reads and writes only their own profile document.
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    // The feed is readable by any signed-in member, and a post must carry the
    // author's own id.
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.authorId == request.auth.uid;
      allow update, delete: if false;
    }
  }
}
```

### Data model

| Collection | Document | Fields |
| --- | --- | --- |
| `users` | `users/{uid}` | `id`, `fullName`, `email`, `photoBase64` (optional), `createdAt` |
| `posts` | `posts/{autoId}` | `authorId`, `authorName`, `content`, `createdAt` (server timestamp) |

`PostModel` and `UserModel` both carry `fromJson` and `toJson`, so the same parsing path serves Firestore and
the local source.

## Add your Google Maps API key

The map screen renders without a key but shows a grey grid and a notice that says so. To see the map:

1. In the same Google Cloud project, enable **Maps SDK for Android**.
2. Create an API key and restrict it to that SDK (and to the app's package name and SHA-1).
3. Put the key in `android/app/src/main/res/values/strings.xml`, replacing
   `REPLACE_WITH_YOUR_GOOGLE_MAPS_API_KEY`.
4. Set `kMapsApiKeyConfigured = true` in `lib/core/config/maps_config.dart`.

On iOS, add `GMSServices.provideAPIKey("YOUR_KEY")` in `ios/Runner/AppDelegate.swift` after
`GeneratedPluginRegistrant.register(...)`, and follow the `google_maps_flutter` setup for the Maps SDK for iOS.

## Architecture

Clean Architecture, three layers, and the dependency rule pointing inwards. The presentation layer knows the
domain; the domain knows nothing about Flutter, Firebase or the device; the data layer implements the domain's
contracts.

| Layer | Folder | Holds | Depends on |
| --- | --- | --- | --- |
| Domain | `lib/domain` | entities (`User`, `Post`, `MemberLocation`, `DeviceProfile`, `Donation`), repository interfaces, use cases | nothing but Dart |
| Data | `lib/data` | models with JSON factories, data sources, the factory that chooses a source, repository implementations, the error mapper | domain |
| Presentation | `lib/presentation` | cubits and their states, screens, widgets | domain |
| Cross-cutting | `lib/core` | failures, the exception that carries them, validators, formatters, theme, responsive rules, config flags | nothing |
| Services | `lib/services` | thin wrappers over the plugins: Firebase Auth, Firestore, biometrics, device info, image picker, Firebase bootstrap | nothing above them |

A request walks through it like this. The floating action button opens `CreatePostSheet`, which calls
`PostCubit.publish`. The cubit calls the `CreatePost` use case, which validates and calls the
`PostRepository` interface. `PostRepositoryImpl` forwards to whatever `PostDataSourceFactory` handed it:
`FirestorePostDataSource` when a project is attached, `LocalPostDataSource` when not. A Firestore error is
turned into a `Failure` by `FirebaseErrorMapper` inside the data layer, thrown as an `AppException`, caught by
the cubit and shown through `ErrorBanner`. No Firebase type ever reaches a widget.

## The design patterns, and why each one is where it is

| Pattern | Where | Why there |
| --- | --- | --- |
| Singleton | `lib/services/firestore_service.dart` | One Firestore entry point for the app's life: a private constructor and a single `instance`. GetIt registers that same instance rather than building a second one. |
| Factory | `lib/data/datasources/post_data_source_factory.dart` | The repository asks for a source and gets Firestore or the local cache, decided in one place. A third source later is a new class plus one case here, not an edit in the repository, the use cases or the UI. |
| Builder | `lib/data/models/user_model.dart` | A user is assembled at different times from different sources. Sign-up only knows a name and an email, so only those are set; the photo field stays absent until something fills it. `build()` refuses an incomplete user. |
| Repository | `lib/domain/repositories/*` + `lib/data/repositories/*` | The domain owns the contract, the data layer owns the implementation, so the cubits depend on an interface. |
| Use case per action | `lib/domain/usecases/*` | One class, one job, one reason to change. They are the only things the cubits call. |
| Dependency injection | `lib/injection.dart` | Every repository and use case is registered in one file. Nothing constructs its own dependencies, which is what makes the widget tests possible. |
| Bloc / Cubit | `lib/presentation/blocs/*` | `AuthCubit` owns the session, `PostCubit` the feed's loading, loaded and error states, `ProfileCubit` the device facts and the photo update. |
| SOLID (the donation flow) | `lib/domain/usecases/make_donation.dart`, `lib/domain/repositories/donation_gateway.dart`, `lib/data/repositories/simulated_donation_gateway.dart` | The brief asks for payment-shaped logic to follow SOLID. The rule (minimum and maximum amounts) lives in one use case; the provider is an interface with one method; the implementation is a stand-in that moves no money. Swapping in a real provider is one line in `injection.dart`. |

## Project structure

```
connectme_app/
├── lib/
│   ├── main.dart                      # bootstrap, container, blocs, MaterialApp
│   ├── injection.dart                 # every repository, use case and cubit in GetIt
│   ├── firebase_options.dart          # placeholder replaced by `flutterfire configure`
│   ├── core/
│   │   ├── config/                    # firebase flag, maps flag
│   │   ├── constants/                 # Firestore collection names
│   │   ├── errors/                    # failures.dart, app_exception.dart
│   │   ├── theme/                     # light and dark themes
│   │   └── utils/                     # validators, date formatter, responsive rules
│   ├── data/
│   │   ├── datasources/               # post_data_source.dart, firestore + local sources, factory
│   │   ├── mappers/                   # firebase_error_mapper.dart
│   │   ├── models/                    # user_model.dart (builder), post_model.dart
│   │   └── repositories/              # post, auth, user, device, biometric, demo and simulated impls
│   ├── domain/
│   │   ├── entities/                  # user, post, member_location, device_profile, donation
│   │   ├── repositories/              # post, auth, user, device, biometric, donation_gateway
│   │   └── usecases/                  # get_posts, create_post, sign_in, sign_up, sign_out,
│   │                                  # watch_auth_state, load_profile, update_profile_photo,
│   │                                  # load_device_profile, authorize_profile_access, make_donation
│   ├── presentation/
│   │   ├── blocs/                     # auth_cubit, post_cubit, profile_cubit (+ their states)
│   │   ├── screens/                   # login, sign_up, home, profile, map, auth_gate
│   │   └── widgets/                   # post_card, member_marker, app_text_field, primary_button,
│   │                                  # error_banner, empty_state, profile_avatar, create_post_sheet
│   └── services/                      # firestore (singleton), auth, biometric, device, image, bootstrap
├── android/  ios/                     # platform folders, permissions and the Maps key entry
├── docs/
│   ├── beta-distribution.md           # the App Distribution process, step by step
│   └── screenshots/                   # where the submission screenshots go
├── test/                              # 51 tests, no Firebase project required
├── pubspec.yaml
└── README.md
```

Every screen, cubit, use case, repository, model and reusable widget has its own file. The files the brief
names in its expected tree are all present at the paths it lists; the rest are what the brief's own
requirements need once the code exists: a state file per cubit, a demo implementation of auth and user storage
so the app runs without a project, the biometric and device contracts the profile screen depends on, the error
mapper, the shared widgets, and `docs/` for the distribution process and the screenshots.

## Permissions, and what is deliberately not requested

| Platform | Permission | Why |
| --- | --- | --- |
| Android | `INTERNET` | Firestore reads and writes, and the map tiles |
| Android | `USE_BIOMETRIC` | The fingerprint gate in front of the profile screen |
| iOS | `NSPhotoLibraryUsageDescription` | Choosing a profile photo from the gallery |
| iOS | `NSFaceIDUsageDescription` | Face ID for the same gate on an iPhone |

Not requested, on purpose:

* **Camera** - the profile photo is picked from the gallery, so the camera is never opened.
* **Storage / read media images** - the gallery is opened through the system photo picker, which hands back
  one file and needs no storage permission.
* **Location** - the map shows three fixed member markers and never reads the device's position.

## Error handling

One path, from any plugin to the screen: `FirebaseErrorMapper` turns `FirebaseAuthException`,
`FirebaseException` and `PlatformException` into a `Failure` with a sentence a person can read (a wrong
password, a disabled account, an offline device, a locked-out sensor), the data layer throws it as an
`AppException`, and the cubit puts `message` into its state, where `ErrorBanner` or a SnackBar shows it. The
tests cover the mapping, the cubit states and the screens, so a failure cannot escape as an unhandled
exception.

## Verification

Run from the project root:

```bash
flutter analyze     # No issues found
flutter test        # 51 tests, all passing
dart format .       # no changes
```

| Test file | Tests | Covers |
| --- | --- | --- |
| `test/core/validators_test.dart` | 13 | The brief's four validation rules plus post content |
| `test/core/date_formatter_test.dart` | 4 | The feed's relative timestamps |
| `test/core/responsive_test.dart` | 2 | The MediaQuery width rules |
| `test/data/user_model_test.dart` | 5 | The builder sets only what it was given, and refuses an incomplete user |
| `test/data/post_model_test.dart` | 3 | `fromJson` / `toJson` / entity conversion |
| `test/data/post_data_source_factory_test.dart` | 1 | The factory hands out the local source with no Firebase project |
| `test/data/post_repository_impl_test.dart` | 2 | The repository forwards reads and writes, and the demo feed seeds three posts |
| `test/domain/usecases_test.dart` | 9 | Post use cases, the donation rules, the biometric gate's three outcomes |
| `test/presentation/auth_cubit_test.dart` | 4 | Session restore, failed sign-in, successful sign-up |
| `test/presentation/post_cubit_test.dart` | 3 | Loading to loaded, a failing stream, publish success and failure |
| `test/presentation/post_card_test.dart` | 1 | The card shows author, text and relative time |
| `test/presentation/login_screen_test.dart` | 2 | Inline validation on submit, the demo notice |
| `test/app_boot_test.dart` | 2 | The real widget tree and container: boots to login, signs in, reaches the feed, publishes a post |

What this repository does **not** claim, because it could not be done here:

* No release APK was built and no build was distributed: this machine has no Android SDK.
* No Firebase project was created, so Firebase Auth and Firestore were never exercised against a live project.
  The code paths are written and analysed; they are unproven until you connect yours.
* The biometric prompt was never shown on a real sensor; the gate's logic is unit tested.
* The screenshots the brief asks for are yours to capture on a device. `docs/screenshots/` lists the seven
  files and how to reach each screen.

## Beta distribution

The full process is in [`docs/beta-distribution.md`](docs/beta-distribution.md): build the release APK, upload
it with the Firebase CLI, add two tester emails, confirm the invitations, and the screenshots to capture at
each step. It is written so it can be followed start to finish on your machine.

## Screenshots for the submission

| File | Screen |
| --- | --- |
| `docs/screenshots/01-login-and-sign-up.png` | Login and Sign Up |
| `docs/screenshots/02-home-feed.png` | Home feed with Firestore posts |
| `docs/screenshots/03-biometric-prompt.png` | The fingerprint prompt before the profile opens |
| `docs/screenshots/04-profile.png` | Profile with device info and the profile photo |
| `docs/screenshots/05-map.png` | Community Map with markers and an open info window |
| `docs/screenshots/06-app-distribution.png` | The App Distribution dashboard with the APK and two testers |
| `docs/screenshots/07-tester-invitation.png` | The tester's invitation email |

## Where each requirement lives

| Brief requirement | Where it is |
| --- | --- |
| 1 - Login screen with email and password, connected to Firebase Auth | `login_screen.dart`, `auth_repository_impl.dart`, `services/auth_service.dart` |
| 1 - Sign up with four validated fields | `sign_up_screen.dart`, `core/utils/validators.dart` |
| 1 - Navigate to Home on success, show the Firebase error on failure | `auth_cubit.dart`, `auth_gate.dart`, `data/mappers/firebase_error_mapper.dart` |
| 1 - Persist the session and skip login on restart | `AuthCubit.start()` listening to `AuthRepository.authStateChanges()`; the demo repository keeps the session in `shared_preferences` so the behaviour is visible without Firebase |
| 1 - A dedicated AuthCubit | `presentation/blocs/auth_cubit.dart` |
| 2 - Real-time Firestore feed | `data/datasources/firestore_post_datasource.dart` (`snapshots()`) |
| 2 - Card with author, content and timestamp | `presentation/widgets/post_card.dart`, `core/utils/date_formatter.dart` |
| 2 - Floating action button opens a post form | `home_screen.dart`, `presentation/widgets/create_post_sheet.dart` |
| 2 - PostCubit with loading, loaded and error | `presentation/blocs/post_cubit.dart`, `post_state.dart` |
| 2 - PostRepository uses the Factory pattern for its source | `data/datasources/post_data_source_factory.dart` |
| 3 - Profile icon triggers biometrics before navigating | `home_screen.dart` (`_openProfile`), `domain/usecases/authorize_profile_access.dart`, `services/biometric_service.dart` |
| 3 - Profile shows photo, name, email, device model and OS | `profile_screen.dart`, `services/device_service.dart` (device_info_plus) |
| 3 - Update the photo with image_picker, stored in Firestore, reflected immediately | `services/image_service.dart`, `domain/usecases/update_profile_photo.dart`, `data/repositories/firestore_user_repository.dart`, `profile_cubit.dart` |
| 3 - User built with the Builder pattern, only provided fields set | `data/models/user_model.dart` (`UserModelBuilder`) |
| 4 - Map screen titled "Community Map" with a full-screen map | `presentation/screens/map_screen.dart` |
| 4 - Three hardcoded members in different cities, info window on tap | `map_screen.dart` (`_members`, `InfoWindow`), `presentation/widgets/member_marker.dart` |
| 5 - Clean Architecture folder structure | `lib/domain`, `lib/data`, `lib/presentation`, `lib/core` |
| 5 - Every repository and use case in GetIt | `lib/injection.dart` |
| 5 - Singleton Firestore service | `lib/services/firestore_service.dart` |
| 5 - Factory for the post data source | `lib/data/datasources/post_data_source_factory.dart` |
| 5 - Builder for the user model | `lib/data/models/user_model.dart` |
| 5 - Payment-shaped logic follows SOLID | `make_donation.dart`, `donation_gateway.dart`, `simulated_donation_gateway.dart` |
| 6 - Release APK, App Distribution, two testers, screenshots | `docs/beta-distribution.md`, plus the two screenshot rows above |
| Non-functional - public repository, README with architecture, permissions and distribution | this file and `docs/beta-distribution.md` |
| Non-functional - one file per screen, bloc, use case, repository, model, widget | the tree above |
| Non-functional - `fromJson` / `toJson` on models | `user_model.dart`, `post_model.dart` |
| Non-functional - short comments where each pattern is applied | every bloc, the factory, the builder, the singleton and the donation use case |
| Non-functional - friendly messages, no unhandled exceptions | `firebase_error_mapper.dart`, `error_banner.dart`, the `AppException` path above |
| Non-functional - responsive with MediaQuery | `core/utils/responsive.dart`, used by the login and sign-up forms |
| Non-functional - no duplicate logic | one error mapper, one validator set, one avatar widget, one text field, one button, one formatter |
| Non-functional - no unused code, imports or packages | `flutter analyze` is clean and every dependency is used |
| Non-functional - `dart format .` | run before publishing |

## Notes and honest limitations

* The profile photo is stored as a base64 field on the user document, which is what the brief asks for
  ("uploaded to Firestore"). The picker resizes to 480 px and refuses anything still over the limit, because a
  Firestore document may not exceed 1 MB. Firebase Storage would be the production choice for larger images.
* The map's three members are hardcoded, as the brief specifies. `MemberLocation` is an entity, so loading
  them from Firestore later needs no change to the map screen.
* The donation flow is a simulation that moves no money. It exists to show the SOLID shape the brief asks for.
* On a device with no fingerprint sensor the gate cannot run, so the app says so and offers "Open profile
  anyway" from that dialog. On a device with a sensor, the profile only opens after a successful scan.
* The app uses `package:material_ui` for its widgets, which is where this Flutter SDK moved the Material
  widgets; `flutter analyze` reports no deprecation notices because of it.
