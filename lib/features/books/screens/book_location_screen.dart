import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/books_repository.dart';
import '../models/book.dart';
import '../widgets/book_cover.dart';

/// مكان الكتاب داخل المعرض.
///
/// الخريطة التفصيلية (بالمسارات والمداخل) محتاجة بيانات من API المعرض،
/// فاللي موجود هنا رسم تخطيطي للقاعات والأجنحة بيوضّح القاعة والجناح
/// بتاع الكتاب فعليًا من البيانات الحالية.
class BookLocationScreen extends StatelessWidget {
  const BookLocationScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('موقع الكتاب')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  BookCover(book: book, width: 70, height: 96),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.publisher,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'مكان الكتاب داخل المعرض',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: <Widget>[
                  _locationItem(
                    icon: Icons.location_city_rounded,
                    title: 'القاعة',
                    value: book.hall,
                  ),
                  const Divider(height: 24),
                  _locationItem(
                    icon: Icons.storefront_rounded,
                    title: 'رقم الجناح',
                    value: book.booth,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'خريطة مبسّطة للمعرض',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'القاعة التي يوجد بها الكتاب ملوّنة، وباقي القاعات رمادية.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
            const SizedBox(height: 12),
            _HallMap(hall: book.hall),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('العودة لتفاصيل الكتاب'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// رسم تخطيطي للقاعات على شكل شبكة، مع تمييز القاعة المطلوبة.
class _HallMap extends StatelessWidget {
  const _HallMap({required this.hall});

  final String hall;

  @override
  Widget build(BuildContext context) {
    final List<String> halls = BooksRepository.halls;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.lightGold,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'المدخل الرئيسي',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: halls.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.9,
            ),
            itemBuilder: (BuildContext context, int index) {
              final String item = halls[index];
              final bool isTarget = item == hall;

              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isTarget ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isTarget ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      isTarget
                          ? Icons.location_on_rounded
                          : Icons.location_city_rounded,
                      size: 18,
                      color: isTarget ? AppColors.white : AppColors.grey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color:
                            isTarget ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
