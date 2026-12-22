
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/auth_service.dart';
import '../../../core/network/realtime_service.dart';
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

  /// [تعديل] الليستة كانت ٤ صفوف ثابتة. بقت فاضية وبتتملي من
  /// GET /api/reservations، وبنحول شكل السيرفر لنفس شكل الخريطة
  /// اللي الواجهة كانت بترسمه، عشان التصميم ما يتغيرش.
  final List<Map<String, String>> reservations = [];

  bool _loading = true;
  String? _error;

  StreamSubscription<Map<String, dynamic>>? _realtimeSub;

  @override
  void initState() {
    super.initState();

    // [تعديل] أول ما الشاشة تفتح بنجيب الحجوزات من السيرفر.
    _loadReservations();

    // [تعديل] أي حجز جديد أو إلغاء من أي جهاز تاني بيوصل هنا،
    // فبنعيد التحميل بدل ما نستنى المستخدم يعمل Refresh.
    _realtimeSub = RealtimeService.instance.reservationEvents.listen((_) {
      if (mounted) _loadReservations(silent: true);
    });
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    searchController.dispose();
    super.dispose();
  }

  /// [إضافة] جلب الحجوزات من السيرفر.
  /// silent: true معناها تحديث في الخلفية من غير ما الشاشة ترجع spinner.
  Future<void> _loadReservations({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final json = await AuthService.instance.api.get('/api/reservations');
      final list = (json['reservations'] as List?) ?? <dynamic>[];
      final mapped = list.whereType<Map>().map(_reservationFromServer).toList();

      if (!mounted) return;
      setState(() {
        reservations
          ..clear()
          ..addAll(mapped);
        _loading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  /// [إضافة] تحويل حجز السيرفر لشكل الخريطة اللي الجدول بيفهمه.
  /// statusCode بنحتفظ بيه عشان نعرف نسمح بالإلغاء ولا لأ.
  Map<String, String> _reservationFromServer(Map<dynamic, dynamic> raw) {
    final createdAt =
        DateTime.tryParse((raw['createdAt'] ?? '').toString())?.toLocal();
    final statusCode = (raw['status'] ?? '').toString();

    return <String, String>{
      'id': (raw['id'] ?? '').toString(),
      'user': (raw['userName'] ?? '').toString(),
      'book': (raw['bookTitle'] ?? '').toString(),
      'date': _formatDate(createdAt),
      'time': _formatTime(createdAt),
      'status': _statusLabel(statusCode),
      'statusCode': statusCode,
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
        return 'تم الاستلام';
      default:
        return code;
    }
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '—';
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }

  String _formatTime(DateTime? value) {
    if (value == null) return '—';
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final period = value.hour < 12 ? 'ص' : 'م';
    final minute = value.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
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

  /// [تعديل] الإلغاء بقى بيضرب السيرفر
  /// (PATCH /api/reservations/:id/cancel) وبيرجّع النسخة للمخزون.
  /// قبل كده كان بيغيّر كلمة "ملغي" في الليستة وبس.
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

    final id = reservations[index]['id']!;

    try {
      final json =
          await AuthService.instance.api.patch('/api/reservations/$id/cancel');
      final raw = json['reservation'];

      if (!mounted) return;

      if (raw is Map) {
        final updated = _reservationFromServer(raw);
        setState(() {
          final position = reservations.indexWhere((r) => r['id'] == id);
          if (position != -1) reservations[position] = updated;
        });
      } else {
        // لو السيرفر مردّش الحجز، نجيب الليستة كلها تاني.
        await _loadReservations(silent: true);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم إلغاء الحجز بنجاح',
            textAlign: TextAlign.center,
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    } on ApiException catch (e) {
      // [إضافة] رسالة السيرفر العربي بتتعرض زي ما هي (مثلاً الحجز مش نشط).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message, textAlign: TextAlign.center),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                        // [تعديل] زرار الإلغاء بيظهر للحجز النشط بس،
                        // والقرار مبني على statusCode اللي جاي من السيرفر.
                        reservation['statusCode'] == 'active'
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

  /// [إضافة] حالات الشاشة: تحميل، خطأ، فاضي، أو الجدول.
  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.grey,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _loadReservations,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = filteredReservations;

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          reservations.isEmpty
              ? 'مفيش حجوزات على السيرفر لحد دلوقتي'
              : 'لا توجد حجوزات مطابقة للبحث',
          style: const TextStyle(color: AppColors.grey),
        ),
      );
    }

    return buildReservationsTable(filtered);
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
                    child: _buildBody(),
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
