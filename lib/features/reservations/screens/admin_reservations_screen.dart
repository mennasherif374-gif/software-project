
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminReservationsScreen extends StatefulWidget {
  const AdminReservationsScreen({super.key});

  @override
  State<AdminReservationsScreen> createState() =>
      _AdminReservationsScreenState();
}

class _AdminReservationsScreenState
    extends State<AdminReservationsScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> reservations = [
    {
      'id': 'RES-001',
      'user': 'أحمد محمد',
      'book': 'أرض زيكولا',
      'date': '10/12/2026',
      'time': '10:30 ص',
      'status': 'نشط',
    },
    {
      'id': 'RES-002',
      'user': 'سارة علي',
      'book': 'في قلبي أنثى عبرية',
      'date': '10/12/2026',
      'time': '11:00 ص',
      'status': 'نشط',
    },
    {
      'id': 'RES-003',
      'user': 'محمود حسن',
      'book': '1984',
      'date': '09/12/2026',
      'time': '02:15 م',
      'status': 'منتهي',
    },
    {
      'id': 'RES-004',
      'user': 'نور أحمد',
      'book': 'أرض زيكولا',
      'date': '08/12/2026',
      'time': '01:00 م',
      'status': 'ملغي',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get filteredReservations {
    final query = searchController.text.trim();

    if (query.isEmpty) return reservations;

    return reservations.where((reservation) {
      return reservation['user']!.contains(query) ||
          reservation['book']!.contains(query) ||
          reservation['id']!.contains(query);
    }).toList();
  }

  int get activeCount =>
      reservations.where((r) => r['status'] == 'نشط').length;

  int get expiredCount =>
      reservations.where((r) => r['status'] == 'منتهي').length;

  int get cancelledCount =>
      reservations.where((r) => r['status'] == 'ملغي').length;

  Color getStatusColor(String status) {
    switch (status) {
      case 'نشط':
        return Colors.green;
      case 'منتهي':
        return Colors.orange;
      case 'ملغي':
        return Colors.red;
      default:
        return AppColors.grey;
    }
  }

  Future<void> cancelReservation(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إلغاء الحجز'),
        content: const Text('هل أنت متأكد من إلغاء هذا الحجز؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('إلغاء الحجز'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      reservations[index]['status'] = 'ملغي';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم إلغاء الحجز بنجاح',
          textAlign: TextAlign.center,
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget buildStatCard(
      String title,
      int count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$count',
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

  Widget buildStatus(String status) {
    final color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget buildReservationsTable(List<Map<String, String>> filtered) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
              ),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AppColors.lightGreen,
                ),
                headingTextStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                dataRowMinHeight: 65,
                dataRowMaxHeight: 75,
                horizontalMargin: 20,
                columnSpacing: 28,
                columns: const [
                  DataColumn(label: Text('رقم الحجز')),
                  DataColumn(label: Text('المستخدم')),
                  DataColumn(label: Text('الكتاب')),
                  DataColumn(label: Text('التاريخ')),
                  DataColumn(label: Text('الوقت')),
                  DataColumn(label: Text('الحالة')),
                  DataColumn(label: Text('الإجراء')),
                ],
                rows: filtered.map((reservation) {
                  final originalIndex = reservations.indexOf(reservation);
                  final status = reservation['status']!;

                  return DataRow(
                    cells: [
                      DataCell(Text(reservation['id']!)),
                      DataCell(Text(reservation['user']!)),
                      DataCell(Text(reservation['book']!)),
                      DataCell(Text(reservation['date']!)),
                      DataCell(Text(reservation['time']!)),
                      DataCell(buildStatus(status)),
                      DataCell(
                        status == 'نشط'
                            ? IconButton(
                          tooltip: 'إلغاء الحجز',
                          onPressed: () =>
                              cancelReservation(originalIndex),
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.red,
                          ),
                        )
                            : const Text(
                          '—',
                          style: TextStyle(
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final columns = width >= 1000
              ? 3
              : width >= 600
              ? 2
              : 1;

          final filtered = filteredReservations;

          return Container(
            color: AppColors.background,
            padding: EdgeInsets.all(width < 600 ? 14 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إدارة الحجوزات',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'متابعة حجوزات الكتب وحالاتها',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: columns == 2 ? 2.5 : 2.2,
                    mainAxisExtent: columns == 1 ? 96 : null,
                  ),
                  children: [
                    buildStatCard(
                      'الحجوزات النشطة',
                      activeCount,
                      Icons.bookmark_added_rounded,
                      Colors.green,
                    ),
                    buildStatCard(
                      'الحجوزات المنتهية',
                      expiredCount,
                      Icons.timer_off_rounded,
                      Colors.orange,
                    ),
                    buildStatCard(
                      'الحجوزات الملغية',
                      cancelledCount,
                      Icons.cancel_outlined,
                      Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: searchController,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText:
                    'ابحث باسم المستخدم أو الكتاب أو رقم الحجز...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: filtered.isEmpty
                        ? const Center(
                      child: Text(
                        'لا توجد حجوزات مطابقة للبحث',
                        style: TextStyle(
                          color: AppColors.grey,
                        ),
                      ),
                    )
                        : buildReservationsTable(filtered),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
