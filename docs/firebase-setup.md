# Firebase setup

Firebase credentials are intentionally excluded from Git.

## Configure a local development environment

1. Install the Flutter SDK and confirm `flutter doctor` passes.
2. Install the Firebase CLI and authenticate with `firebase login`.
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`.
4. From the project root, run: `flutterfire configure`.
5. Select the Firebase project and the Android/iOS platforms being developed.
6. Enable **Email/Password** in Firebase Authentication.
7. Create a Cloud Firestore database.

The generated `lib/firebase_options.dart` and native Firebase configuration files are ignored by Git. Each developer should configure their own local environment against the team's shared Firebase project.

## Integration note

The current app shell intentionally runs in catalogue demo mode and does not initialize Firebase yet. Firebase Authentication and Firestore packages are declared; wiring the app to the team's actual Firebase project is the next integration step once the project and platform targets are confirmed.

Never commit service-account JSON files or private credentials.
