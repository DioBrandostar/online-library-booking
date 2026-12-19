# BookNest

BookNest is a Flutter mobile bookstore application built with Firebase. Users can browse a live book catalogue, add physical books to a cart, place demo orders, and review their order history.

This is a university project. The online payment option is a **simulation only**: it does not connect to a payment gateway or charge money.

## Features

- Firebase Authentication: registration, sign-in, password reset, profile, and sign-out.
- Live catalogue backed by Cloud Firestore.
- Search by book title, author, or category, plus category filtering.
- Book details, availability, and quantity selection.
- Shopping cart with quantity updates and totals in EGP.
- Checkout with cash on delivery or simulated online payment.
- Order history for the signed-in user.
- Firestore transaction for order placement: rechecks current book availability, stock, and price, then creates the order and updates inventory atomically.

## Tech stack

- Flutter and Dart
- Firebase Authentication
- Cloud Firestore
- Provider for app state management

## Project structure

```text
lib/
  main.dart                 App entry point and Firebase initialization
  app.dart                  App shell and authentication gate
  models/                   Book data model
  providers/                Authentication state
  screens/
    auth/                   Authentication and profile screens
    home_screen.dart        Catalogue, search, and category filters
    book_details_screen.dart
    cart_screen.dart
    checkout_screen.dart
    order_history_screen.dart
  services/
    auth_service.dart
    book_service.dart
    cart_service.dart
    order_service.dart
  theme/
  widgets/
    book_card.dart
docs/
  firebase-setup.md
test/
```

## Getting started

### Requirements

- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`
- Android Studio / Android SDK for Android development
- A Firebase project with Authentication and Cloud Firestore enabled

### Configure Firebase

1. Install and sign in to the Firebase CLI.
2. Activate FlutterFire CLI: `dart pub global activate flutterfire_cli`.
3. From the repository root, run `flutterfire configure` and select the team's Firebase project and Android platform.
4. Enable Email/Password under Firebase Authentication.
5. Create a Cloud Firestore database.
6. Follow [the Firebase setup guide](docs/firebase-setup.md) for the expected collections and sample catalogue data.

Generated Firebase configuration files are intentionally ignored by Git. Each developer must configure their local environment. Never commit service-account keys or private credentials.

### Run the app

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Firestore data

The catalogue reads active documents from `books`. Each book document uses these fields:

| Field | Type | Notes |
|---|---|---|
| `title`, `author`, `category`, `description` | string | Book information |
| `priceInPiastres` | number | Integer amount; 100 piastres = EGP 1 |
| `stock` | number | Available physical copies |
| `isActive` | boolean | Only active books appear in the catalogue |
| `coverUrl` | string | Optional image URL |
| `isbn`, `publisher` | string | Optional metadata |

Orders are written to `orders` and associated with the authenticated user's UID. User profile documents are stored in `users`.

## Important project limitations

- The cart is held in memory and is cleared when the app process is restarted.
- The `online_demo` payment option is simulated; no real payment is processed.
- Firestore transaction logic in the client is suitable for demonstrating the workflow, not a production payment or inventory system. Production deployment requires carefully tested Firestore Security Rules and trusted server-side order/payment validation.
- Firebase platform configuration is not included in the repository; configure it locally as described above.

## Verification

The project was manually exercised on a physical Android device. Catalogue browsing, book details, cart totals, cash-on-delivery checkout, order history, stock updates, simulated payment success, and simulated payment failure were checked. Run the automated checks above after making changes.
