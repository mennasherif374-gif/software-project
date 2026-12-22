
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/network/auth_service.dart';
import 'core/network/offline_queue.dart';
import 'core/network/realtime_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/admin_login_screen.dart';
import 'features/auth/screens/auth_session.dart';
import 'features/dashboard/screens/admin_dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة التخزين المحلي (Hive) قبل أي حاجة بتستخدمه.
  await Hive.initFlutter();

  // قراءة التوكن المحفوظ من مرة فاتت.
  await AuthService.instance.init();

  // طابور الحجوزات اللي مستنية النت (offline_queue).
  await OfflineQueue.instance.init(AuthService.instance.api);

  // [تعديل] لو فيه توكن محفوظ: بنتأكد منه من السيرفر الأول.
  // قبل كده التطبيق كان بيوصل الـ socket ويفضل واقف على شاشة اللوجين
  // حتى لو التوكن لسه شغال، فـ "تذكرني" مكانت بتعمل حاجة.
  if (AuthService.instance.isLoggedIn) {
    final valid = await AuthService.instance.verifyToken();
    if (valid) {
      AuthSession.isLoggedIn = true;
      RealtimeService.instance.connect(AuthService.instance.token!);
    }
  }

  runApp(const AdminDaleelApp());
}

class AdminDaleelApp extends StatelessWidget {
  const AdminDaleelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'دليل - لوحة الإدارة',
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      // [تعديل] لو التوكن لسه سليم، التطبيق بيفتح على الداشبورد على طول.
      home: AuthSession.isLoggedIn
          ? const AdminDashboardScreen()
          : const AdminLoginScreen(),
    );
  }
}
