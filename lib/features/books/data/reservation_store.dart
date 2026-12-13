import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/local_store.dart';
import '../../../core/utils/app_time.dart';
import '../../notifications/data/notifications_store.dart';
import '../../notifications/models/app_notification.dart';
import '../models/book.dart';
import '../models/reservation.dart';
import 'books_repository.dart';

/// إدارة حجوزات المستخدم.
///
/// - الحجز بيتحفظ على الجهاز ومربوط بإيميل المستخدم.
/// - حالة "منتهي" بتتحسب من الوقت الحالي في كل بناء، وفي مؤقّت بيحدّث
///   الشاشة كل ثانية، فالحجز مش بيفضل مكتوب عليه "نشط" بعد ما مدته تخلص.
class ReservationStore extends ChangeNotifier {
  ReservationStore._();

  static final ReservationStore instance = ReservationStore._();

  /// مدة الاحتفاظ بالحجز.
  static const Duration reservationDuration = Duration(hours: 3);

  final List<Reservation> _reservations = <Reservation>[];
  Timer? _ticker;
  String? _ownerKey;
  bool _loaded = false;

  bool get isLoaded => _loaded;

  List<Reservation> get reservations {
    final List<Reservation> sorted = List<Reservation>.of(_reservations)
      ..sort((Reservation a, Reservation b) => b.createdAt.compareTo(a.createdAt));
    return List<Reservation>.unmodifiable(sorted);
  }

  List<Reservation> get activeReservations {
    final DateTime now = DateTime.now();
    return reservations
        .where((Reservation r) => r.isActive(now))
        .toList(growable: false);
  }

  List<Reservation> get expiredReservations {
    final DateTime now = DateTime.now();
    return reservations
        .where((Reservation r) => r.isExpired(now))
        .toList(growable: false);
  }

  int get activeCount => activeReservations.length;

  Reservation? reservationFor(String bookId) {
    for (final Reservation reservation in _reservations) {
      if (reservation.bookId == bookId) return reservation;
    }
    return null;
  }

  bool isReserved(String bookId) {
    final Reservation? reservation = reservationFor(bookId);
    if (reservation == null) return false;
    return reservation.isActive(DateTime.now());
  }

  String _storageKey(String owner) => 'daleel.reservations.$owner';

  /// تحميل حجوزات مستخدم معيّن (بيتنادى بعد تسجيل الدخول وبعد bootstrap).
  Future<void> loadFor(String? email) async {
    final String owner = (email == null || email.isEmpty) ? 'guest' : email;
    if (_loaded && _ownerKey == owner) return;

    _ownerKey = owner;
    _reservations.clear();

    final List<dynamic>? raw = LocalStore.instance.getJsonList(_storageKey(owner));
    if (raw != null) {
      for (final dynamic item in raw) {
        if (item is Map<String, dynamic>) {
          _reservations.add(Reservation.fromJson(item));
        }
      }
    }

    // الحجوزات المنتهية من أكتر من أسبوع مش محتاجة تفضل محفوظة.
    final DateTime cutoff = DateTime.now().subtract(const Duration(days: 7));
    _reservations.removeWhere((Reservation r) => r.expiresAt.isBefore(cutoff));

    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final String owner = _ownerKey ?? 'guest';
    await LocalStore.instance.setJson(
      _storageKey(owner),
      _reservations.map((Reservation r) => r.toJson()).toList(),
    );
  }

  /// إنشاء حجز جديد. بيرجّع الحجز، أو null لو الكتاب محجوز بالفعل.
  Future<Reservation?> reserve(Book book) async {
    if (isReserved(book.id)) return null;

    final DateTime now = DateTime.now();
    final Reservation reservation = Reservation(
      code: Reservation.generateCode(),
      bookId: book.id,
      createdAt: now,
      expiresAt: now.add(reservationDuration),
    );

    // لو فيه حجز قديم منتهي لنفس الكتاب، بنستبدله.
    _reservations.removeWhere((Reservation r) => r.bookId == book.id);
    _reservations.add(reservation);

    await _persist();
    notifyListeners();

    await NotificationsStore.instance.add(
      AppNotification(
        id: 'NTF-${reservation.code}',
        type: NotificationType.reservation,
        title: 'تم تأكيد حجز «${book.title}»',
        message:
            'رمز الحجز ${reservation.code}. الاحتفاظ بالحجز حتى '
            '${AppTime.clock(reservation.expiresAt)}، اعرض الرمز عند الاستلام.',
        time: now,
      ),
    );

    return reservation;
  }

  Future<void> cancel(String code) async {
    final int index =
        _reservations.indexWhere((Reservation r) => r.code == code);
    if (index == -1) return;

    final Reservation removed = _reservations.removeAt(index);
    await _persist();
    notifyListeners();

    final Book? book = BooksRepository.byId(removed.bookId);
    await NotificationsStore.instance.add(
      AppNotification(
        id: 'NTF-CANCEL-${removed.code}',
        type: NotificationType.system,
        title: 'تم إلغاء حجز «${book?.title ?? 'كتاب'}»',
        message: 'أُلغي الحجز ${removed.code} وأصبح مكان الكتاب متاحًا مرة أخرى.',
        time: DateTime.now(),
      ),
    );
  }

  /// مؤقّت بيحدّث الواجهة كل ثانية عشان العدّاد التنازلي وحالة الحجز
  /// يتغيّروا لوحدهم. بيتشغّل من شاشة الحجوزات وبيتقفل لما تقفل.
  void startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  void stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @visibleForTesting
  void resetForTesting({List<Reservation> initial = const <Reservation>[]}) {
    stopTicker();
    _reservations
      ..clear()
      ..addAll(initial);
    _ownerKey = 'test';
    _loaded = true;
    notifyListeners();
  }
}
