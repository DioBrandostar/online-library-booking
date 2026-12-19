import 'package:flutter_test/flutter_test.dart';
import 'package:online_library_booking/models/book.dart';
import 'package:online_library_booking/services/favorites_service.dart';

Book sampleBook({String id = 'book-1', String title = 'Test Book'}) => Book(
      id: id,
      title: title,
      author: 'Test Author',
      category: 'Fiction',
      description: 'A test description',
      priceInPiastres: 12500,
      stock: 5,
    );

void main() {
  group('FavoritesService', () {
    test('toggle adds and removes a favorite', () {
      final favorites = FavoritesService();
      final book = sampleBook();

      expect(favorites.isFavorite(book.id), isFalse);
      expect(favorites.toggle(book), isTrue);
      expect(favorites.isFavorite(book.id), isTrue);
      expect(favorites.count, 1);
      expect(favorites.favoriteIds, {book.id});

      expect(favorites.toggle(book), isFalse);
      expect(favorites.isFavorite(book.id), isFalse);
      expect(favorites.count, 0);
      expect(favorites.favorites, isEmpty);
    });

    test('lists favorites sorted by title', () {
      final favorites = FavoritesService()
        ..toggle(sampleBook(id: 'b2', title: 'Zebra Tales'))
        ..toggle(sampleBook(id: 'b1', title: 'Alpha Tales'));

      expect(
        favorites.favorites.map((book) => book.id),
        ['b1', 'b2'],
      );
    });

    test('detachUser clears the local favorites on sign-out', () {
      final favorites = FavoritesService()..toggle(sampleBook());

      favorites.detachUser();

      expect(favorites.favorites, isEmpty);
      expect(favorites.isFavorite('book-1'), isFalse);
    });
  });
}
