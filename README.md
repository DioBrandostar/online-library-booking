# Online Library Booking

A Flutter mobile application for browsing a library catalogue and reserving books, backed by Firebase Authentication and Cloud Firestore.

## Planned features

- Account registration, sign-in, and sign-out
- Browse, search, and filter the book catalogue
- View book details and availability
- Reserve available books and cancel reservations
- View reservation history and current reservations
- Manage the signed-in user's profile

## Planned technology

- **Frontend:** Flutter / Dart
- **Authentication:** Firebase Authentication
- **Database:** Cloud Firestore

## Project status

The repository is being initialized. The Flutter application structure and feature implementation will be added in stages. Firebase platform configuration is intentionally not committed: it must be generated for the Firebase project that will own the app.

## Firebase setup (when the Firebase project is ready)

1. Create or select a Firebase project.
2. Install the FlutterFire CLI and run `flutterfire configure` from the Flutter project root.
3. Enable Email/Password authentication in Firebase Authentication.
4. Create a Cloud Firestore database.
5. Deploy the Firestore security rules supplied with this project once they are added.

Do not commit service-account keys, private credentials, or local Firebase configuration secrets.

## Getting started

Flutter platform runner files (Android/iOS/etc.) are generated with Flutter tooling. From the project root, run `flutter create .` after the Dart application files have been added, then run `flutter pub get`.

