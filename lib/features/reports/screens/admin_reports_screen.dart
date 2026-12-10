
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  static const List<Map<String, dynamic>> weeklyReservations = [
    {'day': 'السبت', 'count': 12},
    {'day': 'الأحد', 'count': 18},
    {'day': 'الاثنين', 'count': 9},
    {'day': 'الثلاثاء', 'count': 24},
    {'day': 'الأربعاء', 'count': 16},
    {'day': 'الخميس', 'count': 30},
    {'day': 'الجمعة', 'count': 21},
  ];

  static const List<Map<String, dynamic>> popularBooks = [
    {'title': 'أرض زيكولا', 'author': 'عمرو عبد الحميد', 'count': 45},
    {
      'title': 'في قلبي أنثى عبرية',
      'author': 'خولة حمدي',
      'count': 38,
    },
    {'title': '1984', 'author': 'جورج أورويل', 'count': 29},
    {
      'title': 'قواعد العشق الأربعون',
      'author': 'إليف شافاق',
      'count': 22,
    },
  ];

  Widget buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildWeeklyChart() {
    const maxCount = 30;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(
            'الحجوزات خلال الأسبوع',
            Icons.bar_chart_rounded,
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 195,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth =
                constraints.maxWidth < 430 ? 430.0 : constraints.maxWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: chartWidth,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: weeklyReservations.map((item) {
                        final count = item['count'] as int;
                        final barHeight = (count / maxCount) * 125.0;

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  height: barHeight,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(7),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  item['day'] as String,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(
            'حالات الحجوزات',
            Icons.pie_chart_outline_rounded,
          ),
          const SizedBox(height: 24),
          buildStatusRow('نشط', 45, Colors.green),
          const SizedBox(height: 20),
          buildStatusRow('منتهي', 30, Colors.orange),
          const SizedBox(height: 20),
          buildStatusRow('ملغي', 25, Colors.red),
        ],
      ),
    );
  }

  Widget buildStatusRow(
      String title,
      int count,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.grey,
                  fontSize: 13,
                ),
              ),
            ),
            Text(
              '$count%',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: count / 100,
            minHeight: 10,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget buildPopularBooks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(
            'أكثر الكتب حجزًا',
            Icons.menu_book_rounded,
          ),
          const SizedBox(height: 15),
          ...popularBooks.asMap().entries.map((entry) {
            final index = entry.key;
            final book = entry.value;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                border: index == popularBooks.length - 1
                    ? null
                    : const Border(
                  bottom: BorderSide(
                    color: Color(0xFFEEEEEE),
                  ),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.lightGreen,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book['title'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book['author'] as String,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${book['count']} حجز',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: AppColors.background,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPadding = width < 600 ? 12.0 : 24.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'التقارير والإحصائيات',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'ملخص أداء منصة دليل وإحصائيات المعرض',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),

                  LayoutBuilder(
                    builder: (context, cardConstraints) {
                      final cardWidth = cardConstraints.maxWidth >= 1000
                          ? (cardConstraints.maxWidth - 36) / 4
                          : cardConstraints.maxWidth >= 550
                          ? (cardConstraints.maxWidth - 12) / 2
                          : cardConstraints.maxWidth;

                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: cardWidth,
                            child: buildStatCard(
                              'إجمالي الكتب',
                              '120',
                              Icons.menu_book_rounded,
                              Colors.blue,
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: buildStatCard(
                              'الناشرون',
                              '18',
                              Icons.business_rounded,
                              Colors.orange,
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: buildStatCard(
                              'المستخدمون',
                              '350',
                              Icons.people_alt_rounded,
                              Colors.purple,
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: buildStatCard(
                              'إجمالي الحجوزات',
                              '100',
                              Icons.bookmark_added_rounded,
                              Colors.green,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  LayoutBuilder(
                    builder: (context, sectionConstraints) {
                      if (sectionConstraints.maxWidth >= 850) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: buildWeeklyChart()),
                            const SizedBox(width: 16),
                            Expanded(child: buildStatusCard()),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          buildWeeklyChart(),
                          const SizedBox(height: 16),
                          buildStatusCard(),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  buildPopularBooks(),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
