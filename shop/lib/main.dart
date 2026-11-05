import 'package:flutter/material.dart';

import 'books_screen.dart';
import 'cart_screen.dart';

void main() => runApp(const Shell());

class Book {
  const Book({
    required this.title,
    required this.author,
    required this.price,
  });

  final String title;
  final String author;
  final int price;
}

const books = [
  Book(title: 'The Goldfinch', author: 'Donna Tartt', price: 4200),
  Book(title: 'Dune', author: 'Frank Herbert', price: 3100),
  Book(title: 'To Kill a Mockingbird', author: 'Harper Lee', price: 5600),
  Book(title: 'Pride and Prejudice', author: 'Jane Austen', price: 2900),
  Book(title: '1984', author: 'George Orwell', price: 3800),
  Book(title: 'A Little Life', author: 'Hanya Yanagihara', price: 4700),
];

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final List<Book> _cart = [];

  void _add(Book b) => setState(() => _cart.add(b));
  void _remove(Book b) => setState(() => _cart.remove(b));

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
    ),
    routes: {
      '/': (_) => BooksScreen(
        cart: _cart,
        total: _cart.fold(0, (sum, b) => sum + b.price),
        onAdd: _add,
      ),
      '/cart': (_) => CartScreen(items: _cart, onRemove: _remove),
    },
  );
}