# Beta distribution with Firebase App Distribution

This is the process for putting a ConnectMe build in two testers' hands. It is written to be followed start to
finish on your machine, because two parts of it cannot happen anywhere else: building the APK needs the Android
toolchain, and distributing it needs your Firebase project and your testers' email addresses.

Nothing in this repository has been distributed. The steps below are the ones to run, and the two screenshots
the brief asks for are captured at the end.

## Before you start

* The Firebase project from the README, with the Android app `com.connectme.connectme_app` added.
* `kFirebaseConfigured = true` in `lib/core/config/firebase_config.dart`.
* The Android SDK on this machine (`flutter doctor` shows a green check for Android toolchain).
* The Firebase CLI:

  ```bash
  npm install -g firebase-tools
  firebase login
  ```

* Two tester email addresses.

## 1. Build the release APK

```bash
flutter build apk --release
```

The APK lands in `build/app/outputs/flutter-apk/app-release.apk`.

The generated `android/app/build.gradle.kts` signs release builds with the debug key so the app runs without a
keystore. For a build you hand to testers, add your own keystore first:

```bash
keytool -genkey -v -keystore ~/connectme-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then create `android/key.properties` (it is already git-ignored) with the store path, password and alias, and
point `signingConfigs` at it in `android/app/build.gradle.kts`. Without this, Android will refuse to install a
later build signed with a different key, which is the most common "it will not update" complaint from testers.

**Screenshot to capture:** the console output of the build, showing the APK path and size. This is not one of
the seven the brief lists, but it is useful evidence that the build came from this repository.

## 2. Find the App ID

In the Firebase console open **Project settings -> Your apps -> the Android app**, and copy the **App ID**. It
looks like `1:1234567890:android:abcdef1234567890`.

## 3. Create a tester group

In the console open **App Distribution -> Testers & Groups -> Add group**, name it `testers`, and add both
email addresses.

## 4. Distribute

```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
  --app 1:1234567890:android:abcdef1234567890 \
  --groups "testers" \
  --release-notes "ConnectMe beta 1: Firebase sign-in, live feed, profile with biometric gate, community map."
```

The CLI prints a release link and a tester count. The same upload can be done from the console with
**App Distribution -> Releases -> Upload**, which is where the next screenshot comes from.

**Screenshot to capture:** `docs/screenshots/06-app-distribution.png` - the App Distribution release page
showing the uploaded APK and both testers with their status.

## 5. Confirm the testers received it

Each tester gets an email from Firebase with an install link. On Android they install the **App Tester** app,
sign in with the invited address, and install the build from there. The console's release page then shows each
tester as **Invited**, then **Accepted** once they open the invitation, then **Installed** after the build is on
their phone.

Ask both testers to open the app once and confirm it reached the login screen. A build that installs but
crashes on launch is not a successful distribution, and the console will not tell you.

**Screenshot to capture:** `docs/screenshots/07-tester-invitation.png` - the invitation email a tester
received, showing the release name and the install link.

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `App Distribution could not find the app` | The App ID belongs to another project, or the Android app was never added | Copy the App ID from Project settings again |
| Tester sees "app not installed" | The phone already has a build signed with a different key | Uninstall the old app, or keep one keystore for every build |
| App installs but crashes on launch | `google-services.json` or the options file is missing, so Firebase cannot start | Run `flutterfire configure` again, then rebuild |
| Tester never receives the email | The address is not in the group, or it went to spam | Check the group, then resend from the release page |
