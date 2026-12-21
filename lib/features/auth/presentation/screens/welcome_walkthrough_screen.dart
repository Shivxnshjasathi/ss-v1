import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class WelcomeWalkthroughScreen extends StatefulWidget {
  const WelcomeWalkthroughScreen({super.key});

  @override
  State<WelcomeWalkthroughScreen> createState() =>
      _WelcomeWalkthroughScreenState();
}

class _WelcomeWalkthroughScreenState extends State<WelcomeWalkthroughScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const _slides = [
    _WalkthroughSlide(
      bgAsset: FigmaAssets.onboardBg1,
      ovalAsset: FigmaAssets.onboardOval1,
      title: 'Buy Your Dream Home\nWithout Brokerage',
      subtitle:
          'Connect directly with property owners. No hidden charges. Complete transparency.',
    ),
    _WalkthroughSlide(
      bgAsset: FigmaAssets.onboardBg2,
      ovalAsset: FigmaAssets.onboardOval2,
      title: 'Every Property,\nMore Confidence',
      subtitle:
          'Explore verified and RERA-aware properties with complete documentation for your peace of mind.',
    ),
    _WalkthroughSlide(
      bgAsset: FigmaAssets.onboardBg3,
      ovalAsset: FigmaAssets.onboardOval3,
      title: 'We’re With You\nAll The Way',
      subtitle:
          'Get expert guidance, site visit support and dedicated customer service throughout your property journey.',
    ),
  ];

  void _onNext() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: PageView.builder(
        controller: _pageController,
        itemCount: _slides.length,
        onPageChanged: (idx) => setState(() => _currentIndex = idx),
        itemBuilder: (context, index) {
          final slide = _slides[index];
          return Stack(
            children: [
              // Exact Figma full-bleed faded hero background
              Positioned.fill(
                child: Image.asset(
                  slide.bgAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              // Smooth fade into warm #FFFAF7 bottom half
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppTheme.surfaceLight.withValues(alpha: 0.85),
                        AppTheme.surfaceLight,
                        AppTheme.surfaceLight,
                      ],
                      stops: const [0.0, 0.42, 0.50, 1.0],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 68.h),
                      // Exact Figma oval hero image with crisp thin white border
                      Image.asset(
                        slide.ovalAsset,
                        width: 228.w,
                        height: 318.h,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 20.h),
                      // Exact Figma pill + dot page indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _currentIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: EdgeInsets.symmetric(horizontal: 3.w),
                            width: active ? 16.w : 6.w,
                            height: 6.w,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.primaryOrange
                                  : const Color(0xFFD1D5DB),
                              borderRadius: BorderRadius.circular(10.w),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      // Title
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navyDark,
                          height: 1.28,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // Subtitle
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Bottom bar: orange Skip left + ringed circular orange arrow button right
                      Padding(
                        padding: EdgeInsets.only(bottom: 18.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () => context.go('/login'),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 8.h,
                                ),
                              ),
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.primaryOrange,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _onNext,
                              child: Container(
                                width: 48.w,
                                height: 48.w,
                                padding: EdgeInsets.all(2.5.w),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.primaryOrange,
                                    width: 1.2,
                                  ),
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primaryOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 20.w,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WalkthroughSlide {
  final String bgAsset;
  final String ovalAsset;
  final String title;
  final String subtitle;

  const _WalkthroughSlide({
    required this.bgAsset,
    required this.ovalAsset,
    required this.title,
    required this.subtitle,
  });
}
