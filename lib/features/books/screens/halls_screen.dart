import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/books_repository.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';

/// تصفح الكتب حسب القاعة، وبعدها حسب الجناح.
class HallsScreen extends StatelessWidget {
  const HallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> halls = BooksRepository.halls;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('قاعات المعرض')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: halls.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final String hall = halls[index];
          final List<Book> books = BooksRepository.byHall(hall);
          final List<String> booths = BooksRepository.boothsIn(hall);

          return Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) =>
                        HallBooksScreen(hall: hall),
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
                        color: AppColors.lightGold,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.location_city_rounded,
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
                            hall,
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
                            '${books.length} كتاب • ${booths.length} أجنحة',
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
        },
      ),
    );
  }
}

/// كتب قاعة معيّنة، مقسّمة على الأجنحة.
class HallBooksScreen extends StatelessWidget {
  const HallBooksScreen({super.key, required this.hall});

  final String hall;

  @override
  Widget build(BuildContext context) {
    final List<String> booths = BooksRepository.boothsIn(hall);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(hall)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: <Widget>[
          for (final String booth in booths)
            _BoothSection(
              hall: hall,
              booth: booth,
              books: BooksRepository.byBooth(hall, booth),
            ),
        ],
      ),
    );
  }
}

class _BoothSection extends StatelessWidget {
  const _BoothSection({
    required this.hall,
    required this.booth,
    required this.books,
  });

  final String hall;
  final String booth;
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  booth,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$hall • ${books.length} كتاب',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 258,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            itemBuilder: (BuildContext context, int index) =>
                BookCard(book: books[index]),
          ),
        ),
      ],
    );
  }
}
