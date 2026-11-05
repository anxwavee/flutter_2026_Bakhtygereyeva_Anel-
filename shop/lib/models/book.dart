class Book {
  const Book({required this.title, required this.author, required this.price});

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
