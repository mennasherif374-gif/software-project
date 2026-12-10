
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/admin_login_screen.dart';

void main() {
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
      home: const AdminLoginScreen(),
    );
  }
}
