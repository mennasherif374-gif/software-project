import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_daleel/core/theme/app_theme.dart';
import 'package:admin_daleel/features/auth/screens/auth_session.dart';
import 'package:admin_daleel/features/dashboard/screens/admin_dashboard_screen.dart';
import 'package:admin_daleel/features/notifications/data/notifications_store.dart';
import 'package:admin_daleel/features/notifications/screens/admin_notifications_screen.dart';

Widget buildNotificationsScreen() {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    builder: (context, child) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      );
    },
    home: const Scaffold(
      body: AdminNotificationsScreen(),
    ),
  );
}

void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    NotificationsStore.instance.reset();
  });

  testWidgets('يعرض قائمة الإشعارات على مقاس موبايل 390x844', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(390, 844));

    await tester.pumpWidget(buildNotificationsScreen());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('تعليم الكل كمقروء'), findsOneWidget);
    expect(NotificationsStore.instance.unreadCount, 4);
    expect(NotificationsStore.instance.totalCount, 8);
    expect(find.text('حجز جديد لكتاب أرض زيكولا'), findsOneWidget);
    expect(find.text('التقرير الأسبوعي جاهز'), findsOneWidget);
  });

  testWidgets('لا يوجد overflow على مقاس 320x640', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(320, 640));

    await tester.pumpWidget(buildNotificationsScreen());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الإشعارات'), findsOneWidget);
  });

  testWidgets('فلتر غير مقروء يخفي الإشعارات المقروءة', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(390, 844));

    await tester.pumpWidget(buildNotificationsScreen());
    await tester.pumpAndSettle();

    expect(find.text('تم إرجاع كتاب بنجاح'), findsOneWidget);

    await tester.tap(find.text('غير مقروء'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('تم إرجاع كتاب بنجاح'), findsNothing);
    expect(find.text('حجز جديد لكتاب أرض زيكولا'), findsOneWidget);
    expect(find.text('كتب جديدة أضيفت للمعرض'), findsOneWidget);
  });

  testWidgets('تعليم الكل كمقروء يفضّي فلتر غير مقروء', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(390, 844));

    await tester.pumpWidget(buildNotificationsScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text('تعليم الكل كمقروء'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(NotificationsStore.instance.unreadCount, 0);
    expect(NotificationsStore.instance.readCount, 8);

    await tester.tap(find.text('غير مقروء'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد إشعارات غير مقروءة'), findsOneWidget);
  });

  testWidgets('الضغط على إشعار يعلّمه كمقروء ويفتح تفاصيله', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(390, 844));

    await tester.pumpWidget(buildNotificationsScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text('حجز جديد لكتاب أرض زيكولا'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(NotificationsStore.instance.unreadCount, 3);
    expect(find.text('حسنًا'), findsOneWidget);

    await tester.tap(find.text('حسنًا'));
    await tester.pumpAndSettle();

    expect(find.text('حسنًا'), findsNothing);
  });

  testWidgets('زر الإشعارات في الشريط العلوي يفتح صفحة الإشعارات', (
    WidgetTester tester,
  ) async {
    setScreenSize(tester, const Size(390, 844));
    AuthSession.isLoggedIn = true;
    addTearDown(() {
      AuthSession.isLoggedIn = false;
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AdminDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('تعليم الكل كمقروء'), findsOneWidget);
    expect(find.text('الإشعارات'), findsWidgets);
  });
}
