/// تنسيق التواريخ والأوقات بالعربي من غير ما نعتمد على بيانات intl،
/// عشان يشتغل بنفس الشكل على كل منصة وأوفلاين.
class AppTime {
  const AppTime._();

  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// "منذ 5 دقائق" / "أمس" / "10 ديسمبر 2026".
  static String relative(DateTime time, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final Duration diff = reference.difference(time);

    if (diff.inSeconds < 60) {
      return 'منذ لحظات';
    }

    if (diff.inMinutes < 60) {
      return 'منذ ${_plural(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
    }

    if (diff.inHours < 24) {
      return 'منذ ${_plural(diff.inHours, 'ساعة', 'ساعتين', 'ساعات')}';
    }

    if (diff.inDays == 1) {
      return 'أمس';
    }

    if (diff.inDays < 7) {
      return 'منذ ${_plural(diff.inDays, 'يوم', 'يومين', 'أيام')}';
    }

    return date(time);
  }

  /// 10 ديسمبر 2026
  static String date(DateTime time) {
    return '${time.day} ${_months[time.month - 1]} ${time.year}';
  }

  /// 07:30 م
  static String clock(DateTime time) {
    final int hour24 = time.hour;
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String period = hour24 < 12 ? 'ص' : 'م';

    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  /// 02:14:30 - عدّاد تنازلي.
  static String countdown(Duration remaining) {
    if (remaining.isNegative) return '00:00:00';

    final String hours = remaining.inHours.toString().padLeft(2, '0');
    final String minutes =
        (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final String seconds =
        (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  /// "ساعتان و15 دقيقة" - وصف مقروء للمدة المتبقية.
  static String durationLabel(Duration remaining) {
    if (remaining.isNegative || remaining == Duration.zero) {
      return 'انتهت المدة';
    }

    final int hours = remaining.inHours;
    final int minutes = remaining.inMinutes % 60;

    if (hours == 0) {
      return _plural(minutes, 'دقيقة', 'دقيقتين', 'دقائق');
    }

    if (minutes == 0) {
      return _plural(hours, 'ساعة', 'ساعتين', 'ساعات');
    }

    return '${_plural(hours, 'ساعة', 'ساعتين', 'ساعات')} '
        'و${_plural(minutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  }

  static String _plural(
    int count,
    String singular,
    String dual,
    String plural,
  ) {
    if (count == 1) return singular;
    if (count == 2) return dual;
    if (count >= 3 && count <= 10) return '$count $plural';
    return '$count $singular';
  }
}
