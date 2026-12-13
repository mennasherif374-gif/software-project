import '../models/book.dart';

/// كتالوج الكتب.
///
/// **بيانات تجريبية**: كل الكتب والمؤلفين حقيقيين، لكن أسعارها ودور النشر
/// وأرقام القاعات والأجنحة موضوعة كعيّنة عرض لحد ما يبقى في API للمعرض.
class BooksRepository {
  const BooksRepository._();

  static const List<Book> books = <Book>[
    Book(
      id: 'BK-001',
      title: '1984',
      author: 'جورج أورويل',
      price: 120,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة A',
      booth: 'جناح 12',
      description:
          'رواية عن عالم يسيطر عليه نظام يراقب كل شيء، من أشهر روايات القرن '
          'العشرين عن الحرية والحقيقة.',
      image: 'assets/images/books/1984.jpeg',
    ),
    Book(
      id: 'BK-002',
      title: 'أرض زيكولا',
      author: 'عمرو عبد الحميد',
      price: 150,
      category: 'روايات',
      publisher: 'عصير الكتب',
      hall: 'قاعة A',
      booth: 'جناح 4',
      description:
          'رواية خيالية عن أرض تُقاس فيها قيمة الإنسان بعدد ما يقدّمه، لا '
          'بماله.',
      image: 'assets/images/books/ارض زيكولا.jpeg',
    ),
    Book(
      id: 'BK-003',
      title: 'في قلبي أنثى عبرية',
      author: 'خولة حمدي',
      price: 100,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة B',
      booth: 'جناح 7',
      description:
          'رواية عن الهوية والإيمان والحب، تحكي قصة فتاة مسلمة تربّت في '
          'بيت يهودي.',
      image: 'assets/images/books/في قلبي انثي عبريه.jpg',
    ),
    Book(
      id: 'BK-004',
      title: 'قواعد العشق الأربعون',
      author: 'إليف شفق',
      price: 180,
      category: 'روايات',
      publisher: 'عصير الكتب',
      hall: 'قاعة A',
      booth: 'جناح 5',
      description:
          'رواية تتقاطع فيها حكايتان عن الحب والتصوّف، مستوحاة من علاقة '
          'جلال الدين الرومي بشمس التبريزي.',
      image: 'assets/images/books/قواعد العشق الاربعون.JPG',
    ),
    Book(
      id: 'BK-005',
      title: 'ثلاثية غرناطة',
      author: 'رضوى عاشور',
      price: 165,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة B',
      booth: 'جناح 7',
      description:
          'رواية تتبع عائلة أندلسية من سقوط غرناطة حتى التهجير، عن الأرض '
          'والذاكرة.',
      image: 'assets/images/books/ثلاثية غرناطه.jpeg',
    ),
    Book(
      id: 'BK-006',
      title: 'أولاد حارتنا',
      author: 'نجيب محفوظ',
      price: 140,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة C',
      booth: 'جناح 2',
      description:
          'رواية رمزية عن البحث عن العدل في حارة، من أهم أعمال نجيب محفوظ.',
      image: 'assets/images/books/اولاد حارتنا.jpeg',
    ),
    Book(
      id: 'BK-007',
      title: 'ملحمة الحرافيش',
      author: 'نجيب محفوظ',
      price: 130,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة C',
      booth: 'جناح 2',
      description:
          'عشر حكايات متصلة عن عائلة تتوارث الحكاية والسلطة على مدى أجيال.',
      image: 'assets/images/books/ملحمه الحرافيش.jpeg',
    ),
    Book(
      id: 'BK-008',
      title: 'بين القصرين',
      author: 'نجيب محفوظ',
      price: 145,
      category: 'روايات',
      publisher: 'دار الشروق',
      hall: 'قاعة C',
      booth: 'جناح 2',
      description:
          'الجزء الأول من ثلاثية القاهرة، عن بيت السيد أحمد عبد الجواد وأولاده.',
      image: 'assets/images/books/بين القصرين.webp',
    ),
    Book(
      id: 'BK-009',
      title: 'البداية والنهاية',
      author: 'ابن كثير',
      price: 320,
      category: 'تاريخ',
      publisher: 'دار المعارف',
      hall: 'قاعة D',
      booth: 'جناح 1',
      description:
          'كتاب في التاريخ من بداية الخلق حتى نهايته، من أشهر كتب التاريخ '
          'الإسلامي.',
      image: 'assets/images/books/البداية والنهاية.jpeg',
    ),
    Book(
      id: 'BK-010',
      title: 'الكون الأنيق',
      author: 'برايان غرين',
      price: 210,
      category: 'علوم',
      publisher: 'مؤسسة هنداوي',
      hall: 'قاعة D',
      booth: 'جناح 9',
      description:
          'كتاب يشرح النسبية وميكانيكا الكم ونظرية الأوتار للقارئ غير '
          'المتخصص.',
      image: 'assets/images/books/الكون الانيق.jpeg',
    ),
    Book(
      id: 'BK-011',
      title: 'تاريخ موجز للزمن',
      author: 'ستيفن هوكينج',
      price: 190,
      category: 'علوم',
      publisher: 'مؤسسة هنداوي',
      hall: 'قاعة D',
      booth: 'جناح 9',
      description:
          'عن نشأة الكون والثقوب السوداء والزمن، بأسلوب مبسّط لغير المتخصصين.',
    ),
    Book(
      id: 'BK-012',
      title: 'العادات الذرية',
      author: 'جيمس كلير',
      price: 175,
      category: 'تنمية بشرية',
      publisher: 'دار نهضة مصر',
      hall: 'قاعة B',
      booth: 'جناح 15',
      description:
          'كتاب عن بناء العادات الصغيرة التي تُحدث فرقًا مع الوقت، وتفكيك العادات '
          'السيئة.',
    ),
    Book(
      id: 'BK-013',
      title: 'الرحيق المختوم',
      author: 'صفي الرحمن المباركفوري',
      price: 230,
      category: 'دين',
      publisher: 'دار المعارف',
      hall: 'قاعة D',
      booth: 'جناح 3',
      description: 'كتاب في السيرة النبوية، من أكثر كتب السيرة انتشارًا.',
    ),
  ];

