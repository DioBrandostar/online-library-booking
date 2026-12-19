class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.priceInPiastres,
    required this.stock,
    this.coverUrl = '',
    this.isbn,
    this.publisher,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final int priceInPiastres;
  final int stock;
  final String coverUrl;
  final String? isbn;
  final String? publisher;

  double get price => priceInPiastres / 100;

  bool get isAvailable => stock > 0;

  factory Book.fromMap(String id, Map<String, dynamic> data) {
    return Book(
      id: id,
      title: data['title'] as String? ?? 'Untitled',
      author: data['author'] as String? ?? 'Unknown author',
      category: data['category'] as String? ?? 'General',
      description: data['description'] as String? ?? '',
      priceInPiastres:
          (data['priceInPiastres'] as num?)?.toInt() ?? 0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      coverUrl: data['coverUrl'] as String? ?? '',
      isbn: data['isbn'] as String?,
      publisher: data['publisher'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'priceInPiastres': priceInPiastres,
      'stock': stock,
      'coverUrl': coverUrl,
      'isbn': isbn,
      'publisher': publisher,
    };
  }
}