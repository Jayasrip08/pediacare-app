import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../providers.dart';

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _floatCtrl;
  int _currentPage = 0;

  static const List<_OnboardingItem> _items = [
    _OnboardingItem(
      title: 'Complete Healthcare\nfor Your Child',
      subtitle:
          'Book clinic visits, track WHO growth percentiles, and never miss a vaccination.',
      imagePath: 'assets/images/onboarding_care.png',
      accent: Color(0xFF0D9488),
      tags: ['Growth Milestones', 'Vaccine Alerts', 'Smart Reminders'],
    ),
    _OnboardingItem(
      title: 'Expert Pediatric Care\nAlways Connected',
      subtitle:
          'Connect with verified pediatricians and specialty clinics for seamless follow-up care.',
      imagePath: 'assets/images/onboarding_doctor.png',
      accent: Color(0xFF4F46E5),
      tags: ['Verified Doctors', 'Live OPD Queue', 'Instant Booking'],
    ),
    _OnboardingItem(
      title: 'All Health Records\nin One Vault',
      subtitle:
          'Access digital prescriptions, lab reports, and immunization history anytime.',
      imagePath: 'assets/images/onboarding_records.png',
      accent: Color(0xFF2563EB),
      tags: ['Digital Rx PDF', 'Lab Reports', 'Encrypted Vault'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  void _onSkip() {
    Haptics.light();
    context.go('/choose-role');
  }

  void _onNext() {
    if (_currentPage < _items.length - 1) {
      Haptics.selection();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    } else {
      Haptics.medium();
      context.go('/choose-role');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final sub = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            return Column(
              children: [
                // 1. Anchored Top Bar (Brand + Skip)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: BrandMark(size: 32, showName: true, light: false),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _onSkip,
                        style: TextButton.styleFrom(
                          foregroundColor:
                              isDark ? AppColors.darkMuted : AppColors.muted,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                        child: Text(
                          'Skip',
                          style: AppText.bodyBold.copyWith(
                            fontSize: 13.5,
                            color:
                                isDark ? AppColors.darkMuted : AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Parallax Swipeable Pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _items.length,
                    onPageChanged: (index) {
                      Haptics.selection();
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          double delta = 0;
                          if (_pageController.hasClients &&
                              _pageController.position.haveDimensions) {
                            delta = (_pageController.page ??
                                    _currentPage.toDouble()) -
                                index;
                          } else {
                            delta = (_currentPage - index).toDouble();
                          }
                          final absDelta = delta.abs().clamp(0.0, 1.0);
                          final scale = 1.0 - (absDelta * 0.10);
                          final opacity = (1.0 - absDelta * 0.55).clamp(0.0, 1.0);

                          return Opacity(
                            opacity: opacity,
                            child: Transform.scale(
                              scale: scale,
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Responsive Illustration Stage
                              Expanded(
                                flex: compact ? 5 : 6,
                                child: Center(
                                  child: AnimatedBuilder(
                                    animation: _floatCtrl,
                                    builder: (context, child) {
                                      final dy = (_floatCtrl.value - 0.5) * 10;
                                      return Transform.translate(
                                        offset: Offset(0, dy),
                                        child: child,
                                      );
                                    },
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 280,
                                            height: 280,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  item.accent.withValues(
                                                    alpha: isDark ? 0.24 : 0.16,
                                                  ),
                                                  item.accent.withValues(
                                                    alpha: isDark ? 0.06 : 0.04,
                                                  ),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                          Image.asset(
                                            item.imagePath,
                                            width: compact ? 260 : 300,
                                            height: compact ? 260 : 300,
                                            fit: BoxFit.contain,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: compact ? 8 : 14),

                              // Title
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: AppText.h1.copyWith(
                                  fontSize: compact ? 21 : 24,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                  height: 1.22,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Subtitle
                              Text(
                                item.subtitle,
                                textAlign: TextAlign.center,
                                style: AppText.body.copyWith(
                                  color: isDark
                                      ? AppColors.darkMuted
                                      : AppColors.muted,
                                  height: 1.45,
                                  fontSize: compact ? 13 : 14,
                                ),
                              ),
                              SizedBox(height: compact ? 12 : 18),

                              // Theme-aware Boxy Highlight Pills
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: item.tags.map((tag) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.accent.withValues(
                                        alpha: isDark ? 0.18 : 0.09,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: item.accent.withValues(
                                          alpha: isDark ? 0.40 : 0.24,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      tag,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? Colors.white.withValues(alpha: 0.92)
                                            : item.accent,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: compact ? 8 : 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 3. Bottom Progress Indicators + Action CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      24, 6, 24, compact ? 16 : 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_items.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 28 : 8,
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: active
                                  ? LinearGradient(
                                      colors: sub.tier.gradientColors)
                                  : null,
                              color: active
                                  ? null
                                  : (isDark
                                      ? AppColors.darkLine
                                      : AppColors.line),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: compact ? 14 : 20),
                      AppButton(
                        label: _currentPage == _items.length - 1
                            ? 'Get Started'
                            : 'Continue',
                        icon: _currentPage == _items.length - 1
                            ? Icons.arrow_forward_rounded
                            : null,
                        onPressed: _onNext,
                        height: compact ? 48 : 54,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.accent,
    required this.tags,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final Color accent;
  final List<String> tags;
}