  static List<Book> get all => books;

  /// التصنيفات الموجودة فعلاً في الكتالوج، بالترتيب، بدون تصنيف فاضي.
  static List<String> get categories {
    final List<String> result = <String>[];
    for (final Book book in books) {
      if (!result.contains(book.category)) result.add(book.category);
    }
    return result;
  }

  static List<String> get publishers {
    final List<String> result = <String>[];
    for (final Book book in books) {
      if (!result.contains(book.publisher)) result.add(book.publisher);
    }
    return result;
  }

  static List<String> get halls {
    final List<String> result = <String>[];
    for (final Book book in books) {
      if (!result.contains(book.hall)) result.add(book.hall);
    }
    return result;
  }

  static List<String> boothsIn(String hall) {
    final List<String> result = <String>[];
    for (final Book book in books.where((Book b) => b.hall == hall)) {
      if (!result.contains(book.booth)) result.add(book.booth);
    }
    return result;
  }

  static int countForCategory(String category) =>
      books.where((Book b) => b.category == category).length;

  static int countForPublisher(String publisher) =>
      books.where((Book b) => b.publisher == publisher).length;

  static int countForHall(String hall) =>
      books.where((Book b) => b.hall == hall).length;

  static List<Book> byCategory(String category) =>
      books.where((Book b) => b.category == category).toList(growable: false);

  static List<Book> byPublisher(String publisher) => books
      .where((Book b) => b.publisher == publisher)
      .toList(growable: false);

  static List<Book> byHall(String hall) =>
      books.where((Book b) => b.hall == hall).toList(growable: false);

  static List<Book> byBooth(String hall, String booth) => books
      .where((Book b) => b.hall == hall && b.booth == booth)
      .toList(growable: false);

  static Book? byId(String id) {
    for (final Book book in books) {
      if (book.id == id) return book;
    }
    return null;
  }

  /// بحث بالاسم أو المؤلف أو دار النشر.
  static List<Book> search(String query) {
    final String q = query.trim();
    if (q.isEmpty) return const <Book>[];

    return books
        .where(
          (Book b) =>
              b.title.contains(q) ||
              b.author.contains(q) ||
              b.publisher.contains(q) ||
              b.category.contains(q),
        )
        .toList(growable: false);
  }

  /// الكتب الأكثر طلبًا - أول 6 في الكتالوج كمثال.
  static List<Book> get featured => books.take(6).toList(growable: false);
}
