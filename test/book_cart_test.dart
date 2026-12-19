import 'package:flutter_test/flutter_test.dart';
import 'package:online_library_booking/models/book.dart';
import 'package:online_library_booking/services/cart_service.dart';

Book sampleBook({int stock = 5, int price = 12500}) => Book(
      id: 'book-1',
      title: 'Test Book',
      author: 'Test Author',
      category: 'Fiction',
      description: 'A test description',
      priceInPiastres: price,
      stock: stock,
    );

void main() {
  group('Book', () {
    test('converts piastres to EGP and reports availability', () {
      final book = sampleBook();

      expect(book.price, 125.0);
      expect(book.isAvailable, isTrue);
      expect(sampleBook(stock: 0).isAvailable, isFalse);
    });

    test('round-trips its Firestore map', () {
      final original = sampleBook();
      final restored = Book.fromMap('book-1', original.toMap());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.priceInPiastres, original.priceInPiastres);
      expect(restored.stock, original.stock);
    });
  });

  group('CartService', () {
    test('adds items and calculates quantity and total', () {
      final cart = CartService();

      expect(cart.addItem(sampleBook(), 2), isTrue);
      expect(cart.itemCount, 2);
      expect(cart.totalInPiastres, 25000);

      cart.updateQuantity('book-1', 3);
      expect(cart.itemCount, 3);
      expect(cart.totalInPiastres, 37500);
    });

    test('rejects quantities above stock and non-positive quantities', () {
      final cart = CartService();

      expect(cart.addItem(sampleBook(stock: 2), 3), isFalse);
      expect(cart.addItem(sampleBook(), 0), isFalse);
      expect(cart.itemCount, 0);
    });

    test('removes items and clears the cart', () {
      final cart = CartService();
      cart.addItem(sampleBook(), 1);
      cart.removeItem('book-1');
      expect(cart.itemCount, 0);

      cart.addItem(sampleBook(), 2);
      cart.clear();
      expect(cart.items, isEmpty);
      expect(cart.totalInPiastres, 0);
    });
  });
}
