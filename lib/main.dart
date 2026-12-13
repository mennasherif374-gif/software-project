import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_store.dart';
import 'features/books/data/reservation_store.dart';
import 'features/notifications/data/notifications_store.dart';
import 'features/splash/screens/splash_screen.dart';

/// تهيئة التخزين المحلي والمخازن قبل أول إطار.
///
/// بتتنادى من main() ومن الاختبارات، وبتشتغل أكتر من مرة من غير مشاكل.
Future<void> bootstrap() async {
  await LocalStore.instance.init();
  await AuthStore.instance.load();
  await NotificationsStore.instance.load();
  await ReservationStore.instance
      .loadFor(AuthStore.instance.currentUser?.email);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await bootstrap();
  runApp(const DaleelApp());
}

class DaleelApp extends StatelessWidget {
  const DaleelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دليل',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}
