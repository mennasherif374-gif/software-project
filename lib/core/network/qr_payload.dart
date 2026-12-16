// ============================================================
//  qr_payload.dart
//  قراءة محتوى الـ QR اللي السيرفر بيولّده.
//  مكان الملف: lib/core/network/qr_payload.dart
// ============================================================

import 'dart:convert';

/// محتوى الـ QR بعد فك التشفير.
///
/// شكل المحتوى اللي جاي من السيرفر:
///   base64url(JSON) + "." + base64url(HMAC-SHA256)
///
/// مثال JSON:
///   {"rid":"RES-0007","bid":"BK-01","exp":1765800000,"n":"a1b2c3"}
///
/// مهم جدًا: التطبيق **مش** بيقدر يتأكد من التوقيع،
/// لأن المفتاح السري (QR_SECRET) موجود على السيرفر بس.
/// اللي بيحصل هنا: قراءة سريعة + التأكد إن الكود مش منتهي،
/// عشان نعرض رسالة فورية للمستخدم. أما التأكد الحقيقي
/// فبيحصل على السيرفر في POST /api/reservations/verify.
class QrPayload {
  const QrPayload({
    required this.reservationId,
    required this.bookId,
    required this.expiresAt,
    required this.nonce,
    required this.raw,
  });

  final String reservationId;
  final String bookId;
  final DateTime expiresAt;
  final String nonce;

  /// النص الأصلي اللي متخزن في صورة الـ QR.
  final String raw;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// فحص محلي: الشكل سليم والكود لسه في وقته.
  /// (التوقيع نفسه بيتفحص على السيرفر).
  bool get looksUsable => !isExpired;

  /// بيرجّع null لو النص مش من عندنا أصلاً.
  static QrPayload? tryParse(String raw) {
    final text = raw.trim();
    final parts = text.split('.');
    if (parts.length != 2) return null;

    try {
      final jsonBytes = base64Url.decode(base64Url.normalize(parts[0]));
      final decoded = jsonDecode(utf8.decode(jsonBytes));
      if (decoded is! Map) return null;

      final rid = decoded['rid']?.toString();
      final bid = decoded['bid']?.toString();
      final exp = decoded['exp'];
      if (rid == null || bid == null || exp is! num) return null;

      return QrPayload(
        reservationId: rid,
        bookId: bid,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000),
        nonce: (decoded['n'] ?? '').toString(),
        raw: text,
      );
    } catch (_) {
      return null;
    }
  }
}
