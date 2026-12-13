import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<Map<String, String>> questions = <Map<String, String>>[
    <String, String>{
      'question': 'كيف أبحث عن كتاب؟',
      'answer':
          'من الصفحة الرئيسية اكتب اسم الكتاب أو اسم المؤلف في شريط البحث. '
              'تقدر كمان تصفّح حسب التصنيف أو دار النشر أو القاعة.',
    },
    <String, String>{
      'question': 'كيف أحجز كتابًا؟',
      'answer':
          'افتح صفحة تفاصيل الكتاب واضغط «احجز الكتاب». بعد الحجز هتلاقي رمز '
              'QR في شاشة التأكيد وفي «حجوزاتي».',
    },
    <String, String>{
      'question': 'ما مدة الحجز؟',
      'answer':
          'مدة الاحتفاظ بالكتاب بعد الحجز 3 ساعات. الشاشة بتوريك العدّاد '
              'التنازلي، والحجز بيتحوّل لـ «منتهي» لوحده لما الوقت يخلص.',
    },
    <String, String>{
      'question': 'هل يمكنني إلغاء الحجز؟',
      'answer':
          'أيوه، من «حجوزاتي» اضغط «إلغاء الحجز» وأكد. الكتاب بيرجع متاح تاني '
              'على طول.',
    },
    <String, String>{
      'question': 'كيف أصل إلى مكان الكتاب؟',
      'answer':
          'من صفحة تفاصيل الكتاب اضغط «عرض الموقع»، وهتلاقي القاعة ورقم '
              'الجناح ورسم تخطيطي بيوضّح القاعة.',
    },
    <String, String>{
      'question': 'كيف أستخدم رمز QR؟',
      'answer':
          'افتح «حجوزاتي» واضغط «عرض الرمز»، واعرضه للبائع في الجناح عشان '
              'يقرأه ويستلم الكتاب.',
    },
    <String, String>{
      'question': 'هل التطبيق محتاج إنترنت؟',
      'answer':
          'لا، الكتالوج والخطوط والحجوزات كلها على الجهاز، فالتطبيق شغال '
              'أوفلاين.',
    },
    <String, String>{
      'question': 'حجوزاتي مش ظاهرة بعد ما قفلت التطبيق',
      'answer':
          'الحجوزات مربوطة بالحساب اللي سجلت بيه دخول على نفس الجهاز. لو '
              'سجلت دخول بحساب تاني، الحجوزات بتبقى بتاعة الحساب الأول.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المساعدة والأسئلة الشائعة')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.support_agent_rounded,
                  color: AppColors.white,
                  size: 38,
                ),
                SizedBox(height: 12),
                Text(
                  'كيف يمكننا مساعدتك؟',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'إجابات سريعة عن أهم الأسئلة في تطبيق دليل.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'الأسئلة الشائعة',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 12),
          for (final Map<String, String> item in questions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    iconColor: AppColors.primary,
                    collapsedIconColor: AppColors.primary,
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: Text(
                      item['question']!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          item['answer']!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.8,
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
