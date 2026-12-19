import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../services/cart_service.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import 'auth/profile_screen.dart';
import 'book_details_screen.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'order_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BookService _bookService = BookService();

  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Categories are derived from the Firestore catalogue (see the chips
  // inside the StreamBuilder), so a new category added in Firestore
  // appears here without an app update.

  List<Book> _filterBooks(List<Book> books,
      {required String selectedCategory}) {
    final query = _searchQuery.trim().toLowerCase();

    return books.where((book) {
      final matchesCategory =
          selectedCategory == 'All' || book.category == selectedCategory;

      final matchesQuery = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesService>();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.local_library_rounded, color: AppTheme.teal),
            SizedBox(width: 9),
            Text(
              'BookNest',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'My Favorites',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
            icon: Icon(
              favorites.count > 0 ? Icons.favorite : Icons.favorite_border,
              color: favorites.count > 0 ? Colors.redAccent : null,
            ),
          ),
          Consumer<CartService>(
            builder: (context, cart, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    tooltip: 'Shopping cart',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CartScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart_outlined),
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            tooltip: 'My orders',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long_rounded),
          ),
          IconButton(
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
            icon: const Icon(Icons.person_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Find your next\nfavourite read.',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Discover books worth adding to your shelf.',
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Search by title, author or category',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            StreamBuilder<List<Book>>(
              stream: _bookService.getBooks(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'Could not load books. Please try again.',
                        style: TextStyle(color: AppTheme.muted),
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final allBooks = snapshot.data ?? [];

                // Categories come from the catalogue itself: 'All' plus
                // every distinct category present in Firestore.
                final categorySet = <String>{};
                for (final book in allBooks) {
                  categorySet.add(book.category);
                }
                final sortedCategories = categorySet.toList()..sort();
                final categories = ['All', ...sortedCategories];
                final effectiveCategory = categories.contains(_selectedCategory)
                    ? _selectedCategory
                    : 'All';

                final books = _filterBooks(
                  allBooks,
                  selectedCategory: effectiveCategory,
                );

                return SliverMainAxisGroup(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              final selected = category == effectiveCategory;

                              return ChoiceChip(
                                label: Text(category),
                                selected: selected,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                },
                                showCheckmark: false,
                                selectedColor: AppTheme.navy,
                                labelStyle: TextStyle(
                                  color: selected ? Colors.white : AppTheme.ink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                backgroundColor: Colors.white,
                                side: BorderSide.none,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            const Text(
                              'Browse books',
                              style: TextStyle(
                                color: AppTheme.ink,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${books.length} titles',
                              style: const TextStyle(
                                color: AppTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (books.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No books match your search.',
                            style: TextStyle(
                              color: AppTheme.muted,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.66,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final book = books[index];

                              return BookCard(
                                book: book,
                                onTap: () => _openBook(book),
                                isFavorite: favorites.isFavorite(book.id),
                                onFavorite: () {
                                  final isNowFavorite = context
                                      .read<FavoritesService>()
                                      .toggle(book);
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
                              );
                            },
                            childCount: books.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
