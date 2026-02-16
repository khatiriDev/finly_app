import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:financial_app/Data/Services/theme_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:financial_app/Screens/home.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<Map<String, dynamic>> _pagesData = [
    {
      'title': 'مدیریت درآمد و هزینه',
      'description': 'ثبت، دسته‌بندی و پیگیری تراکنش‌ها به‌سادگی',
      'asset': 'assets/images/onboard1.png',
    },
    {
      'title': 'اهداف پس‌انداز',
      'description': 'اهداف مالی خود را تعریف و دنبال کنید',
      'asset': 'assets/images/onboard2.png',
    },
    {
      'title': 'گزارش‌ها و نمودارها',
      'description': 'دیدی واضح از وضعیت مالی شما',
      'asset': 'assets/images/onboard3.png',
    },
  ];

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageTransition(
        type: PageTransitionType.bottomToTop,
        child: const HomeScreen(),
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String description,
    required String asset,
  }) {
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 48.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 24.h),
          Hero(
            tag: title,
            child: Image.asset(
              asset,
              height: 200.w,
              width: 200.w,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 32.h),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            opacity: 1,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.secondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 12.h),
          AnimatedSlide(
            duration: const Duration(milliseconds: 600),
            offset: Offset.zero,
            child: Text(
              description,
              style: TextStyle(
                fontSize: 15.sp,
                color: theme.colorScheme.secondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator() {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pagesData.length,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          height: 8,
          width: _page == i ? 28 : 10,
          decoration: BoxDecoration(
            color: _page == i ? theme.primaryColor : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,

        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/images/financial_logo.png",
              height: 45.w,
              width: 45.w,
              color: theme.colorScheme.primary,
            ),
            SizedBox(width: 2.w),
            Text(
              "فینلی",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22.5.sp,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
        leading: Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            final isDark = themeProvider.isDarkMode;
            return Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: IconButton(
                  onPressed: () {
                    final newTheme = isDark ? 'light' : 'dark';
                    themeProvider.toggleTheme(newTheme);
                  },
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, anim) => RotationTransition(
                      turns: Tween<double>(begin: 0.75, end: 1).animate(anim),
                      child: ScaleTransition(scale: anim, child: child),
                    ),
                    child: Icon(
                      isDark ? Icons.nights_stay : Icons.wb_sunny_outlined,
                      key: ValueKey<bool>(isDark),
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pagesData.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _buildPage(
                  title: _pagesData[i]['title'],
                  description: _pagesData[i]['description'],
                  asset: _pagesData[i]['asset'],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            _buildIndicator(),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      onPressed: () {
                        if (_page == _pagesData.length - 1) {
                          _completeOnboarding();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.ease,
                          );
                        }
                      },
                      child: Text(
                        _page == _pagesData.length - 1 ? 'بزن بریم' : 'بعدی',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'رد کردن',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
