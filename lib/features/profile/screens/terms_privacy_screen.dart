
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TermsPrivacyScreen extends StatelessWidget {
  const TermsPrivacyScreen({super.key});

  static const Color primaryGreen = AppColors.primary;
  static const Color backgroundColor = AppColors.background;
  static const Color textColor = AppColors.black;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text(
            'الشروط والخصوصية',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section(
                'شروط الاستخدام',
                'باستخدامك تطبيق دليل، فإنك توافق على الالتزام بالشروط التالية:',
                [
                  'يجب إدخال بيانات صحيحة عند إنشاء الحساب.',
                  'يُستخدم التطبيق للبحث عن الكتب واستعراض بياناتها وحجزها.',
                  'مدة الحجز 3 ساعات من وقت تأكيد الحجز.',
                  'يجب إلغاء الحجز إذا لم تعد بحاجة إليه.',
                  'يحتفظ التطبيق بالحق في تحديث الخدمات والشروط عند الحاجة.',
                ],
              ),
              const SizedBox(height: 24),
              _section(
                'سياسة الخصوصية',
                'نحن نهتم بخصوصية المستخدم ونسعى إلى حماية بياناته.',

                  [
                    'قد نطلب بيانات مثل الاسم والبريد الإلكتروني لإنشاء الحساب.',
                    'تُستخدم البيانات لتقديم خدمات التطبيق وإدارة الحجوزات.',
                    'يجب الحفاظ على سرية كلمة المرور وعدم مشاركتها مع الآخرين.',
                    'يُنصح بتسجيل الخروج عند استخدام جهاز مشترك.',
                    'سيتم توضيح أنواع البيانات التي يتم جمعها وكيفية تخزينها ومشاركتها عند ربط التطبيق بالخادم.',
                  ]

              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'آخر تحديث: ديسمبر 2026\n\n'
                      'تطبيق دليل - اكتشف كتابك القادم.',
                  style: TextStyle(
                    color: primaryGreen,
                    height: 1.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String description, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            color: textColor,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map(
              (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: primaryGreen,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 14,
                      color: textColor,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
