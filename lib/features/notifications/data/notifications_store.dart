import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// نوع الإشعار، وبيحدد الأيقونة واللون والاسم اللي بيظهروا في الصفحة.
enum AdminNotificationType {
  reservation('حجز', Icons.bookmark_added_rounded, AppColors.success),
  bookReturn('إرجاع', Icons.assignment_turned_in_rounded, AppColors.gold),
  overdue('تأخير', Icons.warning_amber_rounded, AppColors.error),
  book('كتب', Icons.menu_book_rounded, Color(0xFF1565C0)),
  publisher('ناشرون', Icons.business_rounded, Color(0xFF6A1B9A)),
  user('مستخدمون', Icons.people_alt_rounded, Color(0xFF00695C)),
  system('النظام', Icons.info_outline_rounded, AppColors.grey);

  const AdminNotificationType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class AdminNotification {
  AdminNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });

  final String id;
  final AdminNotificationType type;
  final String title;
  final String message;
  final String time;
  bool isRead;
}

/// مخزن تجريبي للإشعارات في الذاكرة، لحد ما يتوصل ببيانات الـ API.
/// الصفحة والـ top bar بيقرأوا من نفس المكان، فالعداد بيتحدّث في الاتنين مع بعض.
class NotificationsStore extends ChangeNotifier {
  NotificationsStore._();

  static final NotificationsStore instance = NotificationsStore._();

  final List<AdminNotification> _notifications = buildDemoNotifications();

  List<AdminNotification> get notifications =>
      List<AdminNotification>.unmodifiable(_notifications);

  List<AdminNotification> get unreadNotifications => _notifications
      .where((notification) => !notification.isRead)
      .toList(growable: false);

  int get totalCount => _notifications.length;

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  int get readCount => totalCount - unreadCount;

  void markAsRead(String id) {
    final index =
        _notifications.indexWhere((notification) => notification.id == id);

    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index].isRead = true;
    notifyListeners();
  }

  void markAllAsRead() {
    if (unreadCount == 0) return;

    for (final notification in _notifications) {
      notification.isRead = true;
    }

    notifyListeners();
  }

  /// بيرجّع البيانات التجريبية لحالتها الأصلية (بيستخدم في الاختبارات).
  void reset() {
    _notifications
      ..clear()
      ..addAll(buildDemoNotifications());

    notifyListeners();
  }

  static List<AdminNotification> buildDemoNotifications() {
    return <AdminNotification>[
      AdminNotification(
        id: 'NOT-001',
        type: AdminNotificationType.reservation,
        title: 'حجز جديد لكتاب أرض زيكولا',
        message:
            'أحمد محمد حجز نسخة من كتاب أرض زيكولا، ومحتاج تأكيد الاستلام خلال 24 ساعة.',
        time: 'منذ 5 دقائق',
      ),
      AdminNotification(
        id: 'NOT-002',
        type: AdminNotificationType.reservation,
        title: 'حجز جديد لكتاب في قلبي أنثى عبرية',
        message: 'سارة علي حجزت نسخة من كتاب في قلبي أنثى عبرية من فرع المعرض.',
        time: 'منذ 25 دقيقة',
      ),
      AdminNotification(
        id: 'NOT-003',
        type: AdminNotificationType.overdue,
        title: 'تأخير في إرجاع كتاب',
        message: 'محمود حسن متأخر 3 أيام في إرجاع كتاب 1984.',
        time: 'منذ ساعتين',
      ),
      AdminNotification(
        id: 'NOT-004',
        type: AdminNotificationType.bookReturn,
        title: 'تم إرجاع كتاب بنجاح',
        message: 'نور أحمد رجّعت نسخة من كتاب قواعد العشق الأربعون.',
        time: 'منذ 4 ساعات',
        isRead: true,
      ),
      AdminNotification(
        id: 'NOT-005',
        type: AdminNotificationType.book,
        title: 'كتب جديدة أضيفت للمعرض',
        message: 'تمت إضافة 3 كتب جديدة لقائمة الكتب المتاحة على المنصة.',
        time: 'أمس',
      ),
      AdminNotification(
        id: 'NOT-006',
        type: AdminNotificationType.publisher,
        title: 'ناشر جديد انضم للمنصة',
        message: 'تمت إضافة دار نشر جديدة بعد مراجعة بياناتها واعتمادها.',
        time: 'أمس',
        isRead: true,
      ),
      AdminNotification(
        id: 'NOT-007',
        type: AdminNotificationType.user,
        title: 'مستخدمون جدد سجّلوا في المنصة',
        message: 'تم تسجيل 5 مستخدمين جدد اليوم من خلال صفحة التسجيل.',
        time: '10/12/2026',
        isRead: true,
      ),
      AdminNotification(
        id: 'NOT-008',
        type: AdminNotificationType.system,
        title: 'التقرير الأسبوعي جاهز',
        message: 'تقرير الحجوزات الأسبوعي جاهز للمراجعة من صفحة التقارير.',
        time: '09/12/2026',
        isRead: true,
      ),
    ];
  }
}
