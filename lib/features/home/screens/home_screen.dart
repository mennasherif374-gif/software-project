import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/data/app_user.dart';
import '../../auth/data/auth_store.dart';
import '../../notifications/data/notifications_store.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../books/data/books_repository.dart';
import '../../books/data/reservation_store.dart';
import '../../books/models/book.dart';
import '../../books/screens/book_list_screen.dart';
import '../../books/screens/halls_screen.dart';
import '../../books/screens/my_reservations_screen.dart';
import '../../books/screens/publishers_screen.dart';
import '../../books/widgets/book_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  String? selectedCategory;
  int selectedNav = 0;

  static const Map<String, IconData> _categoryIcons = <String, IconData>{
    'روايات': Icons.menu_book_rounded,
    'تاريخ': Icons.history_edu_rounded,
    'علوم': Icons.science_outlined,
    'تنمية بشرية': Icons.psychology_alt_rounded,
    'دين': Icons.auto_stories_rounded,
  };

  @override
  void initState() {
    super.initState();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  void _clearFilters() {
    setState(() {
      selectedCategory = null;
      searchController.clear();
    });
  }

  void _push(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => screen),
    );
  }

  List<Book> get _visibleBooks {
    final String query = searchController.text.trim();

    Iterable<Book> result = BooksRepository.all;

    if (selectedCategory != null) {
      result = result.where((Book b) => b.category == selectedCategory);
    }

    if (query.isNotEmpty) {
      result = result.where(
        (Book b) =>
            b.title.contains(query) ||
            b.author.contains(query) ||
            b.publisher.contains(query),
      );
    }

    return result.toList(growable: false);
  }

  String get _sectionTitle {
    if (searchController.text.trim().isNotEmpty) return 'نتائج البحث';
    if (selectedCategory != null) return 'كتب $selectedCategory';
    return 'الكتب الأكثر طلبًا';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        AuthStore.instance,
        NotificationsStore.instance,
        ReservationStore.instance,
      ]),
      builder: (BuildContext context, Widget? child) {
        final List<Book> books = _visibleBooks;
        final AppUser? user = AuthStore.instance.currentUser;
        final int unread = NotificationsStore.instance.unreadCount;
        final int activeReservations = ReservationStore.instance.activeCount;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 12),
                  _buildHeader(user, unread),
                  const SizedBox(height: 16),
                  _buildSearchField(),
                  const SizedBox(height: 18),
                  _buildCategories(),
                  const SizedBox(height: 6),
                  _buildSectionHeader(books),
                  const SizedBox(height: 4),
                  if (books.isEmpty)
                    _buildEmptyState()
                  else
                    SizedBox(
                      height: 258,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: books.length,
                        itemBuilder: (BuildContext context, int index) =>
                            BookCard(book: books[index]),
                      ),
                    ),
                  const SizedBox(height: 14),
                  _buildBrowseSection(),
                  const SizedBox(height: 14),
                  _buildReservationBanner(activeReservations),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomNav(activeReservations),
        );
      },
    );
  }

  Widget _buildHeader(AppUser? user, int unread) {
    final String greeting = user == null || user.firstName.isEmpty
        ? 'مرحبًا بك في دليل'
        : 'مرحبًا، ${user.firstName}';

    return Row(
      children: <Widget>[
        Image.asset(
          'assets/images/logo/logo.png',
          width: 48,
          height: 48,
          fit: BoxFit.contain,
          errorBuilder: (BuildContext context, Object error,
                  StackTrace? stackTrace) =>
              const Icon(
            Icons.menu_book_rounded,
            size: 40,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'استمتع بتجربة مميزة للكتب',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () => _push(const NotificationsScreen()),
          icon: Badge.count(
            count: unread,
            isLabelVisible: unread > 0,
            backgroundColor: AppColors.gold,
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.black,
              size: 25,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      focusNode: searchFocusNode,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث عن كتاب أو مؤلف...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.grey,
        ),
        suffixIcon: searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'مسح البحث',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => searchController.clear(),
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final List<String> categories = BooksRepository.categories;

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          final String category = categories[index];
          final bool isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = isSelected ? null : category;
              });
            },
            child: SizedBox(
              width: 66,
              child: Column(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.lightGold,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _categoryIcons[category] ?? Icons.category_rounded,
                      color:
                          isSelected ? AppColors.white : AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color:
                          isSelected ? AppColors.primary : AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(List<Book> books) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            _sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        TextButton(
          onPressed: () => _push(
            BookListScreen(
              title: _sectionTitle,
              books: books,
            ),
          ),
          child: const Text(
            'عرض الكل  ‹',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.menu_book_rounded,
            size: 46,
            color: AppColors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'لم يتم العثور على كتب',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'جرّب كلمة بحث أخرى أو استعرض كل الكتب',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _clearFilters,
            child: const Text('عرض كل الكتب'),
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'تصفّح المعرض',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _browseCard(
                icon: Icons.business_rounded,
                title: 'حسب دار النشر',
                subtitle: '${BooksRepository.publishers.length} دار نشر',
                onTap: () => _push(const PublishersScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _browseCard(
                icon: Icons.location_city_rounded,
                title: 'حسب القاعة',
                subtitle: '${BooksRepository.halls.length} قاعات',
                onTap: () => _push(const HallsScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _browseCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReservationBanner(int activeReservations) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.bookmark_added_rounded,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  activeReservations == 0
                      ? 'احجز كتابك بسهولة'
                      : 'لديك $activeReservations حجز نشط',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'اختر الكتاب واحجزه لمدة 3 ساعات',
                  style: TextStyle(fontSize: 11, color: AppColors.black),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _push(const MyReservationsScreen()),
            child: const Text('حجوزاتي'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(int activeReservations) {
    return BottomNavigationBar(
      currentIndex: selectedNav,
      onTap: (int index) {
        switch (index) {
          case 1:
            searchFocusNode.requestFocus();
            break;
          case 2:
            _push(const MyReservationsScreen());
            break;
          case 3:
            _push(const ProfileScreen());
            break;
          default:
            setState(() {
              selectedNav = 0;
            });
        }
      },
      items: <BottomNavigationBarItem>[
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'الرئيسية',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.search_rounded),
          label: 'بحث',
        ),
        BottomNavigationBarItem(
          icon: Badge.count(
            count: activeReservations,
            isLabelVisible: activeReservations > 0,
            backgroundColor: AppColors.gold,
            child: const Icon(Icons.bookmark_border_rounded),
          ),
          label: 'حجوزاتي',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          label: 'حسابي',
        ),
      ],
    );
  }
}
