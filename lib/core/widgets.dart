import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/subscription_model.dart';
import '../providers.dart';
import 'haptics.dart';
import 'theme.dart';
import 'utils.dart';

// ---------------------------------------------------------------------------
// Cards
// ---------------------------------------------------------------------------
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.onTap,
    this.borderColor,
    this.radius = 6,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final effectiveBg = (color == Colors.white && isDark) ? AppColors.darkCard : color;
    final effectiveBorder = borderColor ?? (isDark ? AppColors.darkLine : AppColors.line);
    final r = BorderRadius.circular(radius);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: r,
          border: Border.all(color: effectiveBorder),
          boxShadow: shadow
              ? [
                  BoxShadow(
                    color: (isDark ? Colors.black : AppColors.navy)
                        .withValues(alpha: isDark ? 0.25 : 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap == null
              ? null
              : () {
                  Haptics.light();
                  onTap!();
                },
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.orange,
    this.background,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.16),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

class InitialAvatar extends StatelessWidget {
  const InitialAvatar({super.key, required this.name, this.size = 44, this.dark = false});

  final String name;
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark ? AppColors.navyLight : AppColors.orangeSoft,
      ),
      child: Text(
        initials(name),
        style: AppText.h3.copyWith(
          fontSize: size * 0.36,
          color: dark ? Colors.white : AppColors.orange,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------
enum AppButtonKind { primary, accent, outline }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.kind = AppButtonKind.primary,
    this.expand = true,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final AppButtonKind kind;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bg = switch (kind) {
      AppButtonKind.primary => AppColors.navy,
      AppButtonKind.accent => AppColors.orange,
      AppButtonKind.outline => isDark ? AppColors.darkCard : Colors.white,
    };
    final fg = kind == AppButtonKind.outline
        ? (isDark ? AppColors.darkInk : AppColors.navy)
        : Colors.white;

    return FilledButton(
      onPressed: loading || onPressed == null
          ? null
          : () {
              if (kind == AppButtonKind.outline) {
                Haptics.light();
              } else {
                Haptics.medium();
              }
              onPressed!();
            },
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withValues(alpha: 0.55),
        disabledForegroundColor: fg.withValues(alpha: 0.8),
        minimumSize: Size(expand ? double.infinity : 0, height),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: kind == AppButtonKind.outline
              ? BorderSide(
                  color: isDark ? AppColors.darkLine : AppColors.line,
                  width: 1.4,
                )
              : BorderSide.none,
        ),
        textStyle: AppText.bodyBold.copyWith(fontSize: 15),
      ),
      child: loading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status pill
// ---------------------------------------------------------------------------
enum Tone { success, warning, danger, info, neutral, accent }

extension ToneColors on Tone {
  Color get fg => AppColors.navy; // Strictly Dark Blue
  Color get bg => AppColors.orangeSoft; // Strictly Soft White-Blue
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.tone = Tone.neutral, this.icon});

  final String text;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final pillBg = isDark ? AppColors.darkSurface : tone.bg;
    final pillFg = isDark ? AppColors.primaryLight : tone.fg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: pillFg), const SizedBox(width: 4)],
          Text(
            text,
            style: AppText.small.copyWith(
                color: pillFg, fontWeight: FontWeight.w700, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout helpers
// ---------------------------------------------------------------------------
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppText.h2.copyWith(
                color: isDark ? AppColors.darkInk : AppColors.ink,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.orange, visualDensity: VisualDensity.compact),
              child: Text(action!, style: AppText.bodyBold.copyWith(color: AppColors.orange)),
            ),
        ],
      ),
    );
  }
}

/// Navy rounded header used on the home / dashboard screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 24),
      child: child,
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(icon, color: AppColors.orange, size: 34),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppText.h2, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!, style: AppText.muted, textAlign: TextAlign.center),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 22),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
                kind: AppButtonKind.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: AppColors.orange));
}

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.data, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: errorMessage(e), onRetry: onRetry),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppText.muted.copyWith(
                color: isDark ? AppColors.darkMuted : AppColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppText.bodyBold.copyWith(
                color: isDark ? AppColors.darkInk : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feedback + sheets
// ---------------------------------------------------------------------------
void showToast(BuildContext context, String message, {bool error = false}) {
  if (error) Haptics.medium();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.danger : AppColors.navy,
    ));
}

Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final isDark = AppColors.isDark(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: isDark ? AppColors.darkCard : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: AppColors.line, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            builder(ctx),
          ],
        ),
      ),
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final isDark = AppColors.isDark(context);
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      title: Text(title, style: AppText.h2),
      content: Text(message, style: AppText.body),
      actions: [
        TextButton(
          onPressed: () {
            Haptics.light();
            Navigator.pop(ctx, false);
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (destructive) {
              Haptics.heavy();
            } else {
              Haptics.medium();
            }
            Navigator.pop(ctx, true);
          },
          child: Text(confirmLabel,
              style: TextStyle(color: destructive ? AppColors.danger : AppColors.orange)),
        ),
      ],
    ),
  );
  return res ?? false;
}

Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initial,
  DateTime? first,
  DateTime? last,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: first ?? DateTime(now.year - 20),
    lastDate: last ?? DateTime(now.year + 2),
    builder: (ctx, child) => Theme(
      data: Theme.of(ctx).copyWith(
        colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.navy),
      ),
      child: child!,
    ),
  );
}

