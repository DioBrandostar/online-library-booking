import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/cart_service.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({required this.book, super.key});

  final Book book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book details'),
        actions: [
          Consumer<FavoritesService>(
            builder: (context, favorites, child) {
              final isFavorite = favorites.isFavorite(book.id);
              return IconButton(
                tooltip:
                    isFavorite ? 'Remove from favorites' : 'Add to favorites',
                onPressed: () {
                  final isNowFavorite = favorites.toggle(book);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isNowFavorite
                            ? 'Added ${book.title} to favorites.'
                            : 'Removed ${book.title} from favorites.',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 270,
            decoration: BoxDecoration(
              color: const Color(0xFF315C70),
              borderRadius: BorderRadius.circular(22),
            ),
            clipBehavior: Clip.antiAlias,
            child: book.coverUrl.isNotEmpty
                ? Image.network(
                    book.coverUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(book),
                  )
                : _buildPlaceholder(book),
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
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'EGP ${book.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppTheme.teal,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.circle,
                size: 10,
                color: book.isAvailable ? AppTheme.teal : Colors.redAccent,
              ),
              const SizedBox(width: 7),
              Text(
                book.isAvailable
                    ? '${book.stock} copies available'
                    : 'Out of stock',
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
          const SizedBox(height: 28),
          if (book.isAvailable) ...[
            const Text(
              'QUANTITY',
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton.outlined(
                  onPressed:
                      _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                  ),
                  child: Text(
                    '$_quantity',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: _quantity < book.stock
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                Text(
                  'EGP ${(book.price * _quantity).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                final added =
                    context.read<CartService>().addItem(book, _quantity);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added
                          ? 'Added ${book.title} to your cart.'
                          : 'Not enough stock available.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Add to Cart'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ] else
            const FilledButton(
              onPressed: null,
              child: Text('Out of Stock'),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(Book book) {
    return Padding(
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
    );
  }
}
