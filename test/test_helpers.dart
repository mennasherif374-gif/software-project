import 'package:daleel/core/services/local_store.dart';
import 'package:daleel/core/theme/app_theme.dart';
import 'package:daleel/features/auth/data/auth_store.dart';
import 'package:daleel/features/books/data/books_repository.dart';
import 'package:daleel/features/books/data/reservation_store.dart';
import 'package:daleel/features/books/models/book.dart';
import 'package:daleel/features/books/models/reservation.dart';
import 'package:daleel/features/notifications/data/notifications_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تغليف الشاشات بنفس إعدادات التطبيق (لغة عربي، ثيم، delegates).
Widget wrapScreen(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar')],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

/// تجهيز تخزين نضيف ومخازن فاضية قبل كل اختبار.
Future<void> resetStores() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  LocalStore.instance.resetForTesting();
  await LocalStore.instance.init();

  AuthStore.instance.resetForTesting();
  await NotificationsStore.instance.resetForTesting();
  ReservationStore.instance.resetForTesting();
}

/// تسجيل مستخدم كامل (تسجيل + كود + دخول).
Future<void> signInTestUser({
  String name = 'منة شريف',
  String email = 'menna@example.com',
  String password = '123456',
}) async {
  final SignUpOutcome outcome = await AuthStore.instance.signUp(
    name: name,
    email: email,
    password: password,
  );

  final String code = outcome.demoCode!;
  await AuthStore.instance.verifySignUpCode(code);
  await ReservationStore.instance.loadFor(email);
}

/// حجز نشط وحجز منتهي جاهزين للاختبار.
List<Reservation> sampleReservations() {
  final DateTime now = DateTime.now();

  return <Reservation>[
    Reservation(
      code: 'DALEEL-AAAA',
      bookId: BooksRepository.books[0].id,
      createdAt: now.subtract(const Duration(minutes: 30)),
      expiresAt: now.add(const Duration(hours: 2, minutes: 30)),
    ),
    Reservation(
      code: 'DALEEL-BBBB',
      bookId: BooksRepository.books[1].id,
      createdAt: now.subtract(const Duration(hours: 5)),
      expiresAt: now.subtract(const Duration(hours: 2)),
    ),
  ];
}

Book get firstBook => BooksRepository.books.first;

/// بيتأكد إن مفيش overflow أو خطأ رسم في الشجرة.
void expectNoOverflow(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}
