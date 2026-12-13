import 'dart:io';

import 'package:daleel/features/books/data/books_repository.dart';
import 'package:daleel/features/books/data/reservation_store.dart';
import 'package:daleel/features/books/models/book.dart';
import 'package:daleel/features/books/models/reservation.dart';
import 'package:daleel/features/notifications/data/notifications_store.dart';
import 'package:daleel/features/notifications/models/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUp(() async {
    await resetStores();
  });

  test('حجز كتاب بيبقى نشط ومربوط برمز', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;

    final Reservation? reservation = await store.reserve(firstBook);

    expect(reservation, isNotNull);
    expect(reservation!.code, startsWith('DALEEL-'));
    expect(store.isReserved(firstBook.id), isTrue);
    expect(store.activeCount, 1);
    expect(
      reservation.expiresAt.difference(reservation.createdAt),
      ReservationStore.reservationDuration,
    );
  });

  test('مش ممكن نحجز نفس الكتاب مرتين', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;

    await store.reserve(firstBook);
    final Reservation? second = await store.reserve(firstBook);

    expect(second, isNull);
    expect(store.activeCount, 1);
  });

  test('الحجز المنتهي بيتحسب منتهي من غير ما نخرج ونرجع', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;

    final List<Reservation> sample = sampleReservations();
    store.resetForTesting(initial: sample);

    expect(store.activeReservations.length, 1);
    expect(store.expiredReservations.length, 1);
    expect(store.isReserved(sample[0].bookId), isTrue);
    expect(store.isReserved(sample[1].bookId), isFalse);
    expect(sample[1].remaining(DateTime.now()), Duration.zero);
  });

  test('إلغاء الحجز بيرجّع الكتاب متاح', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;

    final Reservation? reservation = await store.reserve(firstBook);
    await store.cancel(reservation!.code);

    expect(store.activeCount, 0);
    expect(store.isReserved(firstBook.id), isFalse);
    expect(store.reservations, isEmpty);
  });

  test('الحجوزات بتتحفظ وبتتحمّل تاني لنفس المستخدم', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;
    await store.reserve(firstBook);

    final String code = store.reservations.first.code;

    // نحاكي إعادة تشغيل التطبيق: نفس التخزين، مخزن جديد في الذاكرة.
    store.resetForTesting();
    expect(store.reservations, isEmpty);

    await store.loadFor('menna@example.com');
    expect(store.reservations.length, 1);
    expect(store.reservations.first.code, code);
  });

  test('حجوزات مستخدم تاني مش بتظهر', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;
    await store.reserve(firstBook);

    await store.loadFor('someone-else@example.com');
    expect(store.reservations, isEmpty);
  });

  test('الحجز والإلغاء بيضيفوا إشعارات', () async {
    await signInTestUser();
    final ReservationStore store = ReservationStore.instance;

    final Reservation? reservation = await store.reserve(firstBook);
    expect(
      NotificationsStore.instance.notifications.any(
        (AppNotification n) =>
            n.title.contains('تم تأكيد حجز') &&
            n.message.contains(reservation!.code),
      ),
      isTrue,
    );

    await store.cancel(reservation!.code);
    expect(
      NotificationsStore.instance.notifications.any(
        (AppNotification n) => n.title.contains('تم إلغاء حجز'),
      ),
      isTrue,
    );
  });

  test('الكتالوج فيه كتب في كل تصنيف معروض', () {
    expect(BooksRepository.categories, isNotEmpty);

    for (final String category in BooksRepository.categories) {
      expect(
        BooksRepository.byCategory(category),
        isNotEmpty,
        reason: 'التصنيف $category فاضي',
      );
    }
  });

  test('كل كتاب ليه دار نشر وقاعة وجناح', () {
    for (final Book book in BooksRepository.books) {
      expect(book.publisher, isNotEmpty);
      expect(book.hall, isNotEmpty);
      expect(book.booth, isNotEmpty);
      expect(book.publisher, isNot('غير محدد'));
      expect(book.hall, isNot('غير محدد'));
      expect(book.booth, isNot('غير محدد'));
    }
  });

  test('كل صورة غلاف مذكورة في الكتالوج موجودة فعلاً', () {
    for (final Book book in BooksRepository.books) {
      final String? image = book.image;
      if (image == null) continue;

      expect(image, startsWith('assets/images/books/'));
      expect(
        File(image).existsSync(),
        isTrue,
        reason: 'ملف الغلاف مش موجود: $image',
      );
    }
  });
}
