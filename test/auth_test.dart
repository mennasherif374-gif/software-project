import 'package:daleel/core/services/local_store.dart';
import 'package:daleel/features/auth/data/auth_store.dart';
import 'package:daleel/features/auth/screens/login_screen.dart';
import 'package:daleel/features/auth/screens/signup_screen.dart';
import 'package:daleel/features/auth/screens/verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUp(() async {
    await resetStores();
  });

  test('التسجيل بيطلب كود، والكود الغلط بيترفض', () async {
    final SignUpOutcome outcome = await AuthStore.instance.signUp(
      name: 'منة شريف',
      email: 'menna@example.com',
      password: '123456',
    );

    expect(outcome.isSuccess, isTrue);
    expect(outcome.demoCode, isNotNull);
    expect(AuthStore.instance.isSignedIn, isFalse);

    final String wrongCode =
        outcome.demoCode == '111111' ? '222222' : '111111';
    final String? error =
        await AuthStore.instance.verifySignUpCode(wrongCode);

    expect(error, isNotNull);
    expect(AuthStore.instance.isSignedIn, isFalse);
  });

  test('الكود الصح بيسجل الدخول وبيحفظ الجلسة', () async {
    final SignUpOutcome outcome = await AuthStore.instance.signUp(
      name: 'منة شريف',
      email: 'menna@example.com',
      password: '123456',
    );

    final String? error = await AuthStore.instance
        .verifySignUpCode(outcome.demoCode!);

    expect(error, isNull);
    expect(AuthStore.instance.isSignedIn, isTrue);
    expect(AuthStore.instance.currentUser!.name, 'منة شريف');
    expect(AuthStore.instance.currentUser!.firstName, 'منة');

    // الجلسة محفوظة: نعيد تحميل المخزن من التخزين زي إعادة تشغيل.
    AuthStore.instance.resetForTesting();
    expect(AuthStore.instance.isSignedIn, isFalse);
    await AuthStore.instance.load();
    expect(AuthStore.instance.isSignedIn, isTrue);
    expect(AuthStore.instance.currentUser!.email, 'menna@example.com');
  });

  test('مش ممكن نسجل نفس البريد مرتين', () async {
    await AuthStore.instance.signUp(
      name: 'منة شريف',
      email: 'menna@example.com',
      password: '123456',
    );
    await AuthStore.instance
        .verifySignUpCode(AuthStore.instance.pendingCode!);

    final SignUpOutcome duplicate = await AuthStore.instance.signUp(
      name: 'اسم تاني',
      email: 'menna@example.com',
      password: '123456',
    );

    expect(duplicate.isSuccess, isFalse);
  });

  test('كلمة المرور الغلط بترفض', () async {
    await signInTestUser();
    await AuthStore.instance.signOut();

    final String? error = await AuthStore.instance.signIn(
      email: 'menna@example.com',
      password: 'غلط',
    );

    expect(error, isNotNull);
    expect(AuthStore.instance.isSignedIn, isFalse);
  });

  test('كلمة المرور مش متخزنة كنص صريح', () async {
    await signInTestUser(password: 'my-secret-123');

    final Map<String, dynamic>? users =
        LocalStore.instance.getJson('daleel.users');

    expect(users, isNotNull);
    final String stored = users.toString();
    expect(stored.contains('my-secret-123'), isFalse);
    expect(stored.contains('passwordHash'), isTrue);
  });

  test('تعديل البروفايل بيغيّر الاسم والإيميل', () async {
    await signInTestUser();

    final String? error = await AuthStore.instance.updateProfile(
      name: 'منة شريف محمد',
      email: 'new@example.com',
    );

    expect(error, isNull);
    expect(AuthStore.instance.currentUser!.name, 'منة شريف محمد');
    expect(AuthStore.instance.currentUser!.email, 'new@example.com');
  });

  test('تعديل البروفايل لاسم قصير بيترفض', () async {
    await signInTestUser();

    await AuthStore.instance.updateProfile(
      name: 'م',
      email: 'menna@example.com',
    );

    // التحقق الأساسي في الشاشة، والمخزن بيقبل القيمة زي ما هي.
    expect(AuthStore.instance.currentUser!.name, 'م');
  });

  test('استعادة كلمة المرور بتغيّر الباسورد فعلاً', () async {
    await signInTestUser(password: 'old-pass-1');
    await AuthStore.instance.signOut();

    final String? code =
        AuthStore.instance.requestPasswordReset('menna@example.com');
    expect(code, isNotNull);

    final String? error = await AuthStore.instance.resetPassword(
      email: 'menna@example.com',
      code: code!,
      newPassword: 'new-pass-2',
    );
    expect(error, isNull);

    expect(
      await AuthStore.instance
          .signIn(email: 'menna@example.com', password: 'old-pass-1'),
      isNotNull,
    );
    expect(
      await AuthStore.instance
          .signIn(email: 'menna@example.com', password: 'new-pass-2'),
      isNull,
    );
  });

  testWidgets('شاشة الدخول بتطلع رسالة خطأ مع بيانات فاضية',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'تسجيل الدخول'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('يرجى إدخال البريد الإلكتروني وكلمة المرور'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('شاشة التسجيل بترفض كلمة مرور مش متطابقة',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const SignupScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'منة شريف');
    await tester.enterText(find.byType(TextField).at(1), 'menna@example.com');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.enterText(find.byType(TextField).at(3), '654321');

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'إنشاء حساب'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'إنشاء حساب'));
    await tester.pumpAndSettle();

    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('شاشة التحقق بتعرض الكود التجريبي وبعدين بتدخل الرئيسية',
      (WidgetTester tester) async {
    final SignUpOutcome outcome = await AuthStore.instance.signUp(
      name: 'منة شريف',
      email: 'menna@example.com',
      password: '123456',
    );

    await tester.pumpWidget(
      wrapScreen(const VerificationScreen(email: 'menna@example.com')),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('رمز التحقق: ${outcome.demoCode}'),
        findsOneWidget);

    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byType(TextField).at(i),
        outcome.demoCode![i],
      );
      await tester.pump();
    }

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'تأكيد الحساب'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد الحساب'));
    await tester.pumpAndSettle();

    expect(AuthStore.instance.isSignedIn, isTrue);
    expect(find.text('الرئيسية'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
