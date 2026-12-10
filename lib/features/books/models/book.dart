class Book {
  final String id;
  final String title;
  final String author;
  final int price;
  final String image;
  final String category;
  final String publisher;
  final String hall;
  final String booth;
  final bool isAvailable;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.image,
    required this.category,
    required this.publisher,
    required this.hall,
    required this.booth,
    required this.isAvailable,
  });
}