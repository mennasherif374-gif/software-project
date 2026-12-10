
import '../models/book.dart';

class ReservationStore {
  static final List<Book> _reservations = [];

  // وقت انتهاء كل حجز
  static final Map<String, DateTime> _expiryTimes = {};

  // مدة الحجز ثلاث ساعات
  static const Duration reservationDuration = Duration(hours: 3);

  // عرض جميع الحجوزات بما فيها المنتهية
  static List<Book> get reservations {
    return List.unmodifiable(_reservations);
  }

  // إضافة حجز جديد
  static void addReservation(Book book) {
    // حذف الحجز القديم لو انتهت مدته
    _removeExpiredReservation(book.id);

    final alreadyReserved = _reservations.any(
          (reservation) => reservation.id == book.id,
    );

    if (!alreadyReserved) {
      _reservations.add(book);

      _expiryTimes[book.id] =
          DateTime.now().add(reservationDuration);
    }
  }

  // حذف حجز معين
  static void removeReservation(String bookId) {
    _reservations.removeWhere(
          (reservation) => reservation.id == bookId,
    );

    _expiryTimes.remove(bookId);
  }

  // التحقق من وجود حجز نشط
  static bool isReserved(String bookId) {
    return _reservations.any(
          (reservation) =>
      reservation.id == bookId && !isExpired(bookId),
    );
  }

  // الحصول على وقت انتهاء الحجز
  static DateTime? getExpiryTime(String bookId) {
    return _expiryTimes[bookId];
  }

  // التحقق من انتهاء مدة الحجز
  static bool isExpired(String bookId) {
    final expiryTime = _expiryTimes[bookId];

    if (expiryTime == null) return false;

    return DateTime.now().isAfter(expiryTime);
  }

  // حذف الحجز المنتهي عند الحاجة لإعادة الحجز
  static void _removeExpiredReservation(String bookId) {
    if (isExpired(bookId)) {
      _reservations.removeWhere(
            (reservation) => reservation.id == bookId,
      );

      _expiryTimes.remove(bookId);
    }
  }
}
