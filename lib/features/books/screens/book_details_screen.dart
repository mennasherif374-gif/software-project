import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_time.dart';
import '../data/reservation_store.dart';
import '../models/book.dart';
import '../models/reservation.dart';
import '../widgets/book_cover.dart';
import 'book_location_screen.dart';
import 'reservation_qr_screen.dart';
import 'reservation_success_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ReservationStore.instance,
      builder: (BuildContext context, Widget? child) {
        final Reservation? reservation =
            ReservationStore.instance.reservationFor(book.id);
        final bool reserved =
            reservation != null && reservation.isActive(DateTime.now());

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('تفاصيل الكتاب')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 170,
                    height: 230,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: BookCover(
                      book: book,
                      width: 170,
                      height: 230,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تأليف: ${book.author}',
                  style: const TextStyle(fontSize: 15, color: AppColors.grey),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Text(
                      '${book.price} جنيه',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: book.isAvailable
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.softRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          book.isAvailable ? 'متاح' : 'غير متاح',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: book.isAvailable
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (book.description.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 22),
                  const Text(
                    'عن الكتاب',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.8,
                      color: AppColors.black,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                const Text(
                  'دار النشر',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoCard(
                  icon: Icons.business_rounded,
                  text: book.publisher,
                ),
                const SizedBox(height: 20),
                const Text(
                  'مكان الكتاب',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoCard(
                  icon: Icons.location_on_outlined,
                  text: book.hall,
                ),
                const SizedBox(height: 8),
                _InfoCard(
                  icon: Icons.storefront_outlined,
                  text: book.booth,
                ),
                const SizedBox(height: 20),
                if (reserved) ...<Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'الكتاب محجوز برمز ${reservation.code}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ينتهي بعد ${AppTime.durationLabel(reservation.remaining(DateTime.now()))}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: book.isAvailable
                        ? () => _reserve(context, reserved)
                        : null,
                    child: Text(
                      reserved
                          ? 'عرض رمز الحجز'
                          : book.isAvailable
                              ? 'احجز الكتاب'
                              : 'الكتاب غير متاح',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              BookLocationScreen(book: book),
                        ),
                      );
                    },
                    child: const Text('عرض الموقع'),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'سيتم الاحتفاظ بالحجز لمدة 3 ساعات',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _reserve(BuildContext context, bool alreadyReserved) async {
    final ReservationStore store = ReservationStore.instance;

    if (alreadyReserved) {
      final Reservation? existing = store.reservationFor(book.id);
      if (existing == null) return;

      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ReservationQrScreen(
            reservation: existing,
            book: book,
          ),
        ),
      );
      return;
    }

    final Reservation? created = await store.reserve(book);
    if (!context.mounted) return;

    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذا الكتاب محجوز بالفعل')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ReservationSuccessScreen(
          reservation: created,
          book: book,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: AppColors.black),
            ),
          ),
        ],
      ),
    );
  }
}
