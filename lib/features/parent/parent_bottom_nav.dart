import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/subscription_model.dart';
import '../../providers.dart';

class ParentBottomNav extends StatelessWidget {
  const ParentBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    const items = <_NavTabItem>[
      _NavTabItem(
        label: 'PediaCare',
        route: '/parent/home',
        isBrandLogo: true,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      _NavTabItem(
        label: 'Visits',
        route: '/parent/appointments',
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today_rounded,
      ),
      _NavTabItem(
        label: 'Children',
        route: '/parent/add-child',
        icon: Icons.child_care_outlined,
        activeIcon: Icons.child_care_rounded,
      ),
      _NavTabItem(
        label: 'Records',
        route: '/parent/records',
        icon: Icons.description_outlined,
        activeIcon: Icons.description_rounded,
      ),
    ];

    return ModernPediatricBottomBar(
      currentIndex: currentIndex,
      items: items,
      onTap: (i) {
        if (i == currentIndex) return;
        context.go(items[i].route);
      },
    );
  }
}

/// Public tab descriptor for [ModernPediatricBottomBar].
abstract class NavBarTabItem {
  String get label;
  String get route;
  IconData get icon;
  IconData get activeIcon;
  bool get isBrandLogo;
}

class _NavTabItem implements NavBarTabItem {
  const _NavTabItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
    this.isBrandLogo = false,
  });

  @override
  final String label;
  @override
  final String route;
  @override
  final IconData icon;
  @override
  final IconData activeIcon;
  @override
  final bool isBrandLogo;
}

/// Shared floating boxy bottom navigation bar with a smooth sliding top
/// indicator, full dark-mode support, and the official PediaCare twin logo.
class ModernPediatricBottomBar extends ConsumerWidget {
  const ModernPediatricBottomBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
    this.pageOffset,
    this.pageListenable,
  });

  final int currentIndex;
  final List<NavBarTabItem> items;
  final ValueChanged<int> onTap;
  final double? pageOffset;
  final PageController? pageListenable;

  double _resolveOffset(int count, int clampedIndex) {
    final ctrl = pageListenable;
    if (ctrl != null && ctrl.hasClients && ctrl.position.haveDimensions) {
      return (ctrl.page ?? clampedIndex.toDouble())
          .clamp(0.0, (count - 1).toDouble());
    }
    return (pageOffset ?? clampedIndex.toDouble())
        .clamp(0.0, (count - 1).toDouble());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final tier = ref.watch(subscriptionProvider).tier;
    final count = items.length;
    final clampedIndex = currentIndex.clamp(0, count - 1);
    final activeColor = tier == SubscriptionTier.basic
        ? (isDark ? AppColors.primaryLight : AppColors.primary)
        : tier.accentColor;
    final inactiveColor = isDark ? AppColors.darkMuted : AppColors.muted;

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark ? AppColors.darkLine : AppColors.line,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : activeColor)
                      .withValues(alpha: isDark ? 0.40 : 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                children: [
                  // Real-time sliding gradient top indicator bar (isolated repaint)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tabWidth = constraints.maxWidth / count;
                      final barWidth = (tabWidth * 0.56).clamp(36.0, 60.0);
                      final indicatorBar = RepaintBoundary(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: tier.gradientColors,
                            ),
                          ),
                          child: const SizedBox(height: 3.5),
                        ),
                      );

                      if (pageListenable != null) {
                        return AnimatedBuilder(
                          animation: pageListenable!,
                          child: SizedBox(width: barWidth, child: indicatorBar),
                          builder: (context, child) {
                            final pos = _resolveOffset(count, clampedIndex);
                            final left =
                                (pos * tabWidth) + (tabWidth - barWidth) / 2;
                            return Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  left: left,
                                  child: child!,
                                ),
                              ],
                            );
                          },
                        );
                      }

                      final effectivePos = _resolveOffset(count, clampedIndex);
                      final left =
                          (effectivePos * tabWidth) + (tabWidth - barWidth) / 2;
                      return AnimatedPositioned(
                        duration: pageOffset != null
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        top: 0,
                        left: left,
                        child: SizedBox(width: barWidth, child: indicatorBar),
                      );
                    },
                  ),
                  Row(
                    children: List.generate(count, (i) {
                      final item = items[i];
                      final selected = i == clampedIndex;
                      return Expanded(
                        child: InkWell(
                          onTap: () {
                            if (i != clampedIndex) {
                              Haptics.selection();
                            }
                            onTap(i);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: selected ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                child: item.isBrandLogo
                                    ? Opacity(
                                        opacity: selected ? 1.0 : 0.78,
                                        child: PediaCareTwinLogo(
                                          size: selected ? 34 : 30,
                                        ),
                                      )
                                    : Icon(
                                        selected ? item.activeIcon : item.icon,
                                        size: 22,
                                        color: selected
                                            ? activeColor
                                            : inactiveColor,
                                      ),
                              ),
                              if (!item.isBrandLogo) ...[
                                const SizedBox(height: 3),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 180),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    letterSpacing: -0.1,
                                    color:
                                        selected ? activeColor : inactiveColor,
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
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
