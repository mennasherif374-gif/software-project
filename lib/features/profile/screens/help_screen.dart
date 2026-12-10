
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const Color primaryGreen = AppColors.primary;
  static const Color backgroundColor = AppColors.background;
  static const Color textColor = AppColors.black;


  final List<Map<String, String>> questions = const [
    {
      'question': 'كيف أبحث عن كتاب؟',
      'answer':
      'من الصفحة الرئيسية، اضغط على شريط البحث واكتب اسم الكتاب أو اسم المؤلف.',
    },
    {
      'question': 'كيف أحجز كتابًا؟',
      'answer':
      'اختر الكتاب المناسب، وافتح صفحة تفاصيله، ثم اضغط على زر حجز الكتاب.',
    },
    {
      'question': 'ما مدة الحجز؟',
      'answer':
      'مدة الاحتفاظ بالكتاب بعد الحجز هي 3 ساعات.',
    },
    {
      'question': 'هل يمكنني إلغاء الحجز؟',
      'answer':
      'يمكن إلغاء الحجز من شاشة حجوزاتي بعد تفعيل خاصية الإلغاء.',
    },
    {
      'question': 'كيف أصل إلى مكان الكتاب؟',
      'answer':
      'من صفحة تفاصيل الكتاب، اضغط على عرض الموقع لمعرفة القاعة ورقم الجناح.',
    },
    {
      'question': 'كيف أستخدم رمز QR؟',
      'answer':
      'بعد تأكيد الحجز سيظهر رمز QR الخاص بالحجز، ويمكن عرضه عند استلام الكتاب.',
    },
  ];


  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: textColor),
          title: const Text(
            'المساعدة والأسئلة الشائعة',
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.support_agent_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'كيف يمكننا مساعدتك؟',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'ستجد هنا إجابات عن أهم الأسئلة المتعلقة بتطبيق دليل.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'الأسئلة الشائعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 15),

            ...questions.map(
                  (item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ExpansionTile(
                  iconColor: primaryGreen,
                  collapsedIconColor: primaryGreen,
                  title: Text(
                    item['question']!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    16, 0, 16, 16,
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        item['answer']!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
