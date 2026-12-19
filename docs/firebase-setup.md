# Firebase setup

BookNest uses Firebase Authentication and Cloud Firestore. The BookNest Firebase app configuration (`lib/firebase_options.dart` and `android/app/google-services.json`) is committed so a fresh clone builds against BookNest directly; it contains only public app identifiers.

## Configure a developer machine

1. Install the Flutter SDK and verify it with `flutter doctor`.
2. Install the Firebase CLI and authenticate with `firebase login`.
3. Activate FlutterFire CLI: `dart pub global activate flutterfire_cli`.
4. From the repository root, run `flutterfire configure`.
5. Select the team's Firebase project and the Android platform (and iOS if needed).
6. Enable **Email/Password** in Firebase Authentication.
7. Create a Cloud Firestore database.

FlutterFire generates `lib/firebase_options.dart` and the native Firebase configuration. For BookNest these are committed (see above); re-run `flutterfire configure` only to point the app at a different Firebase project. Do not commit service-account keys, private credentials, or private environment files.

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

### `users/{uid}/cart/{bookId}`

One document per cart line: a snapshot of the book (same fields as `books`) plus `quantity` and `updatedAt`. The cart is loaded on sign-in and ordered books are deleted from it inside the order transaction.

### `users/{uid}/favorites/{bookId}`

One document per favorited book: a snapshot of the book plus `createdAt`.

### `orders/{orderId}`

Orders store the authenticated user's UID, delivery details, item snapshots, quantities, price snapshots, totals in piastres, currency (`EGP`), payment method/status, order status, and creation timestamp.

## Sample catalogue data

Create a few documents in the `books` collection using the schema above. Use integer values for `priceInPiastres` (for example, EGP 450 is `45000`) and set `isActive` to `true` for books that should appear in the app. The BookNest project is seeded with `clean-code`, `atomic-habits`, `the-alchemist`, `sapiens`, `dune`, and `psychology-of-money`.

## Security and demo notes

- The app's order-placement transaction re-reads book documents and validates active status, stock, and current prices before creating an order and decrementing inventory.
- This client-side transaction is a university-demo implementation, not a production trust boundary.
- `firestore.rules` in the repository root implements that model: active books are publicly readable, signed-in users may update a book only if `stock` is the only changed field (the order transaction), users can access only their own profile/cart/favorites, and orders are readable/creatable only by their owner. Deploy with `firebase deploy --only firestore:rules --project booknest-c814f`.
- The `online_demo` checkout path is simulated and does not process real payments.
- Do not deploy permissive test rules to a live project.
