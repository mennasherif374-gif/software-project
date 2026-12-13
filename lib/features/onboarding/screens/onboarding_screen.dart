import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_store.dart';
import '../../auth/screens/login_screen.dart';

/// شاشة تعريفية. كل صفحة جوّاها قابلة للتمرير، وحجم الصورة بيتظبط على
/// المساحة المتاحة، عشان ماتحصلش overflow على شاشات زي 320×640.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController pageController = PageController();
  int currentPage = 0;

  static const List<Map<String, String>> pages = <Map<String, String>>[
    <String, String>{
      'image': 'assets/images/onboarding/onboarding1.jpeg',
      'title': 'كل الكتب في مكان واحد',
      'description': 'ابحث عن كتابك المفضل واكتشف تفاصيله بسهولة',
    },
    <String, String>{
      'image': 'assets/images/onboarding/onboarding2.jpeg',
      'title': 'اعرف مكان كتابك',
      'description': 'تعرّف على رقم القاعة والجناح قبل ما تتحرك من مكانك',
    },
    <String, String>{
      'image': 'assets/images/onboarding/onboarding3.png',
      'title': 'احجز كتابك واستلمه بسهولة',
      'description': 'احجز كتابك لمدة 3 ساعات واستلمه برمز QR',
    },
  ];

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (currentPage < pages.length - 1) {
      await pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }
    await _goToLogin();
  }

  Future<void> _goToLogin() async {
    await AuthStore.instance.markOnboardingSeen();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _goToLogin,
                child: const Text('تخطي'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: pages.length,
                onPageChanged: (int index) {
                  setState(() => currentPage = index);
                },
                itemBuilder: (BuildContext context, int index) {
                  final Map<String, String> page = pages[index];

                  return LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                      final double imageSize = (constraints.maxWidth * 0.78)
                          .clamp(150.0, 260.0);

                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Container(
                                width: imageSize,
                                height: imageSize,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                padding: const EdgeInsets.all(12),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Image.asset(
                                    page['image']!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (BuildContext context,
                                            Object error,
                                            StackTrace? stackTrace) =>
                                        const Center(
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                page['title']!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                page['description']!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.7,
                                  color: AppColors.grey,
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(
                pages.length,
                (int index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    currentPage == pages.length - 1 ? 'ابدأ الآن' : 'التالي',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
