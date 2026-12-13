/// كتاب في كتالوج المعرض.
///
/// [image] مسار صورة الغلاف داخل assets، ولو الكتاب مالوش غلاف متاح
/// بيبقى null والتطبيق بيرسم غلاف بديل.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.category,
    required this.publisher,
    required this.hall,
    required this.booth,
    required this.description,
    this.image,
    this.isAvailable = true,
  });

  final String id;
  final String title;
  final String author;
  final int price;
  final String category;
  final String publisher;
  final String hall;
  final String booth;
  final String description;
  final String? image;
  final bool isAvailable;

  Book copyWith({bool? isAvailable}) {
    return Book(
      id: id,
      title: title,
      author: author,
      price: price,
      category: category,
      publisher: publisher,
      hall: hall,
      booth: booth,
      description: description,
      image: image,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'author': author,
      'price': price,
      'category': category,
      'publisher': publisher,
      'hall': hall,
      'booth': booth,
      'description': description,
      'image': image,
      'isAvailable': isAvailable,
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      price: json['price'] as int,
      category: json['category'] as String,
      publisher: json['publisher'] as String,
      hall: json['hall'] as String,
      booth: json['booth'] as String,
      description: (json['description'] as String?) ?? '',
      image: json['image'] as String?,
      isAvailable: (json['isAvailable'] as bool?) ?? true,
    );
  }
}
