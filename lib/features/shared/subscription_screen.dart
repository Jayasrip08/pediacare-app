import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../models/subscription_model.dart';
import '../../providers.dart';

/// Shows a sleek upgrade prompt when a user hits a tier limit.
Future<void> showUpgradeSheet(
  BuildContext context, {
  required String featureName,
  required SubscriptionTier requiredTier,
}) {
  Haptics.medium();
  return showAppSheet<void>(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: requiredTier.gradientColors),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'PEDIACARE ${requiredTier.badgeLabel}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '₹${requiredTier.monthlyPriceInr}/mo',
              style: AppText.h3.copyWith(color: requiredTier.accentColor),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Unlock $featureName', style: AppText.h2),
        const SizedBox(height: 6),
        Text(
          '$featureName is included in PediaCare ${requiredTier.displayName}. '
          'Upgrading also unlocks your exclusive ${requiredTier.displayName} app logo & launcher icon.',
          style: AppText.muted,
        ),
        const SizedBox(height: 16),
        for (final feat in requiredTier.features.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    size: 18, color: requiredTier.accentColor),
                const SizedBox(width: 8),
                Expanded(child: Text(feat, style: AppText.body)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        AppButton(
          label: 'View ${requiredTier.displayName} Plan',
          icon: Icons.workspace_premium_rounded,
          onPressed: () {
            Navigator.pop(ctx);
            context.push('/subscription');
          },
        ),
      ],
    ),
  );
}

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  late SubscriptionTier _selected;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(subscriptionProvider).tier;
  }

  Future<void> _activateSelectedPlan() async {
    if (_processing) return;
    setState(() => _processing = true);
    Haptics.medium();

    await Future.delayed(const Duration(milliseconds: 420));
    await ref.read(subscriptionProvider.notifier).selectTier(_selected);
    if (!mounted) return;
    setState(() => _processing = false);

    Haptics.heavy();
    showConfettiOverlay(context);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Plan Activated',
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (ctx, anim, _) => _UpgradeCelebrationDialog(tier: _selected),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: curved, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = ref.watch(subscriptionProvider);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(
                  ref.read(currentUserRoleProvider) == UserRole.doctor
                      ? '/doctor/dashboard'
                      : '/parent/home',
                ),
        ),
        title: const Text('PediaCare Plans'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // 1. Live Animated Logo & Status Preview Card
          AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _selected.accentColor.withValues(alpha: 0.65),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _selected.accentColor.withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.92, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                      child: PediaCareFullLogo(
                        key: ValueKey(_selected),
                        height: 92,
                        previewTier: _selected,
                      ),
                    ),
                    const Spacer(),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: _selected.monthlyPriceInr.toDouble(),
                      ),
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      builder: (context, val, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${val.round()}',
                              style: AppText.h1.copyWith(
                                fontSize: 26,
                                color: _selected.accentColor,
                              ),
                            ),
                            Text('/month', style: AppText.small),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_selected == SubscriptionTier.basic) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: _selected.accentColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sub.isBasicFreeTrialActive
                                  ? '1st Month Free Trial'
                                  : 'Free Trial Completed',
                              style: AppText.bodyBold.copyWith(
                                fontSize: 12.5,
                                color: _selected.accentColor,
                              ),
                            ),
                            Text(
                              sub.isBasicFreeTrialActive
                                  ? '${sub.trialDaysRemaining} / 30 days left'
                                  : '₹200/mo billing active',
                              style: AppText.small.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _selected.accentColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: sub.trialDaysRemaining / 30.0,
                            minHeight: 6,
                            backgroundColor:
                                _selected.accentColor.withValues(alpha: 0.18),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _selected.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    'App logo & Android home-screen icon update automatically when you activate ${_selected.displayName}.',
                    style: AppText.small,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 18),
          const SectionHeader('Choose your plan'),

          // 2. Three Animated Tier Cards
          Row(
            children: SubscriptionTier.values.map((tier) {
              final selected = tier == _selected;
              final isCurrent = tier == sub.tier;
              final badge = switch (tier) {
                SubscriptionTier.basic => '1ST MO FREE',
                SubscriptionTier.plus => 'POPULAR',
                SubscriptionTier.pro => 'FULL SUITE',
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: tier == SubscriptionTier.pro ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      Haptics.selection();
                      setState(() => _selected = tier);
                    },
                    child: AnimatedScale(
                      scale: selected ? 1.03 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? tier.accentColor.withValues(
                                  alpha: isDark ? 0.22 : 0.08,
                                )
                              : (isDark ? AppColors.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected
                                ? tier.accentColor
                                : (isDark
                                    ? AppColors.darkLine
                                    : AppColors.line),
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: tier.gradientColors,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tier.displayName,
                              style: AppText.h3.copyWith(
                                color: selected
                                    ? tier.accentColor
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '₹${tier.monthlyPriceInr}',
                              style: AppText.h2.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              tier == SubscriptionTier.basic
                                  ? 'after free mo'
                                  : 'per month',
                              style: AppText.small.copyWith(fontSize: 10.5),
                            ),
                            const SizedBox(height: 6),
                            if (isCurrent)
                              Text(
                                'CURRENT',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: tier.accentColor,
                                ),
                              )
                            else
                              const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          SectionHeader('${_selected.displayName} includes'),

          // 3. Open Animated Feature List (no heavy nested cards)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Column(
              key: ValueKey(_selected),
              children: [
                for (final feat in _selected.features) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 20, color: _selected.accentColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            feat,
                            style: AppText.body.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                ],
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 4. CTA Button
          AppButton(
            label: _selected == sub.tier
                ? 'Active Plan (${_selected.displayName})'
                : _selected == SubscriptionTier.basic
                    ? 'Switch to Basic (1st Month Free, then ₹200/mo)'
                    : 'Upgrade to ${_selected.displayName} • ₹${_selected.monthlyPriceInr}/mo',
            icon: _selected == sub.tier
                ? Icons.verified_rounded
                : Icons.rocket_launch_rounded,
            loading: _processing,
            onPressed: _selected == sub.tier ? null : _activateSelectedPlan,
          ),
          const SizedBox(height: 10),
          Text(
            'Basic starts with a 30-day free trial and renews at ₹200/month after the first month completes. Cancel or switch plans anytime.',
            style: AppText.small,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _UpgradeCelebrationDialog extends ConsumerWidget {
  const _UpgradeCelebrationDialog({required this.tier});

  final SubscriptionTier tier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    return Dialog(
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tier.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: tier.accentColor.withValues(alpha: 0.4)),
              ),
              child: PediaCareFullLogo(
                height: 108,
                previewTier: tier,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'PediaCare ${tier.displayName} Active!',
              style: AppText.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              tier == SubscriptionTier.basic
                  ? 'Your 30-day free trial is active (₹200/mo after month 1). All Basic features and logos are applied immediately.'
                  : 'Your ₹${tier.monthlyPriceInr}/month plan, features, and in-app ${tier.displayName} logos are active immediately without restarting.',
              style: AppText.muted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Continue in App',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Update Home Icon (Restarts App)',
              icon: Icons.app_shortcut_rounded,
              kind: AppButtonKind.outline,
              onPressed: () async {
                Navigator.pop(context);
                await ref
                    .read(subscriptionProvider.notifier)
                    .applyLauncherIcon(tier);
              },
            ),
          ],
        ),
      ),
    );
  }
}
