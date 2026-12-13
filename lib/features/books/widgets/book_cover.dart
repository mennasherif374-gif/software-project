import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/book.dart';

/// غلاف الكتاب مع بديل مرسوم لو مفيش صورة متاحة.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  final Book book;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final String? image = book.image;

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: image == null
            ? _placeholder()
            : Image.asset(
                image,
                fit: fit,
                errorBuilder: (BuildContext context, Object error,
                        StackTrace? stackTrace) =>
                    _placeholder(),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[AppColors.lightGreen, AppColors.lightGold],
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.menu_book_rounded,
            color: AppColors.primary,
            size: 30,
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              book.title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
