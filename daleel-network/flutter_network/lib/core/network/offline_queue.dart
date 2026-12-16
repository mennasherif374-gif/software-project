// ============================================================
//  offline_queue.dart
//  لو النت فصل: الحجز بيتخزن على الجهاز (Hive) وبيتبعت
//  لوحده أول ما النت يرجع (connectivity_plus).
//  مكان الملف: lib/core/network/offline_queue.dart
// ============================================================

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'api_client.dart';

/// حجز مستني يتبعت.
class PendingReservation {
  PendingReservation({
    required this.clientRequestId,
    required this.bookId,
    required this.userName,
    required this.userPhone,
    required this.createdAt,
    this.attempts = 0,
    this.lastError,
  });

  /// مفتاح فريد بيتولّد على الموبايل.
  /// السيرفر بيستخدمه عشان لو الطلب وصل مرتين مايعملش حجزين
  /// (idempotency) - وده اللي بيمنع تكرار الحجز لو الشبكة قطعت
  /// بعد ما السيرفر خلّص الطلب وقبل ما الرد يوصل للموبايل.
  final String clientRequestId;
  final String bookId;
  final String userName;
  final String userPhone;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'clientRequestId': clientRequestId,
    'bookId': bookId,
    'userName': userName,
    'userPhone': userPhone,
    'createdAt': createdAt.toIso8601String(),
    'attempts': attempts,
    'lastError': lastError,
  };

  factory PendingReservation.fromMap(Map<dynamic, dynamic> map) =>
      PendingReservation(
        clientRequestId: map['clientRequestId'].toString(),
        bookId: map['bookId'].toString(),
        userName: (map['userName'] ?? '').toString(),
        userPhone: (map['userPhone'] ?? '').toString(),
        createdAt:
            DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
            DateTime.now(),
        attempts: (map['attempts'] as num?)?.toInt() ?? 0,
        lastError: map['lastError']?.toString(),
      );

  PendingReservation copyWith({int? attempts, String? lastError}) =>
      PendingReservation(
        clientRequestId: clientRequestId,
        bookId: bookId,
        userName: userName,
        userPhone: userPhone,
        createdAt: createdAt,
        attempts: attempts ?? this.attempts,
        lastError: lastError ?? this.lastError,
      );
}

/// نتيجة محاولة الحجز.
enum ReserveOutcome {
  /// اتبعت للسيرفر ونجح.
  sent,

  /// النت كان فاصل فاتخزن ومستني.
  queued,
}

class OfflineQueue {
  OfflineQueue._();

  static final OfflineQueue instance = OfflineQueue._();

  static const String boxName = 'pending_reservations';

  Box<dynamic>? _box;
  ApiClient? _api;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _flushing = false;

  /// عدد الحجوزات المستنية (للـ UI).
  int get pendingCount => _box?.length ?? 0;

  /// بتتنادى مرة واحدة بعد Hive.initFlutter() وقبل runApp.
  Future<void> init(ApiClient api) async {
    if (_box != null) return;
    _api = api;
    _box = await Hive.openBox<dynamic>(boxName);
    startWatchingConnectivity();
    // نحاول نفضّي أي حاجة اتخزنت من مرة فاتت.
    unawaited(flush());
  }

  /// بيراقب النت: أول ما يرجع، بيبعت الطابور.
  void startWatchingConnectivity() {
    _connectivitySub?.cancel();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) unawaited(flush());
    });
  }

  /// الحجز: بيحاول يبعته فورًا، ولو مفيش نت بيحفظه ويرجّع queued.
  Future<ReserveOutcome> reserve({
    required String bookId,
    required String userName,
    required String userPhone,
  }) async {
    final pending = PendingReservation(
      clientRequestId: _newRequestId(),
      bookId: bookId,
      userName: userName,
      userPhone: userPhone,
      createdAt: DateTime.now(),
    );

    try {
      await _send(pending);
      return ReserveOutcome.sent;
    } on ApiException catch (e) {
      if (e.isNetworkError) {
        await _box!.put(pending.clientRequestId, pending.toMap());
        return ReserveOutcome.queued;
      }
      rethrow; // خطأ حقيقي (الكمية خلصت مثلاً) لازم يظهر للمستخدم
    }
  }

  /// بيبعت كل اللي في الطابور بالترتيب.
  Future<int> flush() async {
    if (_flushing || _box == null || _api == null) return 0;
    _flushing = true;
    var sent = 0;

    try {
      final ids = _box!.keys.map((k) => k.toString()).toList();
      for (final id in ids) {
        final raw = _box!.get(id);
        if (raw is! Map) continue;
        var pending = PendingReservation.fromMap(raw);

        try {
          await _send(pending);
          await _box!.delete(id);
          sent++;
        } on ApiException catch (e) {
          if (e.isNetworkError) break; // النت لسه فاصل، نكمل بعدين
          if (e.isOutOfStock || e.isConflict) {
            // مفيش فايدة من إعادة المحاولة، نشيله ونبلّغ.
            await _box!.delete(id);
            continue;
          }
          pending = pending.copyWith(
            attempts: pending.attempts + 1,
            lastError: e.message,
          );
          await _box!.put(id, pending.toMap());
        }
      }
    } finally {
      _flushing = false;
    }
    return sent;
  }

  Future<void> _send(PendingReservation pending) async {
    await _api!.post(
      '/api/reservations',
      body: <String, dynamic>{
        'bookId': pending.bookId,
        'userName': pending.userName,
        'userPhone': pending.userPhone,
        'clientRequestId': pending.clientRequestId,
      },
    );
  }

  String _newRequestId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final rand = DateTime.now().hashCode.abs();
    return 'cr-$now-$rand';
  }

  void dispose() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }
}
