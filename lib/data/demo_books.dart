import '../models/book.dart';

const demoBooks = <Book>[
  Book(
    id: 'clean-code',
    title: 'Clean Code',
    author: 'Robert C. Martin',
    category: 'Technology',
    description:
        'A practical guide to writing readable, maintainable software and building better programming habits.',
    priceInPiastres: 2999,
    stock: 6,
  ),
  Book(
    id: 'atomic-habits',
    title: 'Atomic Habits',
    author: 'James Clear',
    category: 'Personal Growth',
    description:
        'A framework for improving a little every day through small, repeatable changes.',
    priceInPiastres: 2499,
    stock: 8,
  ),
  Book(
    id: 'the-alchemist',
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    category: 'Fiction',
    description:
        'A young shepherd travels in search of treasure and discovers the value of following a personal dream.',
    priceInPiastres: 1999,
    stock: 10,
  ),
  Book(
    id: 'sapiens',
    title: 'Sapiens',
    author: 'Yuval Noah Harari',
    category: 'History',
    description:
        'A broad account of humankind, from early ancestors to the systems that shape modern society.',
    priceInPiastres: 3499,
    stock: 4,
  ),
  Book(
    id: 'dune',
    title: 'Dune',
    author: 'Frank Herbert',
    category: 'Science Fiction',
    description:
        'A political and ecological science-fiction epic set on the desert planet Arrakis.',
    priceInPiastres: 2799,
    stock: 7,
  ),
  Book(
    id: 'psychology-money',
    title: 'The Psychology of Money',
    author: 'Morgan Housel',
    category: 'Finance',
    description:
        'Timeless lessons about how people think about wealth, risk, and financial decisions.',
    priceInPiastres: 2299,
    stock: 5,
  ),
];
