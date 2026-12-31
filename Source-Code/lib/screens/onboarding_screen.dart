import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.highlight,
  });

  final IconData icon;
  final String title;
  final String description;
  final String highlight;
}

/// Responsive onboarding flow introducing therapy centres, special schools,
/// and family support groups.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      icon: Icons.medical_services_outlined,
      title: 'Find Therapy Centres',
      description: 'Discover speech, occupational, and physical therapy centres near you with clear schedules and specialist details.',
      highlight: 'Trusted Care Specialists',
    ),
    _OnboardingPageData(
      icon: Icons.school_outlined,
      title: 'Explore Special Schools',
      description: 'Browse inclusive and specialized schools tailored to your child’s learning style, sensory needs, and IEP goals.',
      highlight: 'Inclusive Education',
    ),
    _OnboardingPageData(
      icon: Icons.groups_outlined,
      title: 'Join Support Groups',
      description: 'Connect with caring parent communities, share practical tips, and never feel alone on your family’s journey.',
      highlight: 'Community & Belonging',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onFinished();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          if (!isLastPage)
            TextButton(onPressed: widget.onFinished, child: const Text('Skip')),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceLg),
              child: Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusXl,
                                ),
                              ),
                              child: Icon(
                                page.icon,
                                size: 54,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppTokens.spaceLg),
                            Chip(
                              label: Text(page.highlight),
                              backgroundColor: colorScheme.secondaryContainer,
                              side: BorderSide.none,
                            ),
                            const SizedBox(height: AppTokens.spaceMd),
                            Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppTokens.spaceSm + 4),
                            Text(
                              page.description,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  // Page indicator dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  // Back / Next / Get Started navigation buttons
                  Row(
                    children: [
                      if (_currentPage > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _previousPage,
                            child: const Text('Back'),
                          ),
                        ),
                        const SizedBox(width: AppTokens.spaceMd),
                      ],
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _nextPage,
                          child: Text(isLastPage ? 'Get Started' : 'Next'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
