import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/auth_store.dart';

/// استعادة كلمة المرور.
///
/// **تجريبي**: مفيش بريد حقيقي، فالكود بيتولّد على الجهاز وبيتعرض في الشاشة،
/// وبعد كده بيتغيّر الـ hash المحفوظ محليًا. مع ربط الـ API الخطوة دي هتبقى
/// إرسال كود حقيقي على الإيميل.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  bool _codeSent = false;
  bool _obscure = true;
  bool _isSubmitting = false;
  String? _errorText;
  String? _demoCode;

  @override
  void dispose() {
    emailController.dispose();
    codeController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _requestCode() {
    final String email = emailController.text.trim();
    setState(() => _errorText = null);

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _errorText = 'يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    final String? code = AuthStore.instance.requestPasswordReset(email);
    if (code == null) {
      setState(
        () => _errorText = 'لا يوجد حساب بهذا البريد الإلكتروني',
      );
      return;
    }

    setState(() {
      _codeSent = true;
      _demoCode = code;
    });
  }

  Future<void> _applyNewPassword() async {
    setState(() => _errorText = null);

    final String code = codeController.text.trim();
    final String password = passwordController.text;
    final String confirm = confirmController.text;

    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      setState(() => _errorText = 'رمز الاستعادة 6 أرقام');
      return;
    }

    if (password.length < 6) {
      setState(() => _errorText = 'يجب ألا تقل كلمة المرور عن 6 أحرف');
      return;
    }

    if (password != confirm) {
      setState(() => _errorText = 'كلمتا المرور غير متطابقتين');
      return;
    }

    setState(() => _isSubmitting = true);

    final String? error = await AuthStore.instance.resetPassword(
      email: emailController.text.trim(),
      code: code,
      newPassword: password,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      setState(() => _errorText = error);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تغيير كلمة المرور، سجّل دخولك من جديد')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('استعادة كلمة المرور')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: 12),
              Center(
                child: Image.asset(
                  'assets/images/logo/logo.png',
                  height: 96,
                  width: 96,
                  fit: BoxFit.contain,
                  errorBuilder: (BuildContext context, Object error,
                          StackTrace? stackTrace) =>
                      const Icon(
                    Icons.menu_book_rounded,
                    size: 72,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                _codeSent ? 'رمز الاستعادة' : 'نسيت كلمة المرور؟',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _codeSent
                    ? 'أدخل هذا الرمز وكلمة مرور جديدة، ثم سجّل دخولك.'
                    : 'أدخل بريدك الإلكتروني وسنُنشئ لك رمزًا لاستعادة الحساب.',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.grey,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 24),
              if (!_codeSent) ...<Widget>[
                const Text(
                  'البريد الإلكتروني',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'أدخل بريدك الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _requestCode,
                    child: const Text('إرسال رمز الاستعادة'),
                  ),
                ),
              ] else ...<Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lightGold,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        'نسخة تجريبية: هذا الرمز هو ما يُرسَل في البريد عادةً',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'رمز الاستعادة: $_demoCode',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'الرمز',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '6 أرقام',
                    counterText: '',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'كلمة المرور الجديدة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passwordController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: '6 أحرف على الأقل',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'إظهار' : 'إخفاء',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'تأكيد كلمة المرور',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmController,
                  obscureText: _obscure,
                  decoration: const InputDecoration(
                    hintText: 'أعد إدخال كلمة المرور',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _applyNewPassword,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.white,
                            ),
                          )
                        : const Text('حفظ كلمة المرور'),
                  ),
                ),
              ],
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorText!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