/// Single-select pill group (replaces dropdowns / radios).
class ChoiceGroup<T> extends StatelessWidget {
  const ChoiceGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
  });

  final List<T> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(labelOf(o)),
            selected: o == selected,
            onSelected: (_) {
              Haptics.selection();
              onChanged(o);
            },
            showCheckmark: false,
            selectedColor: AppColors.navy,
            backgroundColor: isDark ? AppColors.darkCard : Colors.white,
            side: BorderSide(
              color: o == selected
                  ? AppColors.navy
                  : (isDark ? AppColors.darkLine : AppColors.line),
            ),
            labelStyle: AppText.bodyBold.copyWith(
              color: o == selected
                  ? Colors.white
                  : (isDark ? AppColors.darkInk : AppColors.ink),
              fontSize: 13,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Brand (High-Fidelity Logo & Modern Pediatric Wordmark)
// ---------------------------------------------------------------------------
class PediaCareWordmark extends ConsumerWidget {
  const PediaCareWordmark({
    super.key,
    this.fontSize = 20,
    this.light = false,
    this.subtitle,
    this.previewTier,
  });

  final double fontSize;
  final bool light;
  final String? subtitle;
  final SubscriptionTier? previewTier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final sub = ref.watch(subscriptionProvider);
    final tier = previewTier ?? sub.tier;
    final firstColor = light
        ? Colors.white
        : (isDark ? AppColors.darkInk : AppColors.ink);
    final secondColor = light
        ? const Color(0xFF7DF9E5)
        : (tier == SubscriptionTier.basic
            ? const Color(0xFF0D9488)
            : tier.accentColor);
    final tierText = (previewTier == null && sub.isBasicFreeTrialActive)
        ? 'FREE TRIAL'
        : tier.badgeLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  style: AppText.brandWordmark.copyWith(fontSize: fontSize),
                  children: [
                    TextSpan(text: 'Pedia', style: TextStyle(color: firstColor)),
                    TextSpan(
                        text: 'care', style: TextStyle(color: secondColor)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: tier.gradientColors),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tierText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: (fontSize * 0.42).clamp(8.5, 10.5),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 1),
          Text(
            subtitle!,
            style: AppText.label.copyWith(
              fontSize: (fontSize * 0.45).clamp(8.5, 11.0),
              letterSpacing: 1.1,
              color: light
                  ? Colors.white.withValues(alpha: 0.78)
                  : AppColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 38,
    this.showName = true,
    this.light = false,
    this.horizontal = true,
    this.subtitle,
    this.previewTier,
  });

  final double size;
  final bool showName;
  final bool light;
  final bool horizontal;
  final String? subtitle;
  final SubscriptionTier? previewTier;

  @override
  Widget build(BuildContext context) {
    final icon = PediaCareTwinLogo(
      size: size,
      withBadge: light,
      previewTier: previewTier,
    );

    if (!showName) return icon;

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          SizedBox(width: size * 0.24),
          Flexible(
            child: PediaCareWordmark(
              fontSize: (size * 0.52).clamp(16.0, 24.0),
              light: light,
              subtitle: subtitle,
              previewTier: previewTier,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(height: size * 0.16),
        PediaCareWordmark(
          fontSize: (size * 0.48).clamp(17.0, 26.0),
          light: light,
          subtitle: subtitle,
          previewTier: previewTier,
        ),
      ],
    );
  }
}

/// Full uploaded PediaCare logo (heart-stethoscope emblem + wordmark + Plus/Pro badge)
/// that dynamically updates with the active [SubscriptionTier].
class PediaCareFullLogo extends ConsumerWidget {
  const PediaCareFullLogo({
    super.key,
    this.height = 110,
    this.width,
    this.previewTier,
  });

  final double height;
  final double? width;
  final SubscriptionTier? previewTier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = previewTier ?? ref.watch(subscriptionProvider).tier;
    final asset = switch (tier) {
      SubscriptionTier.basic => 'assets/images/logo_basic.png',
      SubscriptionTier.plus => 'assets/images/logo_plus.png',
      SubscriptionTier.pro => 'assets/images/logo_pro.png',
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      child: Image.asset(
        asset,
        key: ValueKey(asset),
        height: height,
        width: width,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// The official high-fidelity heart-stethoscope twin faces icon for PediaCare,
/// dynamically reflecting Basic, Plus, and Pro subscription tiers.
class PediaCareTwinLogo extends ConsumerWidget {
  const PediaCareTwinLogo({
    super.key,
    this.size = 54,
    this.withBadge = false,
    this.badgeColor,
    this.previewTier,
  });

  final double size;
  final bool withBadge;
  final Color? badgeColor;
  final SubscriptionTier? previewTier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = previewTier ?? ref.watch(subscriptionProvider).tier;
    final asset = switch (tier) {
      SubscriptionTier.basic => 'assets/images/logo_icon_basic.png',
      SubscriptionTier.plus => 'assets/images/logo_icon_plus.png',
      SubscriptionTier.pro => 'assets/images/logo_icon_pro.png',
    };
    final img = AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: Image.asset(
        asset,
        key: ValueKey(asset),
        height: withBadge ? size * 0.78 : size,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => SizedBox(
          width: (withBadge ? size * 0.72 : size) * 1.4,
          height: withBadge ? size * 0.72 : size,
          child: CustomPaint(
            size: Size((withBadge ? size * 0.72 : size) * 1.4,
                withBadge ? size * 0.72 : size),
            painter: _TwinFacesPainter(),
          ),
        ),
      ),
    );

    if (!withBadge) return img;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.10),
      decoration: BoxDecoration(
        color: badgeColor ?? Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: tier == SubscriptionTier.basic
            ? null
            : Border.all(color: tier.accentColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: (tier == SubscriptionTier.basic
                    ? AppColors.primary
                    : tier.accentColor)
                .withValues(alpha: 0.24),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: img),
    );
  }
}

class _TwinFacesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 100.0;

    final whiteStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // 1. Left Child Face (Darker Brand Blue #2563EB)
    final c1Center = Offset(36 * scale, 48 * scale);
    final c1Radius = 32 * scale;
    final c1Fill = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c1Center, c1Radius, c1Fill);

    // Hair tuft
    final hairPath = Path();
    hairPath.moveTo(30 * scale, 18 * scale);
    hairPath.quadraticBezierTo(36 * scale, 10 * scale, 42 * scale, 16 * scale);
    hairPath.quadraticBezierTo(46 * scale, 12 * scale, 50 * scale, 20 * scale);
    canvas.drawPath(hairPath, whiteStroke);

    // Left child eyes
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(26 * scale, 44 * scale),
        width: 7 * scale,
        height: 10 * scale,
      ),
      whiteFill,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(46 * scale, 44 * scale),
        width: 7 * scale,
        height: 10 * scale,
      ),
      whiteFill,
    );

    // Left child rosy cheeks
    final cheek1Fill = Paint()
      ..color = const Color(0xFF93C5FD).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(17 * scale, 52 * scale), 5 * scale, cheek1Fill);
    canvas.drawCircle(Offset(55 * scale, 52 * scale), 5 * scale, cheek1Fill);

    // Left child smile
    final smile1Path = Path();
    smile1Path.moveTo(27 * scale, 54 * scale);
    smile1Path.quadraticBezierTo(
      36 * scale,
      64 * scale,
      45 * scale,
      54 * scale,
    );
    canvas.drawPath(smile1Path, whiteStroke);

    // 2. Right Child Face (Slightly lower & lighter blue #60A5FA)
    final c2Center = Offset(72 * scale, 58 * scale);
    final c2Radius = 28 * scale;
    final c2Fill = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c2Center, c2Radius, c2Fill);

    // Hair knot / bun
    final bunFill = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(72 * scale, 30 * scale), 6.5 * scale, bunFill);

    // Right child smiling eyes (curved lines)
    final eye1Path = Path();
    eye1Path.moveTo(62 * scale, 54 * scale);
    eye1Path.quadraticBezierTo(66 * scale, 49 * scale, 70 * scale, 54 * scale);
    canvas.drawPath(eye1Path, whiteStroke);

    final eye2Path = Path();
    eye2Path.moveTo(76 * scale, 54 * scale);
    eye2Path.quadraticBezierTo(80 * scale, 49 * scale, 84 * scale, 54 * scale);
    canvas.drawPath(eye2Path, whiteStroke);

    // Right child rosy cheeks
    final cheek2Fill = Paint()
      ..color = const Color(0xFFBFDBFE)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(58 * scale, 60 * scale), 4.5 * scale, cheek2Fill);
    canvas.drawCircle(Offset(88 * scale, 60 * scale), 4.5 * scale, cheek2Fill);

    // Right child open smile
    final smile2Path = Path();
    smile2Path.moveTo(66 * scale, 60 * scale);
    smile2Path.quadraticBezierTo(
      73 * scale,
      70 * scale,
      80 * scale,
      60 * scale,
    );
    smile2Path.close();
    canvas.drawPath(smile2Path, whiteFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Time helpers
// ---------------------------------------------------------------------------
String formatHm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseHm(String s) {
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

class TimeTile extends StatelessWidget {
  const TimeTile({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () async {
        Haptics.light();
        final t = await showTimePicker(context: context, initialTime: value);
        if (t != null) {
          Haptics.selection();
          onChanged(t);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.small),
            const SizedBox(height: 2),
            Text(value.format(context), style: AppText.h3),
          ],
        ),
      ),
    );
  }
}

