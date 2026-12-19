import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';

/// Favorites / wishlist for the signed-in user.
///
/// Kept in memory for instant heart-icon updates and persisted to
/// Firestore at `users/{uid}/favorites/{bookId}` (a snapshot of the book)
/// when a user is bound, mirroring how the cart is stored. The snapshot
/// listener in [bindUser] reloads the list after sign-in.
class FavoritesService extends ChangeNotifier {
  final Map<String, Book> _favorites = {};

  String? _userId;
  FirebaseFirestore? _firestore;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<User?>? _authSubscription;

  List<Book> get favorites {
    final books = _favorites.values.toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    return books;
  }

  Set<String> get favoriteIds => _favorites.keys.toSet();

  int get count => _favorites.length;

  bool isFavorite(String bookId) => _favorites.containsKey(bookId);

  /// Toggles [book] in the favorites list. Returns the new state:
  /// true if the book is now a favorite.
  bool toggle(Book book) {
    if (_favorites.containsKey(book.id)) {
      _favorites.remove(book.id);
      _deleteFavorite(book.id);
      notifyListeners();
      return false;
    }

    _favorites[book.id] = book;
    _saveFavorite(book);
    notifyListeners();
    return true;
  }

  /// Follows the Firebase auth state: binds to each signed-in user's
  /// favorites and detaches on sign-out. Wired up once in main.dart.
  void bindToAuth(FirebaseAuth auth, FirebaseFirestore firestore) {
    _authSubscription?.cancel();
    _authSubscription = auth.authStateChanges().listen((user) {
      if (user == null) {
        detachUser();
      } else {
        bindUser(user.uid, firestore);
      }
    });
  }

  /// Binds favorites to a signed-in user and loads their Firestore
  /// documents. Calling it again for the same user is a no-op.
  void bindUser(String uid, FirebaseFirestore firestore) {
    if (_userId == uid && _firestore == firestore) return;

    _subscription?.cancel();
    _userId = uid;
    _firestore = firestore;
    _favorites.clear();

    _subscription = _favoritesCollection().snapshots().listen((snapshot) {
      _favorites.clear();
      for (final doc in snapshot.docs) {
        _favorites[doc.id] = Book.fromMap(doc.id, doc.data());
      }
      notifyListeners();
    }, onError: (_) {
      // Keep the in-memory favorites if the remote load fails.
    });
  }

  /// Unbinds from the current user (sign-out) without deleting their
  /// persisted favorites.
  void detachUser() {
    _subscription?.cancel();
    _subscription = null;
    _userId = null;
    _firestore = null;
    _favorites.clear();
    notifyListeners();
  }

  CollectionReference<Map<String, dynamic>> _favoritesCollection() {
    return _firestore!.collection('users').doc(_userId).collection('favorites');
  }

  void _saveFavorite(Book book) {
    if (_userId == null || _firestore == null) return;
    unawaited(
      _favoritesCollection().doc(book.id).set({
        ...book.toMap(),
        'bookId': book.id,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  void _deleteFavorite(String bookId) {
    if (_userId == null || _firestore == null) return;
    unawaited(_favoritesCollection().doc(bookId).delete());
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
