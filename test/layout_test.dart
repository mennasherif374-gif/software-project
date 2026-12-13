import 'package:daleel/features/auth/data/auth_store.dart';
import 'package:daleel/features/auth/screens/forgot_password_screen.dart';
import 'package:daleel/features/auth/screens/login_screen.dart';
import 'package:daleel/features/auth/screens/signup_screen.dart';
import 'package:daleel/features/auth/screens/verification_screen.dart';
import 'package:daleel/features/books/data/books_repository.dart';
import 'package:daleel/features/books/data/reservation_store.dart';
import 'package:daleel/features/books/models/reservation.dart';
import 'package:daleel/features/books/screens/book_details_screen.dart';
import 'package:daleel/features/books/screens/book_list_screen.dart';
import 'package:daleel/features/books/screens/book_location_screen.dart';
import 'package:daleel/features/books/screens/halls_screen.dart';
import 'package:daleel/features/books/screens/my_reservations_screen.dart';
import 'package:daleel/features/books/screens/publishers_screen.dart';
import 'package:daleel/features/books/screens/reservation_qr_screen.dart';
import 'package:daleel/features/books/screens/reservation_success_screen.dart';
import 'package:daleel/features/home/screens/home_screen.dart';
import 'package:daleel/features/notifications/screens/notifications_screen.dart';
import 'package:daleel/features/onboarding/screens/onboarding_screen.dart';
import 'package:daleel/features/profile/screens/about_screen.dart';
import 'package:daleel/features/profile/screens/edit_profile_screen.dart';
import 'package:daleel/features/profile/screens/help_screen.dart';
import 'package:daleel/features/profile/screens/profile_screen.dart';
import 'package:daleel/features/profile/screens/terms_privacy_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// كل شاشات التطبيق لازم تترسم من غير overflow على مقاس موبايل عادي
/// (390×844) وعلى موبايل صغير (320×640).
void main() {
  late Reservation activeReservation;
  late Reservation expiredReservation;

  setUp(() async {
    await resetStores();
    await signInTestUser();

    final List<Reservation> sample = sampleReservations();
    activeReservation = sample[0];
    expiredReservation = sample[1];
  });

  tearDown(() {
    ReservationStore.instance.stopTicker();
  });

  final Map<String, Widget Function()> screens = <String, Widget Function()>{
    'onboarding': () => const OnboardingScreen(),
    'login': () => const LoginScreen(),
    'signup': () => const SignupScreen(),
    'forgot password': () => const ForgotPasswordScreen(),
    'verification': () => const VerificationScreen(email: 'menna@example.com'),
    'home': () => const HomeScreen(),
    'book details': () => BookDetailsScreen(book: BooksRepository.books.first),
    'book location': () =>
        BookLocationScreen(book: BooksRepository.books.first),
    'book list': () => BookListScreen(
          title: 'كل الكتب',
          books: BooksRepository.books,
        ),
    'publishers': () => const PublishersScreen(),
    'halls': () => const HallsScreen(),
    'hall books': () => HallBooksScreen(
          hall: BooksRepository.halls.first,
        ),
    'my reservations': () => const MyReservationsScreen(),
    'notifications': () => const NotificationsScreen(),
    'profile': () => const ProfileScreen(),
    'edit profile': () => const EditProfileScreen(),
    'help': () => const HelpScreen(),
    'about': () => const AboutScreen(),
    'terms': () => const TermsPrivacyScreen(),
  };

  const List<Size> sizes = <Size>[
    Size(390, 844),
    Size(320, 640),
  ];

  for (final MapEntry<String, Widget Function()> entry in screens.entries) {
    for (final Size size in sizes) {
      testWidgets(
        '${entry.key} بدون overflow على ${size.width.toInt()}×${size.height.toInt()}',
        (WidgetTester tester) async {
          await setSurface(tester, size);
          await tester.pumpWidget(wrapScreen(entry.value()));
          await tester.pump(const Duration(milliseconds: 350));

          expectNoOverflow(tester);

          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

  for (final Size size in sizes) {
    testWidgets(
      'حجوزاتي فيها حجز نشط ومنتهي على ${size.width.toInt()}',
      (WidgetTester tester) async {
        ReservationStore.instance.resetForTesting(
          initial: <Reservation>[activeReservation, expiredReservation],
        );

        await setSurface(tester, size);
        await tester.pumpWidget(wrapScreen(const MyReservationsScreen()));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('حجوزات نشطة'), findsOneWidget);
        expect(find.text('حجوزات منتهية'), findsOneWidget);
        expect(find.text('انتهت مدة الحجز'), findsOneWidget);
        expect(find.text('حجز نشط'), findsOneWidget);
        expectNoOverflow(tester);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'شاشة رمز الحجز بتعرض QR على ${size.width.toInt()}',
      (WidgetTester tester) async {
        await setSurface(tester, size);
        await tester.pumpWidget(
          wrapScreen(
            ReservationQrScreen(
              reservation: activeReservation,
              book: BooksRepository.byId(activeReservation.bookId)!,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(activeReservation.code), findsOneWidget);
        expectNoOverflow(tester);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'شاشة نجاح الحجز بتعرض QR على ${size.width.toInt()}',
      (WidgetTester tester) async {
        await setSurface(tester, size);
        await tester.pumpWidget(
          wrapScreen(
            ReservationSuccessScreen(
              reservation: activeReservation,
              book: BooksRepository.byId(activeReservation.bookId)!,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('تم الحجز بنجاح!'), findsOneWidget);
        expect(find.text(activeReservation.code), findsOneWidget);
        expectNoOverflow(tester);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'شاشة التحقق مع كود تجريبي على ${size.width.toInt()}',
      (WidgetTester tester) async {
        await AuthStore.instance.signOut();
        await AuthStore.instance.signUp(
          name: 'منة شريف',
          email: 'menna2@example.com',
          password: '123456',
        );

        await setSurface(tester, size);
        await tester.pumpWidget(
          wrapScreen(const VerificationScreen(email: 'menna2@example.com')),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.textContaining('رمز التحقق:'),
          findsOneWidget,
        );
        expectNoOverflow(tester);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}

Future<void> setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}
