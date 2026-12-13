import 'dart:math';

/// حجز كتاب لمدة محددة.
///
/// الحجز مربوط بالمستخدم المحلي (الإيميل)، وبيتحفظ على الجهاز عشان يفضل
/// موجود بعد ما التطبيق يتقفل ويتفتح تاني.
class Reservation {
  const Reservation({
    required this.code,
    required this.bookId,
    required this.createdAt,
    required this.expiresAt,
  });

  /// رمز الحجز اللي بيتحوّل لـ QR، وبيتقال للبائع عند الاستلام.
  final String code;
  final String bookId;
  final DateTime createdAt;
  final DateTime expiresAt;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  bool isActive(DateTime now) => now.isBefore(expiresAt);

  Duration remaining(DateTime now) {
    final Duration left = expiresAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'code': code,
      'bookId': bookId,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      code: json['code'] as String,
      bookId: json['bookId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  /// رمز حجز بشكل DALEEL-4F7A.
  static String generateCode([Random? random]) {
    const String alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final Random rng = random ?? Random();
    final StringBuffer buffer = StringBuffer('DALEEL-');
    for (int i = 0; i < 4; i++) {
      buffer.write(alphabet[rng.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }
}
