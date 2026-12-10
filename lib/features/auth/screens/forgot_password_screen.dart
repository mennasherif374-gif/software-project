
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  static const Color primaryGreen = AppColors.primary;
  static const Color backgroundColor = AppColors.background;
  static const Color textColor = AppColors.black;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }


  void sendResetCode() {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      showMessage('يرجى إدخال البريد الإلكتروني');
      return;
    }

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(email)) {
      showMessage('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    showMessage(
      'تم التحقق من البريد الإلكتروني، وخدمة الاستعادة غير متاحة حاليًا',
    );
  }


  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text('استعادة كلمة المرور'),
          centerTitle: true,
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 35),

                Center(
                  child: Image.asset(
                    'assets/images/logo/logo.png',
                    height: 110,
                    width: 110,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.menu_book_rounded,
                        size: 80,
                        color: primaryGreen,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 35),

                const Text(
                  'نسيت كلمة المرور؟',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'لا تقلق! أدخل بريدك الإلكتروني وسنساعدك '
                      'على استعادة حسابك.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    height: 1.7,
                  ),
                ),

                const SizedBox(height: 35),

                const Text(
                  'البريد الإلكتروني',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'أدخل بريدك الإلكتروني',
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: sendResetCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'إرسال رابط الاستعادة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
