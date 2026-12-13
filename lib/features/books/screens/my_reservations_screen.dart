import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_time.dart';
import '../data/books_repository.dart';
import '../data/reservation_store.dart';
import '../models/book.dart';
import '../models/reservation.dart';
import '../widgets/book_cover.dart';
import 'book_details_screen.dart';
import 'reservation_qr_screen.dart';

/// حجوزات المستخدم: النشطة والمنتهية.
///
/// الشاشة بتقرأ حالة الحجز من الوقت الحالي في كل بناء، وفي مؤقّت بيحدّثها
/// كل ثانية، فالحجز بيتحوّل لـ "منتهي" لوحده من غير ما تخرج وتدخل تاني.
class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  @override
  void initState() {
    super.initState();
    ReservationStore.instance.startTicker();
  }

  @override
  void dispose() {
    ReservationStore.instance.stopTicker();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('حجوزاتي')),
      body: AnimatedBuilder(
        animation: ReservationStore.instance,
        builder: (BuildContext context, Widget? child) {
          final DateTime now = DateTime.now();
          final List<Reservation> active =
              ReservationStore.instance.activeReservations;
          final List<Reservation> expired =
              ReservationStore.instance.expiredReservations;

          if (active.isEmpty && expired.isEmpty) {
            return _buildEmptyState();
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (active.isNotEmpty) ...<Widget>[
                _sectionTitle('حجوزات نشطة', active.length),
                const SizedBox(height: 10),
                for (final Reservation reservation in active)
                  _ReservationCard(
                    reservation: reservation,
                    book: BooksRepository.byId(reservation.bookId),
                    now: now,
                  ),
              ],
              if (expired.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                _sectionTitle('حجوزات منتهية', expired.length),
                const SizedBox(height: 10),
                for (final Reservation reservation in expired)
                  _ReservationCard(
                    reservation: reservation,
                    book: BooksRepository.byId(reservation.bookId),
                    now: now,
                  ),
              ],
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title, int count) {
    return Row(
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 58,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'لم تقم بحجز أي كتب حتى الآن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'استكشف الكتب المتاحة واحجز اللي يعجبك لمدة 3 ساعات',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.grey,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    required this.book,
    required this.now,
  });

  final Reservation reservation;
  final Book? book;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final Book? item = book;
    final bool expired = reservation.isExpired(now);
    final Duration remaining = reservation.remaining(now);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (item != null)
                BookCover(book: item, width: 72, height: 98)
              else
                Container(
                  width: 72,
                  height: 98,
                  color: AppColors.background,
                  child: const Icon(Icons.menu_book, color: AppColors.grey),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item?.title ?? 'كتاب محجوز',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item?.author ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${item?.hall ?? ''} - ${item?.booth ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: expired
                            ? AppColors.softRed
                            : AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        expired ? 'انتهت مدة الحجز' : 'حجز نشط',
                        style: TextStyle(
                          color: expired
                              ? AppColors.error
                              : AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.qr_code_2_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        reservation.code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  expired
                      ? 'انتهت ${AppTime.clock(reservation.expiresAt)}'
                      : 'فاضل ${AppTime.durationLabel(remaining)} '
                          '• ينتهي ${AppTime.clock(reservation.expiresAt)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              if (!expired)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: item == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    ReservationQrScreen(
                                  reservation: reservation,
                                  book: item,
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: const Text('عرض الرمز'),
                  ),
                ),
              if (!expired) const SizedBox(width: 8),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _confirmCancel(context),
                  icon: Icon(
                    expired ? Icons.delete_sweep_outlined : Icons.delete_outline,
                    color: AppColors.error,
                    size: 18,
                  ),
                  label: Text(
                    expired ? 'إزالة من السجل' : 'إلغاء الحجز',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ),
          if (item != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          BookDetailsScreen(book: item),
                    ),
                  );
                },
                child: const Text('تفاصيل الكتاب'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(
          book != null && reservation.isExpired(now)
              ? 'إزالة من السجل'
              : 'إلغاء الحجز',
        ),
        content: Text(
          book != null && reservation.isExpired(now)
              ? 'هيتم حذف الحجز المنتهي من قائمة حجوزاتك.'
              : 'هل أنت متأكد من إلغاء حجز «${book?.title ?? 'الكتاب'}»؟',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('تراجع'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              reservation.isExpired(now) ? 'إزالة' : 'إلغاء الحجز',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ReservationStore.instance.cancel(reservation.code);
  }
}
