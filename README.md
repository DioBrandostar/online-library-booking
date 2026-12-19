# BookNest

BookNest is a Flutter mobile bookstore application built with Firebase. Users can browse a live book catalogue, add physical books to a cart, place demo orders, and review their order history.

This is a university project. The online payment option is a **simulation only**: it does not connect to a payment gateway or charge money.

## Features

- Firebase Authentication: registration, sign-in, password reset, profile, and sign-out.
- Live catalogue backed by Cloud Firestore.
- Search by book title, author, or category, plus category filtering.
- Book details, availability, and quantity selection.
- Favorites / wishlist per user, persisted in Firestore (`users/{uid}/favorites`).
- Shopping cart with quantity updates and totals in EGP, persisted per user in Firestore (`users/{uid}/cart`) and restored on sign-in.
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
    favorites_screen.dart
    order_history_screen.dart
  services/
    auth_service.dart
    book_service.dart
    cart_service.dart
    favorites_service.dart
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

The BookNest Firebase app configuration (`lib/firebase_options.dart` and `android/app/google-services.json`) is committed so a fresh clone builds against the BookNest project directly. These files contain only public app identifiers (project/app IDs and the Android API key restricted to this app); never commit service-account keys or private credentials. To use a different Firebase project, re-run `flutterfire configure`.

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

Under `users/{uid}`:

- `cart/{bookId}` — one document per cart line holding a book snapshot plus `quantity`; the cart survives app restarts and sign-out/sign-in, and ordered books are removed from it inside the order transaction.
- `favorites/{bookId}` — one document per favorited book holding a book snapshot.

## Important project limitations

- The cart is cleared in Firestore as part of the order transaction; if an order fails, the cart is left unchanged.
- The `online_demo` payment option is simulated; no real payment is processed.
- Firestore transaction logic in the client is suitable for demonstrating the workflow, not a production payment or inventory system. `firestore.rules` restricts clients to reading active books, updating only `stock`, and accessing only their own profile/cart/favorites/orders; a production deployment should still move order/payment validation to trusted server-side code.
- Product cover images are loaded from `coverUrl`; point it at a Firebase Storage download URL (or any public image URL) and the card/detail/cart screens display it, falling back to a placeholder when empty.

## Verification

The repository includes unit tests for the book model, cart service, and favorites service, and GitHub Actions runs `flutter analyze` and `flutter test` on pushes and pull requests. The integrated flows (catalogue browsing, book details, cart totals, cash-on-delivery checkout, order history, stock updates, simulated payment success and failure) were manually exercised on a physical Android device.
