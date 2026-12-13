import 'package:flutter/foundation.dart';

import '../../../core/services/local_store.dart';
import '../models/app_notification.dart';

/// مخزن الإشعارات: حالة مقروء/غير مقروء بتتحفظ على الجهاز،
/// والحجوزات الجديدة بتضيف إشعار هنا.
class NotificationsStore extends ChangeNotifier {
  NotificationsStore._();

  static final NotificationsStore instance = NotificationsStore._();

  static const String _storageKey = 'daleel.notifications';

  final List<AppNotification> _notifications = <AppNotification>[];
  bool _loaded = false;

  bool get isLoaded => _loaded;

  List<AppNotification> get notifications {
    final List<AppNotification> sorted =
        List<AppNotification>.of(_notifications)
          ..sort((AppNotification a, AppNotification b) =>
              b.time.compareTo(a.time));
    return List<AppNotification>.unmodifiable(sorted);
  }

  List<AppNotification> get unreadNotifications => notifications
      .where((AppNotification n) => !n.isRead)
      .toList(growable: false);

  int get totalCount => _notifications.length;

  int get unreadCount =>
      _notifications.where((AppNotification n) => !n.isRead).length;

  int get readCount => totalCount - unreadCount;

  Future<void> load() async {
    if (_loaded) return;

    final List<dynamic>? raw = LocalStore.instance.getJsonList(_storageKey);
    _notifications.clear();

    if (raw == null) {
      _notifications.addAll(buildDemoNotifications());
      await _persist();
    } else {
      for (final dynamic item in raw) {
        if (item is Map<String, dynamic>) {
          _notifications.add(AppNotification.fromJson(item));
        }
      }
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await LocalStore.instance.setJson(
      _storageKey,
      _notifications.map((AppNotification n) => n.toJson()).toList(),
    );
  }

  Future<void> add(AppNotification notification) async {
    _notifications.removeWhere((AppNotification n) => n.id == notification.id);
    _notifications.add(notification);
    await _persist();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final int index =
        _notifications.indexWhere((AppNotification n) => n.id == id);

    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index].isRead = true;
    await _persist();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    for (final AppNotification notification in _notifications) {
      notification.isRead = true;
    }

    await _persist();
    notifyListeners();
  }

  /// للاختبارات: رجوع للبيانات التجريبية.
  Future<void> resetForTesting() async {
    _notifications
      ..clear()
      ..addAll(buildDemoNotifications());
    _loaded = true;
    notifyListeners();
  }

  static List<AppNotification> buildDemoNotifications({DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();

    return <AppNotification>[
      AppNotification(
        id: 'NTF-001',
        type: NotificationType.reservation,
        title: 'حجزك في انتظار الاستلام',
        message:
            'حجز كتاب «أرض زيكولا» ما زال نشطًا. اعرض رمز الحجز من «حجوزاتي» '
            'عند وصولك إلى الجناح.',
        time: reference.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: 'NTF-002',
        type: NotificationType.reminder,
        title: 'ساعة واحدة تفصلك عن انتهاء الحجز',
        message: 'مدة الاحتفاظ بالكتاب 3 ساعات فقط، فاحرص على استلامه قبل انتهاء الوقت.',
        time: reference.subtract(const Duration(minutes: 25)),
      ),
      AppNotification(
        id: 'NTF-003',
        type: NotificationType.book,
        title: 'كتب جديدة في القاعة D',
        message: 'أُضيفت كتب جديدة في قسمي العلوم والتاريخ. تعرّف عليها من الصفحة الرئيسية.',
        time: reference.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'NTF-004',
        type: NotificationType.publisher,
        title: 'خصم من دار الشروق',
        message: 'تقدّم دار الشروق خصمًا بنسبة 15% على إصداراتها في جناح 12، قاعة A.',
        time: reference.subtract(const Duration(hours: 4)),
        isRead: true,
      ),
      AppNotification(
        id: 'NTF-005',
        type: NotificationType.book,
        title: 'الكون الأنيق متاح مجددًا',
        message: 'وصلت نسخ جديدة من كتاب «الكون الأنيق» إلى جناح 9 في القاعة D.',
        time: reference.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'NTF-006',
        type: NotificationType.system,
        title: 'أهلًا بك في دليل',
        message:
            'ابحث عن أي كتاب، واعرف قاعته وجناحه، واحجزه لمدة 3 ساعات دون '
            'أن تطوف المعرض كله.',
        time: reference.subtract(const Duration(days: 1, hours: 6)),
        isRead: true,
      ),
      AppNotification(
        id: 'NTF-007',
        type: NotificationType.reminder,
        title: 'معرض الكتاب يعمل حتى 9 مساءً',
        message: 'يفتح المعرض من 10 صباحًا حتى 9 مساءً، فخطّط زيارتك على هذا الأساس.',
        time: reference.subtract(const Duration(days: 3)),
        isRead: true,
      ),
      AppNotification(
        id: 'NTF-008',
        type: NotificationType.system,
        title: 'تحديث التطبيق',
        message:
            'تضيف النسخة الجديدة خريطة مبسّطة للأجنحة ورمز QR لكل حجز.',
        time: reference.subtract(const Duration(days: 5)),
        isRead: true,
      ),
    ];
  }
}
