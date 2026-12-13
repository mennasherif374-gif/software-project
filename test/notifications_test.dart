import 'package:daleel/core/services/local_store.dart';
import 'package:daleel/features/notifications/data/notifications_store.dart';
import 'package:daleel/features/notifications/models/app_notification.dart';
import 'package:daleel/features/notifications/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

Future<void> pumpNotifications(WidgetTester tester) async {
  // سطح طويل عشان كل الإشعارات تتبني وتتحسب في الاختبار.
  tester.view.physicalSize = const Size(420, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(wrapScreen(const NotificationsScreen()));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    await resetStores();
    await NotificationsStore.instance.resetForTesting();
  });

  testWidgets('الشاشة بتعرض الإشعارات مع عدّاد غير المقروء',
      (WidgetTester tester) async {
    await pumpNotifications(tester);

    final NotificationsStore store = NotificationsStore.instance;

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(store.totalCount, greaterThan(0));
    expect(store.unreadCount, greaterThan(0));
    expect(find.text('تعليم الكل كمقروء'), findsOneWidget);
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('غير مقروء'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('فلتر «غير مقروء» بيخفي الإشعارات المقروءة',
      (WidgetTester tester) async {
    await pumpNotifications(tester);

    final NotificationsStore store = NotificationsStore.instance;
    final AppNotification readOne =
        store.notifications.firstWhere((AppNotification n) => n.isRead);

    expect(store.totalCount, greaterThan(store.unreadCount));
    expect(find.text(readOne.title), findsOneWidget);

    await tester.tap(find.text('غير مقروء'));
    await tester.pumpAndSettle();

    expect(find.text(readOne.title), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('تعليم الكل كمقروء بيصفّر العدّاد', (WidgetTester tester) async {
    await pumpNotifications(tester);

    final NotificationsStore store = NotificationsStore.instance;
    expect(store.unreadCount, greaterThan(0));

    await tester.tap(find.text('تعليم الكل كمقروء'));
    await tester.pumpAndSettle();

    expect(store.unreadCount, 0);
    expect(store.readCount, store.totalCount);

    // الزرار بيتقفل لما مفيش غير مقروء.
    final TextButton button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'تعليم الكل كمقروء'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('الضغط على إشعار بيعلمه مقروء', (WidgetTester tester) async {
    await pumpNotifications(tester);

    final NotificationsStore store = NotificationsStore.instance;
    final AppNotification target =
        store.notifications.firstWhere((AppNotification n) => !n.isRead);
    final int before = store.unreadCount;

    await tester.tap(find.text(target.title).first);
    await tester.pumpAndSettle();

    expect(find.text('حسنًا'), findsOneWidget);
    await tester.tap(find.text('حسنًا'));
    await tester.pumpAndSettle();

    expect(store.unreadCount, before - 1);
    expect(
      store.notifications.firstWhere((AppNotification n) => n.id == target.id)
          .isRead,
      isTrue,
    );
  });

  testWidgets('حالة القراءة بتتحفظ في التخزين المحلي',
      (WidgetTester tester) async {
    await pumpNotifications(tester);

    await NotificationsStore.instance.markAllAsRead();
    await tester.pumpAndSettle();

    final List<dynamic>? saved =
        LocalStore.instance.getJsonList('daleel.notifications');

    expect(saved, isNotNull);
    expect(saved, isNotEmpty);
    expect(
      saved!.every(
        (dynamic item) => (item as Map<String, dynamic>)['isRead'] == true,
      ),
      isTrue,
    );
  });
}