/// Live password strength meter with 4-bar indicator and checklist chips.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final isDark = AppColors.isDark(context);
    final hasLen = password.length >= 8;
    final hasCase =
        RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password);
    final hasNum = RegExp(r'[0-9]').hasMatch(password);
    final hasSym =
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\\[\]]').hasMatch(password);
    final score = passwordStrengthScore(password);

    final (label, color) = switch (score) {
      <= 1 => ('Weak', AppColors.danger),
      2 => ('Fair', AppColors.warning),
      3 => ('Good', const Color(0xFF0284C7)),
      _ => ('Strong', AppColors.mint),
    };

    Widget reqChip(String text, bool met) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: (met ? AppColors.mint : (isDark ? AppColors.darkLine : AppColors.line))
              .withValues(alpha: met ? 0.16 : 0.45),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          met ? '✓ $text' : text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: met
                ? AppColors.mint
                : (isDark ? AppColors.darkMuted : AppColors.muted),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= 4; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 4,
                    margin: EdgeInsets.only(right: i == 4 ? 8 : 4),
                    decoration: BoxDecoration(
                      color: score >= i
                          ? color
                          : (isDark ? AppColors.darkLine : AppColors.line),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
            Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              reqChip('8+ chars', hasLen),
              reqChip('A-z', hasCase),
              reqChip('0-9', hasNum),
              reqChip('!@#', hasSym),
            ],
          ),
        ],
      ),
    );
  }
}

