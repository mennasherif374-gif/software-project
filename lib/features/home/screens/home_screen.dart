
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../books/models/book.dart';
import '../../books/screens/book_details_screen.dart';
import '../../books/screens/my_reservations_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../books/screens/all_books_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedCategory = -1;
  int selectedNav = 0;

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  final List<Map<String, dynamic>> categories = [
    {'name': 'روايات', 'icon': Icons.menu_book_rounded},
    {'name': 'علوم', 'icon': Icons.science_outlined},
    {'name': 'تاريخ', 'icon': Icons.history_edu_rounded},
    {'name': 'تنمية بشرية', 'icon': Icons.psychology_alt_rounded},
  ];

  final List<Book> books = [
    Book(
      id: '1',
      title: '1984',
      author: 'جورج أورويل',
      price: 120,
      image: 'assets/images/books/1984.jpeg',
      category: 'روايات',
      publisher: 'غير محدد',
      hall: 'غير محدد',
      booth: 'غير محدد',
      isAvailable: true,
    ),
    Book(
      id: '2',
      title: 'أرض زيكولا',
      author: 'عمرو عبد الحميد',
      price: 150,
      image: 'assets/images/books/ارض زيكولا.jpeg',
      category: 'روايات',
      publisher: 'غير محدد',
      hall: 'غير محدد',
      booth: 'غير محدد',
      isAvailable: true,
    ),
    Book(
      id: '3',
      title: 'في قلبي أنثى عبرية',
      author: 'خولة حمدي',
      price: 100,
      image: 'assets/images/books/في قلبي انثي عبريه.jpg',
      category: 'روايات',
      publisher: 'غير محدد',
      hall: 'غير محدد',
      booth: 'غير محدد',
      isAvailable: true,
    ),
  ];

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void _showAllBooks() {
    setState(() {
      selectedCategory = -1;
      searchController.clear();
    });
  }

  void _openReservations() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyReservationsScreen(),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim();

    final filteredBooks = books.where((book) {
      final matchesSearch =
          book.title.contains(query) || book.author.contains(query);

      final matchesCategory = selectedCategory == -1 ||
          book.category == categories[selectedCategory]['name'];

      return matchesSearch && matchesCategory;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // Header with logo
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo/logo.png',
                      width: 54,
                      height: 54,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.menu_book_rounded,
                          size: 42,
                          color: AppColors.primary,
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'مرحبًا، منة',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'استمتع بتجربة مميزة للكتب',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _openNotifications,
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.black,
                        size: 25,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Search

                TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  keyboardType: TextInputType.text,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'ابحث عن كتاب...',
                    hintTextDirection: TextDirection.rtl,
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.grey,
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),


                const SizedBox(height: 20),

                // Categories
                SizedBox(
                  height: 82,
                  child: Row(
                    children: List.generate(categories.length, (index) {
                      final category = categories[index];
                      final isSelected = selectedCategory == index;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory =
                              isSelected ? -1 : index;
                            });
                          },
                          child: Column(
                            children: [
                              AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 200),
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.lightGreen
                                      : const Color(0xFFF1EEE5),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  category['icon'] as IconData,
                                  color: index == 1 || index == 2
                                      ? AppColors.gold
                                      : AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                category['name'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 8),

                // Books section title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الكتب الأكثر طلبًا',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AllBooksScreen(
                              books: books,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'عرض الكل  ‹',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Books cards
                SizedBox(
                  height: 270,
                  child: filteredBooks.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 55,
                          color: AppColors.grey.withOpacity(0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          query.isNotEmpty
                              ? 'لم يتم العثور على كتب بهذا الاسم'
                              : 'لا توجد كتب في هذا القسم حاليًا',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'حاول البحث باستخدام كلمة أخرى',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        TextButton(
                          onPressed: _showAllBooks,
                          child: const Text(
                            'عرض كل الكتب',
                            style: TextStyle(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredBooks.length,
                    itemBuilder: (context, index) {
                      return BookCard(
                        book: filteredBooks[index],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 18),

                // Reservation information section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bookmark_added_rounded,
                          color: AppColors.primary,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'احجز كتابك بسهولة',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'اختار الكتاب المناسب واحجزه لمدة 3 ساعات',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.black,
                              ),
                            ),
                          ],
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

        // Bottom Navigation
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedNav,
          onTap: (index) {
            if (index == 1) {
              setState(() {
                selectedNav = index;
              });

              FocusScope.of(context).requestFocus(searchFocusNode);
            } else if (index == 2) {
              _openReservations();
            } else if (index == 3) {
              _openProfile();
            } else {
              setState(() {
                selectedNav = index;
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.grey,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          elevation: 1,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: 'بحث',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border_rounded),
              label: 'حجوزاتي',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}

// Book Card
class BookCard extends StatelessWidget {
  final Book book;

  const BookCard({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailsScreen(book: book),
          ),
        );
      },
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(left: 10, bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 135,
                width: double.infinity,
                child: Image.asset(
                  book.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.primary,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.grey,
              ),
            ),
            const Spacer(),
            Text(
              '${book.price} ج.م',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
