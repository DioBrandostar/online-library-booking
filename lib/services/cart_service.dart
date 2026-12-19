
import 'package:flutter/foundation.dart';

import '../models/book.dart';

class CartItem {
  CartItem({
    required this.book,
    required this.quantity,
  });

  final Book book;
  int quantity;

  int get totalInPiastres =>
      book.priceInPiastres * quantity;
}

class CartService extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  int get totalInPiastres =>
      _items.values.fold(
        0,
        (sum, item) => sum + item.totalInPiastres,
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
    } else {
      _items[book.id] = CartItem(
        book: book,
        quantity: quantity,
      );
    }

    notifyListeners();
    return true;
  }

  void updateQuantity(String bookId, int quantity) {
    final item = _items[bookId];

    if (item == null) return;

    if (quantity <= 0) {
      _items.remove(bookId);
    } else if (quantity <= item.book.stock) {
      item.quantity = quantity;
    }

    notifyListeners();
  }

  void removeItem(String bookId) {
    _items.remove(bookId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
