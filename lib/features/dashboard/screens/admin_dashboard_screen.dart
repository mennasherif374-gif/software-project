
import 'package:flutter/material.dart';

import '../../../core/network/auth_service.dart';
import '../../../core/network/realtime_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/admin_sidebar.dart';
import '../../../core/widgets/admin_top_bar.dart';

import '../../auth/screens/admin_login_screen.dart';
import '../../auth/screens/auth_session.dart';
import '../../profile/screens/admin_profile_screen.dart';

import 'admin_overview_screen.dart';
import '../../books/screens/admin_books_screen.dart';
import '../../reservations/screens/admin_reservations_screen.dart';
import '../../publishers/screens/admin_publishers_screen.dart';
import '../../users/screens/admin_users_screen.dart';
import '../../reports/screens/admin_reports_screen.dart';
import '../../notifications/data/notifications_store.dart';
import '../../notifications/screens/admin_notifications_screen.dart';
import '../../settings/screens/admin_settings_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  static const int notificationsIndex = 6;

  int selectedIndex = 0;
  bool showProfile = false;

  final NotificationsStore notificationsStore = NotificationsStore.instance;

  final List<String> pageTitles = const [
    'الرئيسية',
    'إدارة الكتب',
    'الحجوزات',
    'الناشرون',
    'المستخدمون',
    'التقارير',
    'الإشعارات',
    'الإعدادات',
  ];

  @override
  void initState() {
    super.initState();

    notificationsStore.addListener(_onNotificationsChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (!AuthSession.isLoggedIn) {
        _logout();
      }
    });
  }

  @override
  void dispose() {
    notificationsStore.removeListener(_onNotificationsChanged);
    super.dispose();
  }

  void _onNotificationsChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _openNotifications() {
    setState(() {
      selectedIndex = notificationsIndex;
      showProfile = false;
    });
  }

  void _logout() {
    AuthSession.isLoggedIn = false;
    // نقفل قناة الـ WebSocket ونمسح التوكن المحفوظ من الجهاز.
    RealtimeService.instance.disconnect();
    AuthService.instance.logout();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const AdminLoginScreen(),
      ),
          (route) => false,
    );
  }

  void _openProfile() {
    setState(() {
      showProfile = true;
    });
  }

  Widget _buildSidebar({required bool isDrawer}) {
    return AdminSidebar(
      selectedIndex: selectedIndex,

      onItemSelected: (index) {
        setState(() {
          selectedIndex = index;
          showProfile = false;
        });

        if (isDrawer) {
          Navigator.of(context).pop();
        }
      },

      onProfilePressed: () {
        _openProfile();

        if (isDrawer) {
          Navigator.of(context).pop();
        }
      },

      onLogoutPressed: _logout,
    );
  }

  Widget _buildPageContent() {
    if (showProfile) {
      return const AdminProfileScreen();
    }

    switch (selectedIndex) {
      case 0:
        return const AdminOverviewScreen();

      case 1:
        return const AdminBooksScreen();

      case 2:
        return const AdminReservationsScreen();

      case 3:
        return const AdminPublishersScreen();

      case 4:
        return const AdminUsersScreen();

      case 5:
        return const AdminReportsScreen();

      case 6:
        return const AdminNotificationsScreen();

      case 7:
        return const AdminSettingsScreen();

      default:
        return const Center(
          child: Text('الصفحة غير موجودة'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideScreen =
            constraints.maxWidth >= 850;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,

            drawer: isWideScreen
                ? null
                : Drawer(
              width: 270,
              child: SafeArea(
                child: _buildSidebar(isDrawer: true),
              ),
            ),

            body: Row(
              children: [
                if (isWideScreen)
                  _buildSidebar(isDrawer: false),

                Expanded(
                  child: Column(
                    children: [
                      Builder(
                        builder: (scaffoldContext) {
                          return AdminTopBar(
                            title: showProfile
                                ? 'الملف الشخصي'
                                : pageTitles[selectedIndex],

                            onMenuPressed: isWideScreen
                                ? null
                                : () {
                              Scaffold.of(scaffoldContext)
                                  .openDrawer();
                            },

                            onProfilePressed: _openProfile,

                            onNotificationsPressed: _openNotifications,

                            unreadNotificationsCount:
                                notificationsStore.unreadCount,
                          );
                        },
                      ),

                      Expanded(
                        child: _buildPageContent(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
