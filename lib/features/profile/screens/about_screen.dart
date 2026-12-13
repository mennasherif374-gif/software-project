
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
          backgroundColor: backgroundColor,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: textColor),
          title: const Text(
            'عن التطبيق',
            style: TextStyle(
              color: textColor,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 15),

              // App logo
              Container(
                width: 125,
                height: 125,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Image.asset(
                  'assets/images/logo/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.menu_book_rounded,
                      size: 75,
                      color: primaryGreen,
                    );
                  },
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'دليل',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'اكتشف كتابك واحجزه بسهولة',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 30),

              _infoCard(
                title: 'عن دليل',
                description:
                'دليل هو تطبيق يساعد زوار معارض الكتب على اكتشاف الكتب والبحث عنها، ومعرفة أسعارها ودور النشر وأماكن وجودها داخل المعرض، مع إمكانية حجز الكتب ومتابعة الحجوزات بسهولة.',
                icon: Icons.auto_stories_rounded,
              ),

              const SizedBox(height: 15),

              _infoCard(
                title: 'رؤيتنا',
                description:
                'نسعى إلى جعل تجربة زيارة معارض الكتب أسهل وأكثر تنظيمًا، ومساعدة كل قارئ في الوصول إلى الكتاب الذي يبحث عنه.',
                icon: Icons.visibility_outlined,
              ),

              const SizedBox(height: 15),

              _infoCard(
                title: 'مميزات التطبيق',
                description:
                '• البحث عن الكتب والمؤلفين\n'
                    '• تصفح الكتب حسب التصنيف أو دار النشر أو القاعة\n'
                    '• معرفة الأسعار ودور النشر\n'
                    '• معرفة القاعات وأرقام الأجنحة وخريطة مبسّطة\n'
                    '• حجز الكتب لمدة 3 ساعات مع عدّاد تنازلي\n'
                    '• رمز QR لكل حجز\n'
                    '• إشعارات بحالة الحجوزات',
                icon: Icons.stars_rounded,
              ),

              const SizedBox(height: 15),

              _infoCard(
                title: 'عن البيانات في النسخة الحالية',
                description:
                'بيانات الكتب والأسعار وأرقام الأجنحة في هذه النسخة تجريبية، '
                    'والحسابات والحجوزات محفوظة على الجهاز نفسه. وربط المعرض '
                    'بخادم (API) سيجعل البيانات حقيقية ومتزامنة بين الأجهزة.',
                icon: Icons.info_outline_rounded,
              ),

              const SizedBox(height: 30),

              Text(
                'دليل - الإصدار 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'صُنع بحب لكل محبي القراءة ❤️',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: primaryGreen,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              height: 1.8,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
