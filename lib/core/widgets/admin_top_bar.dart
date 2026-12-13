
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AdminTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onNotificationsPressed;
  final int unreadNotificationsCount;

  const AdminTopBar({
    super.key,
    required this.title,
    this.onMenuPressed,
    this.onProfilePressed,
    this.onNotificationsPressed,
    this.unreadNotificationsCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: 85,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            bottom: BorderSide(color: AppColors.border),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 650;

            return Row(
              children: [
                if (onMenuPressed != null) ...[
                  IconButton(
                    onPressed: onMenuPressed,
                    icon: const Icon(Icons.menu_rounded),
                    tooltip: 'القائمة',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                ],

                Expanded(
                  flex: 2,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                if (!isSmall)
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: AppColors.grey,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              textDirection: TextDirection.rtl,
                              decoration: InputDecoration(
                                hintText: 'ابحث هنا...',
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding:
                                EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(width: 12),

                IconButton(
                  onPressed: onNotificationsPressed ??
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('لا توجد إشعارات جديدة'),
                          ),
                        );
                      },
                  tooltip: 'الإشعارات',
                  icon: Badge.count(
                    count: unreadNotificationsCount,
                    isLabelVisible: unreadNotificationsCount > 0,
                    backgroundColor: AppColors.error,
                    textColor: AppColors.white,
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.black,
                      size: 25,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // الضغط على صورة المدير يفتح البروفايل
                Tooltip(
                  message: 'الملف الشخصي',
                  child: InkWell(
                    onTap: onProfilePressed,
                    borderRadius: BorderRadius.circular(30),
                    child: const CircleAvatar(
                      radius: 19,
                      backgroundColor: AppColors.lightGreen,
                      child: Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
