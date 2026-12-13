import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../books/data/reservation_store.dart';
import '../../home/screens/home_screen.dart';
import '../data/auth_store.dart';

/// التحقق من كود التسجيل.
///
/// مفيش سيرفر ولا بريد، فالكود بيتولّد على الجهاز وبيتعرض هنا في صندوق
/// واضح إنه تجريبي. الشاشة كلها قابلة للتمرير عشان ماتتقطعش على الموبايل
/// الصغير.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key, required this.email});

  final String email;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final List<TextEditingController> controllers =
      List<TextEditingController>.generate(
    6,
    (int index) => TextEditingController(),
  );

  final List<FocusNode> focusNodes = List<FocusNode>.generate(
    6,
    (int index) => FocusNode(),
  );

  bool isSubmitting = false;
  String? errorText;

  @override
  void dispose() {
    for (final TextEditingController controller in controllers) {
      controller.dispose();
    }
    for (final FocusNode node in focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _code =>
      controllers.map((TextEditingController c) => c.text).join();

  Future<void> _verify() async {
    setState(() => errorText = null);

    if (!RegExp(r'^[0-9]{6}$').hasMatch(_code)) {
      setState(() => errorText = 'أدخل رمز التحقق المكوّن من 6 أرقام');
      return;
    }

    setState(() => isSubmitting = true);
    final String? error = await AuthStore.instance.verifySignUpCode(_code);

    if (!mounted) return;

    if (error != null) {
      setState(() {
        isSubmitting = false;
        errorText = error;
      });
      return;
    }

    await ReservationStore.instance
        .loadFor(AuthStore.instance.currentUser?.email);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const HomeScreen(),
      ),
      (Route<dynamic> route) => false,
    );
  }

  void _resend() {
    final String? code = AuthStore.instance.regeneratePendingCode();
    if (code == null) {
      setState(() => errorText = 'لا توجد عملية تسجيل جارية، ابدأ من جديد.');
      return;
    }

    for (final TextEditingController controller in controllers) {
      controller.clear();
    }
    focusNodes.first.requestFocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إنشاء رمز جديد')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? demoCode = AuthStore.instance.pendingCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('التحقق من الحساب')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            children: <Widget>[
              Image.asset(
                'assets/images/logo/logo.png',
                height: 92,
                width: 92,
                fit: BoxFit.contain,
                errorBuilder: (BuildContext context, Object error,
                        StackTrace? stackTrace) =>
                    const Icon(
                  Icons.menu_book_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'تحقق من بريدك الإلكتروني',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'أدخل رمز التحقق المكوّن من 6 أرقام المُرسل إلى:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.grey,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              _buildDemoCodeBox(demoCode),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  const double gap = 8;
                  final double boxWidth =
                      ((constraints.maxWidth - (gap * 5)) / 6).clamp(36.0, 50.0);

                  return Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(6, (int index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == 5 ? 0 : gap,
                        ),
                        child: SizedBox(
                          width: boxWidth,
                          height: 54,
                          child: TextField(
                            controller: controllers[index],
                            focusNode: focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 1,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (String value) {
                              if (value.isNotEmpty && index < 5) {
                                focusNodes[index + 1].requestFocus();
                              } else if (value.isEmpty && index > 0) {
                                focusNodes[index - 1].requestFocus();
                              }
                            },
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              if (errorText != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    errorText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _verify,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.white,
                          ),
                        )
                      : const Text('تأكيد الحساب'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _resend,
                child: const Text('إعادة إرسال الرمز'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoCodeBox(String? code) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.science_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'نسخة تجريبية: لا يُرسَل بريد فعليًا',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            code == null ? '—' : 'رمز التحقق: $code',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
