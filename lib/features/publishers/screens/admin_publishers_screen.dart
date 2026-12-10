
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminPublishersScreen extends StatefulWidget {
  const AdminPublishersScreen({super.key});

  @override
  State<AdminPublishersScreen> createState() =>
      _AdminPublishersScreenState();
}

class _AdminPublishersScreenState
    extends State<AdminPublishersScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> publishers = [
    {
      'name': 'عصير الكتب',
      'manager': 'أحمد محمود',
      'email': 'info@bookjuice.com',
      'phone': '01012345678',
      'books': 25,
      'status': 'نشط',
    },
    {
      'name': 'دار كيان',
      'manager': 'محمد علي',
      'email': 'info@kayan.com',
      'phone': '01123456789',
      'books': 18,
      'status': 'نشط',
    },
    {
      'name': 'دار الشروق',
      'manager': 'سارة حسن',
      'email': 'info@shorouk.com',
      'phone': '01234567890',
      'books': 32,
      'status': 'نشط',
    },
    {
      'name': 'دار المعرفة',
      'manager': 'محمود أحمد',
      'email': 'info@knowledge.com',
      'phone': '01512345678',
      'books': 12,
      'status': 'غير نشط',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredPublishers {
    final query = searchController.text.trim();

    if (query.isEmpty) return publishers;

    return publishers.where((publisher) {
      return publisher['name'].toString().contains(query) ||
          publisher['manager'].toString().contains(query) ||
          publisher['email'].toString().contains(query) ||
          publisher['phone'].toString().contains(query);
    }).toList();
  }

  int get activeCount =>
      publishers.where((p) => p['status'] == 'نشط').length;

  int get inactiveCount =>
      publishers.where((p) => p['status'] == 'غير نشط').length;

  void showPublisherDialog({int? index}) {
    final isEditing = index != null;
    final publisher =
    isEditing ? publishers[index] : <String, dynamic>{};

    final nameController =
    TextEditingController(text: publisher['name'] ?? '');
    final managerController =
    TextEditingController(text: publisher['manager'] ?? '');
    final emailController =
    TextEditingController(text: publisher['email'] ?? '');
    final phoneController =
    TextEditingController(text: publisher['phone'] ?? '');
    final booksController = TextEditingController(
      text: isEditing ? publisher['books'].toString() : '0',
    );

    final formKey = GlobalKey<FormState>();

    bool isActive =
    isEditing ? publisher['status'] == 'نشط' : true;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: Text(
                  isEditing
                      ? 'تعديل بيانات الناشر'
                      : 'إضافة ناشر جديد',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          buildDialogField(
                            nameController,
                            'اسم دار النشر',
                            Icons.business,
                          ),
                          buildDialogField(
                            managerController,
                            'اسم المسؤول',
                            Icons.person,
                          ),
                          buildDialogField(
                            emailController,
                            'البريد الإلكتروني',
                            Icons.email,
                            isEmail: true,
                          ),
                          buildDialogField(
                            phoneController,
                            'رقم الهاتف',
                            Icons.phone,
                          ),
                          buildDialogField(
                            booksController,
                            'عدد الكتب',
                            Icons.menu_book,
                            isNumber: true,
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('حالة الناشر'),
                            subtitle: Text(
                              isActive ? 'نشط' : 'غير نشط',
                            ),
                            value: isActive,
                            activeTrackColor: AppColors.primary,
                            onChanged: (value) {
                              setDialogState(() {
                                isActive = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      final newPublisher = <String, dynamic>{
                        'name': nameController.text.trim(),
                        'manager': managerController.text.trim(),
                        'email': emailController.text.trim(),
                        'phone': phoneController.text.trim(),
                        'books': int.parse(
                          booksController.text.trim(),
                        ),
                        'status': isActive ? 'نشط' : 'غير نشط',
                      };

                      setState(() {
                        if (isEditing) {
                          publishers[index] = newPublisher;
                        } else {
                          publishers.add(newPublisher);
                        }
                      });

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(this.context)
                          .showSnackBar(
                        SnackBar(
                          content: Text(
                            isEditing
                                ? 'تم تعديل بيانات الناشر'
                                : 'تمت إضافة الناشر بنجاح',
                            textAlign: TextAlign.center,
                          ),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    child: Text(
                      isEditing ? 'حفظ التعديلات' : 'إضافة',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      managerController.dispose();
      emailController.dispose();
      phoneController.dispose();
      booksController.dispose();
    });
  }

  Widget buildDialogField(
      TextEditingController controller,
      String label,
      IconData icon, {
        bool isNumber = false,
        bool isEmail = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.right,
        keyboardType: isNumber
            ? TextInputType.number
            : isEmail
            ? TextInputType.emailAddress
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (text.isEmpty) {
            return 'هذا الحقل مطلوب';
          }

          if (isEmail &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(text)) {
            return 'أدخل بريدًا إلكترونيًا صحيحًا';
          }

          if (isNumber) {
            final number = int.tryParse(text);

            if (number == null || number < 0) {
              return 'أدخل عددًا صحيحًا غير سالب';
            }
          }

          return null;
        },
      ),
    );
  }

  Future<void> deletePublisher(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الناشر'),
        content: const Text(
          'هل أنت متأكد من حذف دار النشر؟',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      publishers.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم حذف الناشر بنجاح',
          textAlign: TextAlign.center,
        ),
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
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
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

  Widget buildPublishersTable(
      List<Map<String, dynamic>> filtered,
      ) {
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
                ),
                dataRowMinHeight: 65,
                dataRowMaxHeight: 75,
                horizontalMargin: 20,
                columnSpacing: 28,
                columns: const [
                  DataColumn(label: Text('دار النشر')),
                  DataColumn(label: Text('المسؤول')),
                  DataColumn(label: Text('البريد الإلكتروني')),
                  DataColumn(label: Text('رقم الهاتف')),
                  DataColumn(label: Text('عدد الكتب')),
                  DataColumn(label: Text('الحالة')),
                  DataColumn(label: Text('الإجراءات')),
                ],
                rows: filtered.map((publisher) {
                  final index = publishers.indexOf(publisher);

                  return DataRow(
                    cells: [
                      DataCell(Text(publisher['name'].toString())),
                      DataCell(Text(publisher['manager'].toString())),
                      DataCell(Text(publisher['email'].toString())),
                      DataCell(Text(publisher['phone'].toString())),
                      DataCell(Text('${publisher['books']}')),
                      DataCell(buildStatus(publisher['status'])),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'تعديل',
                              onPressed: () =>
                                  showPublisherDialog(index: index),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'حذف',
                              onPressed: () => deletePublisher(index),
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

          final filtered = filteredPublishers;

          return Container(
            color: AppColors.background,
            padding: EdgeInsets.all(width < 600 ? 14 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flex(
                  direction: width < 650
                      ? Axis.vertical
                      : Axis.horizontal,
                  crossAxisAlignment: width < 650
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إدارة الناشرين',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'إدارة دور النشر وبيانات التواصل',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (width < 650)
                      const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => showPublisherDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة ناشر'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: columns == 1
                      ? 4.2
                      : columns == 2
                      ? 2.5
                      : 2.2,
                  children: [
                    buildStatCard(
                      'إجمالي الناشرين',
                      publishers.length,
                      Icons.business,
                      Colors.blue,
                    ),
                    buildStatCard(
                      'ناشرون نشطون',
                      activeCount,
                      Icons.check_circle_outline,
                      Colors.green,
                    ),
                    buildStatCard(
                      'ناشرون غير نشطين',
                      inactiveCount,
                      Icons.pause_circle_outline,
                      Colors.orange,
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
                    hintText: 'ابحث باسم دار النشر أو المسؤول...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.white,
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
                        'لا توجد نتائج مطابقة للبحث',
                        style: TextStyle(
                          color: AppColors.grey,
                        ),
                      ),
                    )
                        : buildPublishersTable(filtered),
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
