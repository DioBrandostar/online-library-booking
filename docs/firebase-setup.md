# Firebase setup

BookNest uses Firebase Authentication and Cloud Firestore. Firebase platform configuration is generated locally and is intentionally excluded from Git.

## Configure a developer machine

1. Install the Flutter SDK and verify it with `flutter doctor`.
2. Install the Firebase CLI and authenticate with `firebase login`.
3. Activate FlutterFire CLI: `dart pub global activate flutterfire_cli`.
4. From the repository root, run `flutterfire configure`.
5. Select the team's Firebase project and the Android platform (and iOS if needed).
6. Enable **Email/Password** in Firebase Authentication.
7. Create a Cloud Firestore database.

FlutterFire generates `lib/firebase_options.dart` and the native Firebase configuration. These files are ignored by Git, so every developer must configure their local checkout. Do not commit service-account keys, private credentials, or private environment files.

## Firestore collections

### `books/{bookId}`

The catalogue queries documents where `isActive == true`.

| Field | Type | Description |
|---|---|---|
| `title` | string | Book title |
| `author` | string | Author |
| `category` | string | Catalogue category |
| `description` | string | Book description |
| `priceInPiastres` | number | Integer price; 100 piastres = EGP 1 |
| `stock` | number | Available quantity |
| `coverUrl` | string | Optional cover image URL |
| `isActive` | boolean | Whether the book is listed |
| `isbn`, `publisher` | string | Optional metadata |

### `users/{uid}`

Authentication profile documents are keyed by the Firebase Authentication UID and include the user's name, email, UID, and creation timestamp.

### `orders/{orderId}`

Orders store the authenticated user's UID, delivery details, item snapshots, quantities, price snapshots, totals in piastres, currency (`EGP`), payment method/status, order status, and creation timestamp.

## Sample catalogue data

Create a few documents in the `books` collection using the schema above. Use integer values for `priceInPiastres` (for example, EGP 450 is `45000`) and set `isActive` to `true` for books that should appear in the app.

## Security and demo notes

- The app's order-placement transaction re-reads book documents and validates active status, stock, and current prices before creating an order and decrementing inventory.
- This client-side transaction is a university-demo implementation, not a production trust boundary.
- Before any public or production deployment, define and test Firestore Security Rules so users can read the intended catalogue, access only their own profile/orders, and cannot arbitrarily edit prices, stock, or order totals.
- The `online_demo` checkout path is simulated and does not process real payments.
- Do not deploy permissive test rules to a live project.
