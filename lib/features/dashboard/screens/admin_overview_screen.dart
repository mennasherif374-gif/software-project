import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/auth_service.dart';
import '../../../core/theme/app_colors.dart';

class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  // [تعديل] الشاشة دي كانت StatelessWidget بأرقام ثابتة (120 كتاب،
  // 35 حجز، 250 مستخدم). بقت بتقرأ من السيرفر.
  bool _loading = true;
  String? _error;

  int _booksCount = 0;
  int _activeReservations = 0;

  List<Map<String, String>> _recentReservations = [];
  List<Map<String, dynamic>> _popularBooks = [];

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  /// [إضافة] بنجيب الكتب والحجوزات مع بعض (طلبين في نفس الوقت).
  Future<void> _loadOverview() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = AuthService.instance.api;
      final results = await Future.wait([
        api.get('/api/books'),
        api.get('/api/reservations'),
      ]);

      final books =
          ((results[0]['books'] as List?) ?? <dynamic>[]).whereType<Map>();
      final reservations =
          ((results[1]['reservations'] as List?) ?? <dynamic>[])
              .whereType<Map>()
              .toList();

      // الأحدث الأول.
      reservations.sort((a, b) {
        final first = DateTime.tryParse((a['createdAt'] ?? '').toString());
        final second = DateTime.tryParse((b['createdAt'] ?? '').toString());
        if (first == null || second == null) return 0;
        return second.compareTo(first);
      });

      final active = reservations
          .where((item) => (item['status'] ?? '').toString() == 'active')
          .length;

      // [إضافة] "الأكثر حجزًا" بقت محسوبة من الحجوزات الحقيقية
      // بدل أرقام مكتوبة في الكود.
      final counts = <String, int>{};
      for (final item in reservations) {
        final title = (item['bookTitle'] ?? '').toString();
        if (title.isEmpty) continue;
        counts[title] = (counts[title] ?? 0) + 1;
      }
      final sortedTitles = counts.keys.toList()
        ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
      final maxCount = sortedTitles.isEmpty ? 0 : counts[sortedTitles.first]!;

      if (!mounted) return;
      setState(() {
        _booksCount = books.length;
        _activeReservations = active;
        _recentReservations =
            reservations.take(5).map(_reservationRow).toList();
        _popularBooks = sortedTitles.take(3).map((title) {
          final count = counts[title] ?? 0;
          return <String, dynamic>{
            'title': title,
            'author': '${count} حجز',
            'reservations': count,
            'percentage': maxCount == 0 ? 0.0 : count / maxCount,
          };
        }).toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  /// [إضافة] تحويل حجز السيرفر لصف الجدول.
  Map<String, String> _reservationRow(Map<dynamic, dynamic> raw) {
    final createdAt =
        DateTime.tryParse((raw['createdAt'] ?? '').toString())?.toLocal();
    final date = createdAt == null
        ? '—'
        : '${createdAt.day.toString().padLeft(2, '0')}/'
            '${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year}';

    return <String, String>{
      'user': (raw['userName'] ?? '').toString(),
      'book': (raw['bookTitle'] ?? '').toString(),
      'date': date,
      'status': _statusLabel((raw['status'] ?? '').toString()),
    };
  }

  String _statusLabel(String code) {
    switch (code) {
      case 'active':
        return 'نشط';
      case 'cancelled':
        return 'ملغي';
      case 'expired':
        return 'منتهي';
      case 'collected':
        return 'مكتمل';
      default:
        return code;
    }
  }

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
                children: [
                  // [تعديل] الأرقام دي بقت من السيرفر.
                  _StatCard(
                    title: 'إجمالي الكتب',
                    value: _loading ? '...' : '$_booksCount',
                    icon: Icons.menu_book_rounded,
                    color: AppColors.primary,
                  ),
                  _StatCard(
                    title: 'الحجوزات النشطة',
                    value: _loading ? '...' : '$_activeReservations',
                    icon: Icons.bookmark_added_rounded,
                    color: AppColors.gold,
                  ),
                  // [تعديل] مفيش endpoint للمستخدمين ولا للناشرين على السيرفر،
                  // فبنعرض شرطة بدل رقم وهمي.
                  const _StatCard(
                    title: 'المستخدمون',
                    value: '—',
                    icon: Icons.people_alt_rounded,
                    color: Colors.blue,
                  ),
                  const _StatCard(
                    title: 'الناشرون',
                    value: '—',
                    icon: Icons.business_rounded,
                    color: Colors.purple,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),

          if (_error != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loadOverview,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            )
          else
            const Text(
              'المستخدمون والناشرون: مفيش endpoint ليهم على السيرفر لحد دلوقتي.',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 12,
              ),
            ),

          const SizedBox(height: 30),

          // Recent Reservations
          _RecentReservationsTable(reservations: _recentReservations),

          const SizedBox(height: 30),

          // Popular Books
          _PopularBooksSection(books: _popularBooks),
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
  // [تعديل] الليستة الثابتة اتشالت وبقت تيجي من الشاشة الأب.
  final List<Map<String, String>> reservations;

  const _RecentReservationsTable({required this.reservations});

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

          if (reservations.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'مفيش حجوزات لسه',
                style: TextStyle(color: AppColors.grey),
              ),
            )
          else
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
      case 'منتهي':
        color = AppColors.warning;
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
  // [تعديل] الكتب بقت محسوبة من الحجوزات الحقيقية اللي جاية من السيرفر.
  final List<Map<String, dynamic>> books;

  const _PopularBooksSection({required this.books});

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

          if (books.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'مفيش حجوزات كفاية نحسب منها',
                style: TextStyle(color: AppColors.grey),
              ),
            )
          else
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
                                (book['title'] ?? '').toString(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                (book['author'] ?? '').toString(),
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
                        value: (book['percentage'] as num).toDouble(),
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
