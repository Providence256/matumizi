import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/onboarding/presentation/widgets/onboarding_page.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _pageCount = 2;

  bool get _isLastPage => _currentPage == _pageCount - 1;

  /// "Next" slides to the following page; on the last one, "Let's start"
  /// goes to sign-in.
  void _next() {
    if (_isLastPage) {
      context.goNamed(AppRoute.authentication.name);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: _onPageChanged,
                  children: [
                    OnboardingPage(
                      index: 0,
                      imagePath: AppAssets.onboarding_1,
                      title: context.l10n.onboardingTitle1,
                      subTitle: context.l10n.onboardingText1,
                    ),

                    OnboardingPage(
                      index: 1,
                      imagePath: AppAssets.onboarding_3,
                      title: context.l10n.onboardingTitle2,
                      subTitle: context.l10n.onboardingText2,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pageCount,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? Theme.of(context).colorScheme.primary
                          : context.palette.neutral,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _isLastPage ? context.l10n.letsStart : context.l10n.next,
                      key: ValueKey(_isLastPage),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
