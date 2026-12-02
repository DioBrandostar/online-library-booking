import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({required this.book, super.key});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final cover = Color(book.coverColor);

    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 270,
            decoration: BoxDecoration(
              color: cover,
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  color: Colors.white70,
                  size: 36,
                ),
                const Spacer(),
                Text(
                  book.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.category.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            book.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'by ${book.author}',
            style: const TextStyle(color: AppTheme.muted, fontSize: 15),
          ),
          const SizedBox(height: 22),
          const Text(
            'ABOUT THIS BOOK',
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            book.description,
            style: const TextStyle(
              height: 1.6,
              color: AppTheme.ink,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: book.isAvailable
                ? () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Reservations will be enabled after Firebase setup.',
                        ),
                      ),
                    )
                : null,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: Text(book.isAvailable ? 'Reserve this book' : 'Unavailable'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
