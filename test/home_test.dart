import 'package:daleel/features/books/data/books_repository.dart';
import 'package:daleel/features/home/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUp(() async {
    await resetStores();
    await signInTestUser();
  });

  testWidgets('الرئيسية بتحيي المستخدم باسمه', (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('مرحبًا، منة'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('البحث بيفلتر الكتب ويغيّر عنوان القسم',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('الكتب الأكثر طلبًا'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'نجيب محفوظ');
    await tester.pumpAndSettle();

    expect(find.text('نتائج البحث'), findsOneWidget);
    expect(find.text('أولاد حارتنا'), findsOneWidget);
    expect(find.text('1984'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('البحث بكلمة مش موجودة بيطلع حالة فاضية',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'zzzznothing');
    await tester.pumpAndSettle();

    expect(find.text('لم يتم العثور على كتب'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('اختيار تصنيف بيعرض كتب التصنيف بس',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    await tester.pumpAndSettle();

    final String category = BooksRepository.categories.first;
    await tester.tap(find.text(category).first);
    await tester.pumpAndSettle();

    expect(find.text('كتب $category'), findsOneWidget);

    final List<dynamic> books = BooksRepository.byCategory(category);
    expect(books, isNotEmpty);
    expect(find.text(books.first.title as String), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('كل التصنيفات المعروضة فيها كتب',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    await tester.pumpAndSettle();

    for (final String category in BooksRepository.categories) {
      expect(find.text(category), findsWidgets);
      expect(BooksRepository.countForCategory(category), greaterThan(0));
    }
  });
}
