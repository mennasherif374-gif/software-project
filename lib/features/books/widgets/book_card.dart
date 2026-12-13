import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/book.dart';
import '../screens/book_details_screen.dart';
import 'book_cover.dart';

/// كارت الكتاب في القوائم الأفقية.
class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book, this.width = 145});

  final Book book;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openBook(context, book),
      child: Container(
        width: width,
        margin: const EdgeInsets.only(left: 10, bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BookCover(book: book, height: 135, width: double.infinity),
            const SizedBox(height: 8),
            Text(
              book.title,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AppColors.grey),
            ),
            const Spacer(),
            Text(
              '${book.price} ج.م',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// كارت الكتاب في الشبكة (صفحة كل الكتب والنتائج).
class BookGridCard extends StatelessWidget {
  const BookGridCard({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openBook(context, book),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: BookCover(book: book, width: double.infinity),
            ),
            const SizedBox(height: 10),
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              '${book.price} ج.م',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openBook(BuildContext context, Book book) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (BuildContext context) => BookDetailsScreen(book: book),
    ),
  );
}
