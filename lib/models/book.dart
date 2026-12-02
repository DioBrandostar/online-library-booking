class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.coverColor,
    this.isAvailable = true,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final int coverColor;
  final bool isAvailable;

  factory Book.fromMap(String id, Map<String, dynamic> data) {
    return Book(
      id: id,
      title: data['title'] as String? ?? 'Untitled',
      author: data['author'] as String? ?? 'Unknown author',
      category: data['category'] as String? ?? 'General',
      description: data['description'] as String? ?? '',
      coverColor: data['coverColor'] as int? ?? 0xFF2F8178,
      isAvailable: data['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'category': category,
        'description': description,
        'coverColor': coverColor,
        'isAvailable': isAvailable,
      };
}
