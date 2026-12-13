
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مرحبًا بك في لوحة تحكم دليل 👋',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'إليك نظرة عامة على نشاط معرض الكتاب.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.grey,
            ),
          ),

          const SizedBox(height: 28),

          // Statistics Cards
          LayoutBuilder(
            builder: (context, constraints) {
              int columns = constraints.maxWidth >= 1100
                  ? 4
                  : constraints.maxWidth >= 650
                  ? 2
                  : 1;

              return GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  childAspectRatio: 1.6,
                  mainAxisExtent: columns == 1 ? 132 : null,
                ),
                children: const [
                  _StatCard(
                    title: 'إجمالي الكتب',
                    value: '120',
                    icon: Icons.menu_book_rounded,
                    color: AppColors.primary,
                  ),
                  _StatCard(
                    title: 'الحجوزات النشطة',
                    value: '35',
                    icon: Icons.bookmark_added_rounded,
                    color: AppColors.gold,
                  ),
                  _StatCard(
                    title: 'المستخدمون',
                    value: '250',
                    icon: Icons.people_alt_rounded,
                    color: Colors.blue,
                  ),
                  _StatCard(
                    title: 'الناشرون',
                    value: '18',
                    icon: Icons.business_rounded,
                    color: Colors.purple,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 30),

          // Recent Reservations
          const _RecentReservationsTable(),

          const SizedBox(height: 30),

          // Popular Books
          const _PopularBooksSection(),
        ],
      ),
    );
  }
}

// Statistics Card
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),
            ],
          ),

          Text(
            value,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Recent Reservations Table
class _RecentReservationsTable extends StatelessWidget {
  const _RecentReservationsTable();

  final List<Map<String, String>> reservations = const [
    {
      'user': 'أحمد محمد',
      'book': 'أرض زيكولا',
      'date': '09/12/2026',
      'status': 'نشط',
    },
    {
      'user': 'سارة علي',
      'book': '1984',
      'date': '09/12/2026',
      'status': 'مكتمل',
    },
    {
      'user': 'محمود حسن',
      'book': 'في قلبي أنثى عبرية',
      'date': '08/12/2026',
      'status': 'ملغي',
    },
    {
      'user': 'نور أحمد',
      'book': 'أرض زيكولا',
      'date': '08/12/2026',
      'status': 'نشط',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أحدث الحجوزات',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          _TableCell(
                            title: 'المستخدم',
                            flex: 2,
                            isHeader: true,
                          ),
                          _TableCell(
                            title: 'الكتاب',
                            flex: 3,
                            isHeader: true,
                          ),
                          _TableCell(
                            title: 'تاريخ الحجز',
                            flex: 2,
                            isHeader: true,
                          ),
                          _TableCell(
                            title: 'الحالة',
                            flex: 2,
                            isHeader: true,
                          ),
                        ],
                      ),
                    ),

                    // Table Rows
                    ...reservations.map((reservation) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            _TableCell(
                              title: reservation['user']!,
                              flex: 2,
                            ),
                            _TableCell(
                              title: reservation['book']!,
                              flex: 3,
                            ),
                            _TableCell(
                              title: reservation['date']!,
                              flex: 2,
                            ),
                            Expanded(
                              flex: 2,
                              child: Center(
                                child: _ReservationStatus(
                                  status: reservation['status']!,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Table Cell
class _TableCell extends StatelessWidget {
  final String title;
  final int flex;
  final bool isHeader;

  const _TableCell({
    required this.title,
    required this.flex,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isHeader ? 13 : 14,
            fontWeight:
            isHeader ? FontWeight.bold : FontWeight.normal,
            color: isHeader
                ? AppColors.primary
                : AppColors.black,
          ),
        ),
      ),
    );
  }
}

// Reservation Status
class _ReservationStatus extends StatelessWidget {
  final String status;

  const _ReservationStatus({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color color;

    switch (status) {
      case 'نشط':
        color = AppColors.success;
        break;
      case 'مكتمل':
        color = AppColors.primary;
        break;
      default:
        color = AppColors.error;
    }

    return Container(
      constraints: const BoxConstraints(
        minWidth: 80,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Popular Books Section
class _PopularBooksSection extends StatelessWidget {
  const _PopularBooksSection();

  final List<Map<String, dynamic>> books = const [
    {
      'title': 'أرض زيكولا',
      'author': 'عمرو عبد الحميد',
      'reservations': 45,
      'percentage': 0.90,
    },
    {
      'title': 'في قلبي أنثى عبرية',
      'author': 'خولة حمدي',
      'reservations': 32,
      'percentage': 0.64,
    },
    {
      'title': '1984',
      'author': 'جورج أورويل',
      'reservations': 20,
      'percentage': 0.40,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الكتب الأكثر حجزًا',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 24),

          ...books.map((book) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              book['title'],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              book['author'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Text(
                        '${book['reservations']} حجز',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: book['percentage'],
                      minHeight: 9,
                      backgroundColor: AppColors.lightGreen,
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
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
}
