
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final TextEditingController appNameController =
  TextEditingController(text: 'دليل');

  final TextEditingController fairNameController =
  TextEditingController(text: 'معرض الكتاب');

  final TextEditingController fairLocationController =
  TextEditingController(text: 'القاهرة - مصر');

  final TextEditingController reservationHoursController =
  TextEditingController(text: '3');

  bool reservationNotifications = true;
  bool newUserNotifications = true;
  bool emailNotifications = false;
  bool reservationsEnabled = true;

  @override
  void dispose() {
    appNameController.dispose();
    fairNameController.dispose();
    fairLocationController.dispose();
    reservationHoursController.dispose();
    super.dispose();
  }

  void saveSettings() {
    final appName = appNameController.text.trim();
    final fairName = fairNameController.text.trim();
    final fairLocation = fairLocationController.text.trim();

    final hours = int.tryParse(
      reservationHoursController.text.trim(),
    );

    if (appName.isEmpty ||
        fairName.isEmpty ||
        fairLocation.isEmpty ||
        hours == null ||
        hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك راجعي البيانات المدخلة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ التعديلات محليًا بنجاح'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.lightGreen,
                child: Icon(
                  icon,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
          filled: true,
          fillColor: AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: AppColors.primary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.grey,
          ),
        ),
        value: value,
        activeTrackColor: AppColors.primary,
        onChanged: onChanged,
      ),
    );
  }

  Widget buildSaveButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: ElevatedButton.icon(
        onPressed: saveSettings,
        icon: const Icon(Icons.save_rounded),
        label: const Text('حفظ الإعدادات'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 26,
            vertical: 17,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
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
            final horizontalPadding =
            constraints.maxWidth < 600 ? 12.0 : 24.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الإعدادات',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'إدارة إعدادات تطبيق دليل والمعرض',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // إعدادات التطبيق
                      buildSection(
                        title: 'إعدادات التطبيق',
                        subtitle: 'البيانات الأساسية للتطبيق',
                        icon: Icons.phone_android_rounded,
                        children: [
                          buildTextField(
                            label: 'اسم التطبيق',
                            controller: appNameController,
                            icon: Icons.apps_rounded,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // بيانات المعرض
                      buildSection(
                        title: 'بيانات المعرض',
                        subtitle: 'معلومات معرض الكتاب',
                        icon: Icons.location_on_outlined,
                        children: [
                          buildTextField(
                            label: 'اسم المعرض',
                            controller: fairNameController,
                            icon: Icons.event,
                          ),
                          buildTextField(
                            label: 'موقع المعرض',
                            controller: fairLocationController,
                            icon: Icons.place_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // إعدادات الحجوزات
                      buildSection(
                        title: 'إعدادات الحجوزات',
                        subtitle: 'التحكم في نظام حجز الكتب',
                        icon: Icons.bookmark_added_outlined,
                        children: [
                          buildTextField(
                            label: 'مدة الحجز بالساعات',
                            controller: reservationHoursController,
                            icon: Icons.timer_outlined,
                            keyboardType: TextInputType.number,
                          ),
                          const Divider(height: 10),
                          buildSwitch(
                            title: 'تفعيل الحجوزات',
                            subtitle:
                            'السماح للمستخدمين بحجز الكتب',
                            value: reservationsEnabled,
                            onChanged: (value) {
                              setState(() {
                                reservationsEnabled = value;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // إعدادات الإشعارات
                      buildSection(
                        title: 'الإشعارات',
                        subtitle:
                        'التحكم في إشعارات لوحة الإدارة',
                        icon: Icons.notifications_none_rounded,
                        children: [
                          buildSwitch(
                            title: 'إشعارات الحجوزات',
                            subtitle:
                            'التنبيه عند إنشاء حجز جديد',
                            value: reservationNotifications,
                            onChanged: (value) {
                              setState(() {
                                reservationNotifications = value;
                              });
                            },
                          ),
                          const Divider(),
                          buildSwitch(
                            title: 'إشعارات المستخدمين',
                            subtitle:
                            'التنبيه عند تسجيل مستخدم جديد',
                            value: newUserNotifications,
                            onChanged: (value) {
                              setState(() {
                                newUserNotifications = value;
                              });
                            },
                          ),
                          const Divider(),
                          buildSwitch(
                            title: 'إشعارات البريد الإلكتروني',
                            subtitle:
                            'تفعيل التنبيهات عبر البريد الإلكتروني',
                            value: emailNotifications,
                            onChanged: (value) {
                              setState(() {
                                emailNotifications = value;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      buildSaveButton(),

                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'الإعدادات الحالية تجريبية ومحفوظة داخل واجهة التطبيق فقط. سيتم ربطها بقاعدة البيانات عند تجهيز API.',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
