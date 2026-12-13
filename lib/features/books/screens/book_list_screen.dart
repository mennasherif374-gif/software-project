import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';

/// شاشة شبكة كتب، بتتستخدم لكل الكتب وكمان نتائج البحث بالتصنيف أو
/// دار النشر أو القاعة.
class BookListScreen extends StatelessWidget {
  const BookListScreen({
    super.key,
    required this.title,
    required this.books,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: books.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد كتب متاحة حاليًا',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.grey),
                ),
              ),
            )
          : CustomScrollView(
              slivers: <Widget>[
                if (subtitle != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.62,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) =>
                          BookGridCard(book: books[index]),
                      childCount: books.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
