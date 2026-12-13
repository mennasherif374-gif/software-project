import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/books_repository.dart';
import '../models/book.dart';
import '../screens/book_list_screen.dart';

/// تصفح الكتب حسب دار النشر.
class PublishersScreen extends StatelessWidget {
  const PublishersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> publishers = BooksRepository.publishers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('دور النشر')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: publishers.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final String publisher = publishers[index];
          final List<Book> books = BooksRepository.byPublisher(publisher);
          final String halls = books
              .map((Book b) => b.hall)
              .toSet()
              .join('، ');

          return _PublisherTile(
            publisher: publisher,
            books: books,
            halls: halls,
          );
        },
      ),
    );
  }
}

class _PublisherTile extends StatelessWidget {
  const _PublisherTile({
    required this.publisher,
    required this.books,
    required this.halls,
  });

  final String publisher;
  final List<Book> books;
  final String halls;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (BuildContext context) => BookListScreen(
                title: publisher,
                subtitle: '${books.length} كتاب في $halls',
                books: books,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.business_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      publisher,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${books.length} كتاب • $halls',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
