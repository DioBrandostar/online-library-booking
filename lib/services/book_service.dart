import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book.dart';

class BookService {
  BookService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _books =>
      _firestore.collection('books');

  Stream<List<Book>> getBooks() {
    return _books
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Book.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<Book?> getBookById(String bookId) async {
    final doc = await _books.doc(bookId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Book.fromMap(doc.id, doc.data()!);
  }

  Future<List<Book>> searchBooks(String query) async {
    final snapshot = await _books.where('isActive', isEqualTo: true).get();

    final normalizedQuery = query.trim().toLowerCase();

    return snapshot.docs
        .map((doc) => Book.fromMap(doc.id, doc.data()))
        .where((book) =>
            book.title.toLowerCase().contains(normalizedQuery) ||
            book.author.toLowerCase().contains(normalizedQuery) ||
            book.category.toLowerCase().contains(normalizedQuery))
        .toList();
  }
}
