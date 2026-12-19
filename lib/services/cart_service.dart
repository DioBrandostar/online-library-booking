import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';

class CartItem {
  CartItem({
    required this.book,
    required this.quantity,
  });

  final Book book;
  int quantity;

  int get totalInPiastres => book.priceInPiastres * quantity;
}

/// Shopping cart kept in memory for instant UI updates and persisted to
/// Firestore at `users/{uid}/cart/{bookId}` when a user is bound.
///
/// The synchronous API (addItem/updateQuantity/removeItem/clear) is the
/// same one the screens already use, so it stays easy to explain and test.
/// Persistence writes are fire-and-forget: the local cart updates first,
/// then the copy in Firestore follows. While bound, a Firestore snapshot
/// listener reloads the cart (for example after signing in on a new
/// device), and that remote copy wins.
class CartService extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  String? _userId;
  FirebaseFirestore? _firestore;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<User?>? _authSubscription;

  List<CartItem> get items => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (total, item) => total + item.quantity);

  int get totalInPiastres => _items.values.fold(
        0,
        (total, item) => total + item.totalInPiastres,
      );

  bool addItem(Book book, int quantity) {
    if (quantity <= 0 || quantity > book.stock) {
      return false;
    }

    final existing = _items[book.id];

    if (existing != null) {
      final newQuantity = existing.quantity + quantity;

      if (newQuantity > book.stock) {
        return false;
      }

      existing.quantity = newQuantity;
      _saveItem(existing);
    } else {
      final item = CartItem(
        book: book,
        quantity: quantity,
      );
      _items[book.id] = item;
      _saveItem(item);
    }

    notifyListeners();
    return true;
  }

  void updateQuantity(String bookId, int quantity) {
    final item = _items[bookId];

    if (item == null) return;

    if (quantity <= 0) {
      _items.remove(bookId);
      _deleteItem(bookId);
    } else if (quantity <= item.book.stock) {
      item.quantity = quantity;
      _saveItem(item);
    }

    notifyListeners();
  }

  void removeItem(String bookId) {
    _items.remove(bookId);
    _deleteItem(bookId);
    notifyListeners();
  }

  /// Empties the cart locally and deletes the persisted cart documents.
  /// Used after an order is placed. For sign-out use [detachUser], which
  /// keeps the remote cart intact for the next sign-in.
  void clear() {
    _items.clear();
    notifyListeners();
    unawaited(_clearRemote());
  }

  /// Follows the Firebase auth state: binds to each signed-in user's
  /// cart and detaches on sign-out. Wired up once in main.dart.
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

  /// Binds the cart to a signed-in user and loads their Firestore cart.
  /// Calling it again for the same user is a no-op.
  void bindUser(String uid, FirebaseFirestore firestore) {
    if (_userId == uid && _firestore == firestore) return;

    _subscription?.cancel();
    _userId = uid;
    _firestore = firestore;
    _items.clear();

    _subscription = _cartCollection().snapshots().listen((snapshot) {
      _items.clear();
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
        if (quantity <= 0) continue;
        _items[doc.id] = CartItem(
          book: Book.fromMap(doc.id, data),
          quantity: quantity,
        );
      }
      notifyListeners();
    }, onError: (_) {
      // Keep the in-memory cart if the remote load fails.
    });
  }

  /// Unbinds from the current user (sign-out) without deleting their
  /// persisted cart.
  void detachUser() {
    _subscription?.cancel();
    _subscription = null;
    _userId = null;
    _firestore = null;
    _items.clear();
    notifyListeners();
  }

  CollectionReference<Map<String, dynamic>> _cartCollection() {
    return _firestore!.collection('users').doc(_userId).collection('cart');
  }

  void _saveItem(CartItem item) {
    if (_userId == null || _firestore == null) return;
    unawaited(
      _cartCollection().doc(item.book.id).set({
        ...item.book.toMap(),
        'bookId': item.book.id,
        'quantity': item.quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  void _deleteItem(String bookId) {
    if (_userId == null || _firestore == null) return;
    unawaited(_cartCollection().doc(bookId).delete());
  }

  Future<void> _clearRemote() async {
    if (_userId == null || _firestore == null) return;
    final snapshot = await _cartCollection().get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore!.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
