
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> users = [
    {
      'name': 'أحمد محمد',
      'email': 'ahmed@gmail.com',
      'phone': '01012345678',
      'date': '01/12/2026',
      'status': 'نشط',
    },
    {
      'name': 'سارة علي',
      'email': 'sara@gmail.com',
      'phone': '01123456789',
      'date': '02/12/2026',
      'status': 'نشط',
    },
    {
      'name': 'محمود حسن',
      'email': 'mahmoud@gmail.com',
      'phone': '01234567890',
      'date': '03/12/2026',
      'status': 'موقوف',
    },
    {
      'name': 'نور أحمد',
      'email': 'nour@gmail.com',
      'phone': '01512345678',
      'date': '05/12/2026',
      'status': 'نشط',
    },
    {
      'name': 'منى إبراهيم',
      'email': 'mona@gmail.com',
      'phone': '01098765432',
      'date': '07/12/2026',
      'status': 'نشط',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get filteredUsers {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) return users;

    return users.where((user) {
      return user['name']!.toLowerCase().contains(query) ||
          user['email']!.toLowerCase().contains(query) ||
          user['phone']!.contains(query);
    }).toList();
  }

  int get activeCount =>
      users.where((user) => user['status'] == 'نشط').length;

  int get blockedCount =>
      users.where((user) => user['status'] == 'موقوف').length;

  Future<void> toggleUserStatus(int index) async {
    if (index < 0 || index >= users.length) return;

    final user = users[index];
    final isActive = user['status'] == 'نشط';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isActive ? 'إيقاف الحساب' : 'تفعيل الحساب'),
        content: Text(
          isActive
              ? 'هل تريد إيقاف حساب ${user['name']}؟'
              : 'هل تريد إعادة تفعيل حساب ${user['name']}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
              isActive ? Colors.orange : AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isActive ? 'إيقاف' : 'تفعيل'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      users[index]['status'] = isActive ? 'موقوف' : 'نشط';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isActive ? 'تم إيقاف الحساب بنجاح' : 'تم تفعيل الحساب بنجاح',
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> deleteUser(int index) async {
    if (index < 0 || index >= users.length) return;

    final userName = users[index]['name']!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المستخدم'),
        content: Text('هل أنت متأكد من حذف $userName؟'),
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
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      users.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حذف المستخدم بنجاح'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Container(
      width: width,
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
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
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
    final isActive = status == 'نشط';
    final color = isActive ? Colors.green : Colors.orange;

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

  Widget buildUsersTable(
      List<Map<String, String>> filtered,
      double availableWidth,
      ) {
    if (filtered.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 45,
                color: AppColors.grey,
              ),
              SizedBox(height: 12),
              Text(
                'لا توجد نتائج مطابقة للبحث',
                style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: availableWidth,
              ),
              child: DataTable(
                headingRowColor:
                WidgetStateProperty.all(AppColors.lightGreen),
                headingTextStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                dataTextStyle: const TextStyle(
                  color: AppColors.black,
                  fontSize: 13,
                ),
                dataRowMinHeight: 65,
                dataRowMaxHeight: 75,
                headingRowHeight: 58,
                horizontalMargin: 20,
                columnSpacing: 28,
                columns: const [
                  DataColumn(label: Text('اسم المستخدم')),
                  DataColumn(label: Text('البريد الإلكتروني')),
                  DataColumn(label: Text('رقم الهاتف')),
                  DataColumn(label: Text('تاريخ التسجيل')),
                  DataColumn(label: Text('الحالة')),
                  DataColumn(label: Text('الإجراءات')),
                ],
                rows: filtered.map((user) {
                  final index = users.indexOf(user);
                  final isActive = user['status'] == 'نشط';

                  return DataRow(
                    cells: [
                      DataCell(Text(user['name']!)),
                      DataCell(Text(user['email']!)),
                      DataCell(Text(user['phone']!)),
                      DataCell(Text(user['date']!)),
                      DataCell(buildStatus(user['status']!)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: isActive
                                  ? 'إيقاف الحساب'
                                  : 'تفعيل الحساب',
                              onPressed: () => toggleUserStatus(index),
                              icon: Icon(
                                isActive
                                    ? Icons.block_outlined
                                    : Icons.check_circle_outline,
                                color: isActive
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                            ),
                            IconButton(
                              tooltip: 'حذف المستخدم',
                              onPressed: () => deleteUser(index),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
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
    final filtered = filteredUsers;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final horizontalPadding = screenWidth < 600 ? 12.0 : 24.0;
          final spacing = 14.0;

          final columns = screenWidth >= 1000
              ? 3
              : screenWidth >= 550
              ? 2
              : 1;

          final cardWidth = (screenWidth -
              (horizontalPadding * 2) -
              (spacing * (columns - 1))) /
              columns;

          return Container(
            color: AppColors.background,
            padding: EdgeInsets.all(horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إدارة المستخدمين',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'عرض ومتابعة حسابات مستخدمي تطبيق دليل',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 24),

                Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    buildStatCard(
                      title: 'إجمالي المستخدمين',
                      count: users.length,
                      icon: Icons.people_alt_outlined,
                      color: Colors.blue,
                      width: cardWidth,
                    ),
                    buildStatCard(
                      title: 'الحسابات النشطة',
                      count: activeCount,
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      width: cardWidth,
                    ),
                    buildStatCard(
                      title: 'الحسابات الموقوفة',
                      count: blockedCount,
                      icon: Icons.block_outlined,
                      color: Colors.orange,
                      width: cardWidth,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم المستخدم أو البريد أو الهاتف...',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    )
                        : null,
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
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: buildUsersTable(filtered, screenWidth -
                          (horizontalPadding * 2)),
                    ),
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
