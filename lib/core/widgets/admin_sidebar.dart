
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onLogoutPressed;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.onProfilePressed,
    this.onLogoutPressed,
  });

  final List<Map<String, dynamic>> menuItems = const [
    {'title': 'الرئيسية', 'icon': Icons.dashboard_rounded},
    {'title': 'إدارة الكتب', 'icon': Icons.menu_book_rounded},
    {'title': 'الحجوزات', 'icon': Icons.bookmark_added_rounded},
    {'title': 'الناشرون', 'icon': Icons.business_rounded},
    {'title': 'المستخدمون', 'icon': Icons.people_alt_rounded},
    {'title': 'التقارير', 'icon': Icons.bar_chart_rounded},
    {'title': 'الإشعارات', 'icon': Icons.notifications_rounded},
    {'title': 'الإعدادات', 'icon': Icons.settings_rounded},
  ];

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسجيل الخروج'),
            content: const Text(
              'هل أنت متأكد من تسجيل الخروج؟',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      if (onLogoutPressed != null) {
        onLogoutPressed!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'سيتم تفعيل تسجيل الخروج بعد ربط نظام الحسابات',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: 250,
        color: const Color(0xFF36745B),
        child: Column(
          children: [
            const SizedBox(height: 35),

            Image.asset(
              'assets/images/logo/logo.png',
              width: 75,
              height: 75,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 12),

            const Text(
              'دليل',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Text(
              'لوحة تحكم الإدارة',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 40),

            Expanded(
              child: ListView.builder(
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  final isSelected = selectedIndex == index;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => onItemSelected(index),
                        hoverColor:
                        Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.white.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item['icon'],
                                color: isSelected
                                    ? AppColors.gold
                                    : AppColors.white,
                                size: 21,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                item['title'],
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(color: Colors.white24),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // بيانات المدير تفتح صفحة البروفايل
                  Expanded(
                    child: InkWell(
                      onTap: onProfilePressed,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.gold,
                              child: Icon(
                                Icons.person,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'مدير النظام',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'الملف الشخصي',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.white,
                    ),
                    tooltip: 'تسجيل الخروج',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
