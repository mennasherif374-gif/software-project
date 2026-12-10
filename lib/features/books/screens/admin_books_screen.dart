
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> books = [
    {
      'title': 'أرض زيكولا',
      'author': 'عمرو عبد الحميد',
      'publisher': 'عصير الكتب',
      'category': 'روايات',
      'price': 150,
      'available': true,
    },
    {
      'title': 'في قلبي أنثى عبرية',
      'author': 'خولة حمدي',
      'publisher': 'كيان',
      'category': 'روايات',
      'price': 100,
      'available': true,
    },
    {
      'title': '1984',
      'author': 'جورج أورويل',
      'publisher': 'غير محدد',
      'category': 'روايات',
      'price': 120,
      'available': false,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredBooks {
    final query = searchController.text.trim();

    if (query.isEmpty) return books;

    return books.where((book) {
      return book['title'].toString().contains(query) ||
          book['author'].toString().contains(query) ||
          book['publisher'].toString().contains(query);
    }).toList();
  }

  void showBookDialog({int? index}) {
    final isEditing = index != null;
    final book = isEditing ? books[index] : null;

    final titleController =
    TextEditingController(text: book?['title'] ?? '');
    final authorController =
    TextEditingController(text: book?['author'] ?? '');
    final publisherController =
    TextEditingController(text: book?['publisher'] ?? '');
    final categoryController =
    TextEditingController(text: book?['category'] ?? '');
    final priceController =
    TextEditingController(text: book?['price']?.toString() ?? '');

    bool available = book?['available'] ?? true;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'تعديل بيانات الكتاب' : 'إضافة كتاب جديد',
                textAlign: TextAlign.right,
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
                        _buildInput(titleController, 'اسم الكتاب'),
                        _buildInput(authorController, 'اسم المؤلف'),
                        _buildInput(publisherController, 'دار النشر'),
                        _buildInput(categoryController, 'التصنيف'),
                        _buildInput(
                          priceController,
                          'السعر بالجنيه',
                          isNumber: true,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<bool>(
                          value: available,
                          decoration: const InputDecoration(
                            labelText: 'حالة الكتاب',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: true,
                              child: Text('متاح'),
                            ),
                            DropdownMenuItem(
                              value: false,
                              child: Text('غير متاح'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                available = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;

                    final newBook = {
                      'title': titleController.text.trim(),
                      'author': authorController.text.trim(),
                      'publisher': publisherController.text.trim(),
                      'category': categoryController.text.trim(),
                      'price': int.parse(priceController.text.trim()),
                      'available': available,
                    };

                    setState(() {
                      if (isEditing) {
                        books[index] = newBook;
                      } else {
                        books.add(newBook);
                      }
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEditing
                              ? 'تم تعديل بيانات الكتاب'
                              : 'تمت إضافة الكتاب بنجاح',
                          textAlign: TextAlign.center,
                        ),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      titleController.dispose();
      authorController.dispose();
      publisherController.dispose();
      categoryController.dispose();
      priceController.dispose();
    });
  }

  Widget _buildInput(
      TextEditingController controller,
      String label, {
        bool isNumber = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.right,
        keyboardType:
        isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'هذا الحقل مطلوب';
          }

          if (isNumber && int.tryParse(value.trim()) == null) {
            return 'أدخلي سعرًا صحيحًا';
          }

          if (isNumber && int.parse(value.trim()) < 0) {
            return 'السعر لا يمكن أن يكون سالبًا';
          }

          return null;
        },
      ),
    );
  }

  void deleteBook(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الكتاب'),
        content: const Text('هل أنت متأكدة من حذف هذا الكتاب؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                books.removeAt(index);
              });

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم حذف الكتاب بنجاح',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(bool available) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: available
            ? Colors.green.withValues(alpha: 0.10)
            : Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        available ? 'متاح' : 'غير متاح',
        style: TextStyle(
          color: available ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 12,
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
          final displayedBooks = filteredBooks;

          return Padding(
            padding: EdgeInsets.all(isSmall ? 14 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flex(
                  direction: isSmall ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: isSmall
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إدارة الكتب',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'إضافة الكتب وتعديل بياناتها ومتابعة توافرها',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSmall) const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => showBookDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة كتاب'),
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

                SizedBox(
                  width: double.infinity,
                  child: TextField(
                    controller: searchController,
                    textAlign: TextAlign.right,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الكتاب أو المؤلف أو دار النشر...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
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
                ),

                const SizedBox(height: 18),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: displayedBooks.isEmpty
                        ? const Center(
                      child: Text(
                        'لا توجد كتب مطابقة للبحث',
                        style: TextStyle(color: AppColors.grey),
                      ),
                    )
                        : LayoutBuilder(
                      builder: (context, tableConstraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: tableConstraints.maxWidth,
                            ),
                            child: SingleChildScrollView(
                              child: DataTable(
                                headingRowColor:
                                WidgetStateProperty.all(
                                  AppColors.lightGreen,
                                ),
                                headingTextStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                                dataRowMinHeight: 65,
                                dataRowMaxHeight: 75,
                                columnSpacing: 28,
                                horizontalMargin: 20,
                                columns: const [
                                  DataColumn(
                                    label: Text('اسم الكتاب'),
                                  ),
                                  DataColumn(
                                    label: Text('المؤلف'),
                                  ),
                                  DataColumn(
                                    label: Text('دار النشر'),
                                  ),
                                  DataColumn(
                                    label: Text('التصنيف'),
                                  ),
                                  DataColumn(
                                    label: Text('السعر'),
                                  ),
                                  DataColumn(
                                    label: Text('التوافر'),
                                  ),
                                  DataColumn(
                                    label: Text('الإجراءات'),
                                  ),
                                ],
                                rows: displayedBooks.map((book) {
                                  final originalIndex =
                                  books.indexOf(book);

                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Text(book['title'].toString()),
                                      ),
                                      DataCell(
                                        Text(book['author'].toString()),
                                      ),
                                      DataCell(
                                        Text(
                                          book['publisher'].toString(),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          book['category'].toString(),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '${book['price']} ج.م',
                                        ),
                                      ),
                                      DataCell(
                                        _buildStatus(
                                          book['available'] as bool,
                                        ),
                                      ),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'تعديل',
                                              onPressed: () =>
                                                  showBookDialog(
                                                    index: originalIndex,
                                                  ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'حذف',
                                              onPressed: () =>
                                                  deleteBook(
                                                    originalIndex,
                                                  ),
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
