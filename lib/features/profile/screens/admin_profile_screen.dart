
import 'package:flutter/material.dart';

import '../../../core/network/auth_service.dart';
import '../../../core/theme/app_colors.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() =>
      _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // [تعديل] الاسم والإيميل بقوا من بيانات الأدمن اللي راجعة من السيرفر
  // (/api/auth/me وقت الدخول) بدل نص مكتوب في الكود.
  // لو مش موجودين (مثلاً السيرفر مردّش بيانات) بنرجع للقيمة القديمة.
  static String get _adminName =>
      AuthService.instance.admin?.name ?? 'مدير النظام';

  static String get _adminEmail =>
      AuthService.instance.admin?.email ?? 'admin@daleel.app';

  final nameController = TextEditingController(text: _adminName);

  final emailController = TextEditingController(text: _adminEmail);

  final phoneController = TextEditingController(text: '01000000000');

  bool isEditing = false;

  // القيم المحفوظة، بنرجعلها لما المستخدم يلغي التعديل
  String savedName = _adminName;
  String savedEmail = _adminEmail;
  String savedPhone = '01000000000';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      savedName = nameController.text;
      savedEmail = emailController.text;
      savedPhone = phoneController.text;
      isEditing = false;
    });

    // [تعديل] السيرفر مفيهوش endpoint لتعديل بيانات الأدمن،
    // فالرسالة بقت تقول إن الحفظ على الشاشة بس.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('اتحفظ على الشاشة بس — السيرفر مفيهوش endpoint للتعديل'),
      ),
    );
  }



  Future<void> _changePassword() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return const AdminChangePasswordDialog();
      },
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم قبول طلب تغيير كلمة المرور تجريبيًا بنجاح',
          ),
        ),
      );
    }
  }


  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: !isEditing,
      keyboardType: keyboardType,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'هذا الحقل مطلوب';
        }

        if (label == 'البريد الإلكتروني' &&
            !value.contains('@')) {
          return 'أدخلي بريدًا إلكترونيًا صحيحًا';
        }

        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: isEditing
            ? AppColors.white
            : AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 650;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isSmall ? 14 : 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 950,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الملف الشخصي',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'إدارة بيانات حساب مدير النظام',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // بطاقة بيانات المدير
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 43,
                            backgroundColor: AppColors.lightGreen,
                            child: const Icon(
                              Icons.person_rounded,
                              color: AppColors.primary,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            nameController.text,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'مدير النظام',
                            style: TextStyle(
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // بيانات الحساب
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isSmall ? 16 : 24),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'البيانات الشخصية',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.black,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      if (isEditing) {
                                        // إلغاء التعديل: رجّع القيم المحفوظة
                                        nameController.text = savedName;
                                        emailController.text = savedEmail;
                                        phoneController.text = savedPhone;
                                      } else {
                                        savedName = nameController.text;
                                        savedEmail = emailController.text;
                                        savedPhone = phoneController.text;
                                      }

                                      isEditing = !isEditing;
                                    });
                                  },
                                  icon: Icon(
                                    isEditing
                                        ? Icons.close
                                        : Icons.edit_rounded,
                                  ),
                                  label: Text(
                                    isEditing
                                        ? 'إلغاء التعديل'
                                        : 'تعديل',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            _buildField(
                              label: 'الاسم',
                              controller: nameController,
                              icon: Icons.person_outline,
                            ),
                            const SizedBox(height: 18),

                            _buildField(
                              label: 'البريد الإلكتروني',
                              controller: emailController,
                              icon: Icons.email_outlined,
                              keyboardType:
                              TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 18),

                            _buildField(
                              label: 'رقم الهاتف',
                              controller: phoneController,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),

                            if (isEditing) ...[
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _saveProfile,
                                  icon: const Icon(
                                    Icons.save_rounded,
                                  ),
                                  label: const Text('حفظ التعديلات'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    AppColors.primary,
                                    foregroundColor:
                                    AppColors.white,
                                    padding:
                                    const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // الأمان وكلمة المرور
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الأمان',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),

                        Material(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.lightGreen,
                              child: Icon(
                                Icons.lock_outline,
                                color: AppColors.primary,
                              ),
                            ),
                            title: const Text(
                              'كلمة المرور',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: const Text(
                              'تغيير كلمة المرور الخاصة بالحساب',
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                            ),
                            onTap: _changePassword,
                          ),
                        ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class AdminChangePasswordDialog extends StatefulWidget {
  const AdminChangePasswordDialog({super.key});

  @override
  State<AdminChangePasswordDialog> createState() =>
      _AdminChangePasswordDialogState();
}

class _AdminChangePasswordDialogState
    extends State<AdminChangePasswordDialog> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  String? errorMessage;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _savePassword() {
    setState(() {
      errorMessage = null;
    });

    if (currentController.text.trim().isEmpty ||
        newController.text.isEmpty ||
        confirmController.text.isEmpty) {
      setState(() {
        errorMessage = 'من فضلك املئي جميع الحقول';
      });
      return;
    }

    if (newController.text.length < 8) {
      setState(() {
        errorMessage =
        'كلمة المرور الجديدة يجب ألا تقل عن 8 أحرف';
      });
      return;
    }

    if (newController.text != confirmController.text) {
      setState(() {
        errorMessage = 'كلمتا المرور غير متطابقتين';
      });
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentController,
                obscureText: obscureCurrent,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور الحالية',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureCurrent = !obscureCurrent;
                      });
                    },
                    icon: Icon(
                      obscureCurrent
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: newController,
                obscureText: obscureNew,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور الجديدة',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureNew = !obscureNew;
                      });
                    },
                    icon: Icon(
                      obscureNew
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: confirmController,
                obscureText: obscureConfirm,
                decoration: InputDecoration(
                  labelText: 'تأكيد كلمة المرور الجديدة',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirm = !obscureConfirm;
                      });
                    },
                    icon: Icon(
                      obscureConfirm
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 15),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _savePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
