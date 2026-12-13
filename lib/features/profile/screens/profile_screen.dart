import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/data/app_user.dart';
import '../../auth/data/auth_store.dart';
import '../../auth/screens/login_screen.dart';
import '../../books/data/reservation_store.dart';
import '../../notifications/data/notifications_store.dart';
import '../../notifications/screens/notifications_screen.dart';
import 'about_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'terms_privacy_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        AuthStore.instance,
        NotificationsStore.instance,
      ]),
      builder: (BuildContext context, Widget? child) {
        final AppUser? user = AuthStore.instance.currentUser;
        final int unread = NotificationsStore.instance.unreadCount;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('حسابي')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.lightGreen,
                        child: Text(
                          user?.initials ?? '؟',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.name ?? 'زائر',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        user?.email ?? 'غير مسجل الدخول',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: user == null
                              ? null
                              : () => _push(
                                    context,
                                    const EditProfileScreen(),
                                  ),
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('تعديل الملف الشخصي'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الإعدادات',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _menuItem(
                  context,
                  icon: Icons.notifications_none_rounded,
                  title: 'الإشعارات',
                  trailing: unread > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$unread',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        )
                      : null,
                  onTap: () => _push(context, const NotificationsScreen()),
                ),
                _menuItem(
                  context,
                  icon: Icons.help_outline_rounded,
                  title: 'المساعدة والأسئلة الشائعة',
                  onTap: () => _push(context, const HelpScreen()),
                ),
                _menuItem(
                  context,
                  icon: Icons.info_outline_rounded,
                  title: 'عن التطبيق',
                  onTap: () => _push(context, const AboutScreen()),
                ),
                _menuItem(
                  context,
                  icon: Icons.privacy_tip_outlined,
                  title: 'الشروط والخصوصية',
                  onTap: () => _push(context, const TermsPrivacyScreen()),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: user == null
                        ? null
                        : () => _confirmSignOut(context),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('تسجيل الخروج'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.softRed),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'دليل - الإصدار 1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ListTile(
              onTap: onTap,
              leading: Icon(icon, color: AppColors.primary),
              title: Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (trailing != null) ...<Widget>[
                    trailing,
                    const SizedBox(width: 8),
                  ],
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text(
          'ستحتاج إلى تسجيل الدخول مرة أخرى لعرض حجوزاتك. الحجوزات نفسها محفوظة.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('تراجع'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await AuthStore.instance.signOut();
    await ReservationStore.instance.loadFor(null);

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const LoginScreen(),
      ),
      (Route<dynamic> route) => false,
    );
  }
}