/// Triggers a non-blocking, celebratory confetti burst overlay on screen.
void showConfettiOverlay(
  BuildContext context, {
  Duration duration = const Duration(milliseconds: 2200),
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ConfettiOverlayWidget(
      duration: duration,
      onDone: () {
        if (entry.mounted) entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _ConfettiOverlayWidget extends StatefulWidget {
  const _ConfettiOverlayWidget({
    required this.duration,
    required this.onDone,
  });

  final Duration duration;
  final VoidCallback onDone;

  @override
  State<_ConfettiOverlayWidget> createState() => _ConfettiOverlayWidgetState();
}

class _ConfettiOverlayWidgetState extends State<_ConfettiOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    const palette = [
      Color(0xFF4F46E5),
      Color(0xFF0D9488),
      Color(0xFFF59E0B),
      Color(0xFFEC4899),
      Color(0xFF38BDF8),
      Color(0xFF10B981),
    ];
    _particles = List.generate(48, (i) {
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.9;
      final speed = 260 + rng.nextDouble() * 340;
      return _ConfettiParticle(
        startX: 0.5 + (rng.nextDouble() - 0.5) * 0.25,
        startY: 0.26 + (rng.nextDouble() - 0.5) * 0.08,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 6 + rng.nextDouble() * 6,
        spinSpeed: (rng.nextDouble() - 0.5) * 14,
        color: palette[i % palette.length],
        isCircle: i % 4 == 0,
      );
    });

    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onDone();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) => CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ConfettiPainter(
              progress: _ctrl.value,
              particles: _particles,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.startX,
    required this.startY,
    required this.vx,
    required this.vy,
    required this.size,
    required this.spinSpeed,
    required this.color,
    required this.isCircle,
  });

  final double startX;
  final double startY;
  final double vx;
  final double vy;
  final double size;
  final double spinSpeed;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_ConfettiParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2.2;
    const gravity = 460.0;
    final fade = progress > 0.72
        ? (1.0 - (progress - 0.72) / 0.28).clamp(0.0, 1.0)
        : 1.0;

    final paint = Paint();
    for (final p in particles) {
      final x = size.width * p.startX + p.vx * t;
      final y = size.height * p.startY + p.vy * t + 0.5 * gravity * t * t;
      if (y > size.height + 20) continue;

      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spinSpeed * t);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        final flutter = math.cos(p.spinSpeed * t * 1.4).abs().clamp(0.25, 1.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55 * flutter,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
