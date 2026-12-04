import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

enum AuthHeroKind { roleSelection, login, signup, doctorSignup }

/// Full-screen split layout:
/// - Top stage: edge-to-edge atmospheric pediatric vector graphics + luminous
///   spotlight + floating high-fidelity illustration (Doctor w/ coat, mask &
///   steth OR cozy Parent Home), calibrated for both Light and Dark mode.
/// - Bottom stage: full-bleed card sheet with slightly-rounded-square top
///   corners (`14px`) and the transparent PediaCare BrandMark at bottom center.
class AuthSplitScaffold extends StatefulWidget {
  const AuthSplitScaffold({
    super.key,
    required this.kind,
    required this.child,
    this.heroImagePath,
    this.onBack,
    this.heroFraction = 0.36,
    this.accentColor,
    this.heroSubtitle,
  });

  final AuthHeroKind kind;
  final Widget child;
  final String? heroImagePath;
  final VoidCallback? onBack;
  final double heroFraction;
  final Color? accentColor;
  final String? heroSubtitle;

  @override
  State<AuthSplitScaffold> createState() => _AuthSplitScaffoldState();
}

class _AuthSplitScaffoldState extends State<AuthSplitScaffold>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<double> _sheetFade;
  late final Animation<Offset> _sheetSlide;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();

    _sheetFade = CurvedAnimation(
      parent: _entryCtrl,
      curve: Curves.easeOutCubic,
    );
    _sheetSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final accent = widget.accentColor ??
        switch (widget.kind) {
          AuthHeroKind.roleSelection => const Color(0xFF0D9488),
          AuthHeroKind.login => const Color(0xFF0D9488),
          AuthHeroKind.signup => const Color(0xFF0D9488),
          AuthHeroKind.doctorSignup => const Color(0xFF4F46E5),
        };

    final isClinic = widget.kind == AuthHeroKind.doctorSignup;
    final bgTop = isDark
        ? (isClinic ? const Color(0xFF0B132B) : const Color(0xFF0A1922))
        : (isClinic ? const Color(0xFFE0E7FF) : const Color(0xFFCCFBF1));
    final bgBot = isDark
        ? (isClinic ? const Color(0xFF1B254B) : const Color(0xFF132D38))
        : (isClinic ? const Color(0xFFECFEFF) : const Color(0xFFE0F2FE));
    final sheetBg = isDark ? AppColors.darkCard : Colors.white;

    final resolvedImage = widget.heroImagePath ??
        switch (widget.kind) {
          AuthHeroKind.roleSelection => 'assets/images/hero_parent_home.png',
          AuthHeroKind.login => 'assets/images/hero_parent_home.png',
          AuthHeroKind.signup => 'assets/images/hero_parent_home.png',
          AuthHeroKind.doctorSignup => 'assets/images/hero_doctor_clinic.png',
        };

    return Scaffold(
      backgroundColor: sheetBg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final topPad = MediaQuery.of(context).padding.top;
          final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
          final totalH = constraints.maxHeight;
          final expandedHeroH =
              (totalH * widget.heroFraction).clamp(150.0, 290.0);
          final heroH = keyboardOpen
              ? (topPad + 52).clamp(0.0, totalH * 0.4)
              : expandedHeroH.clamp(0.0, totalH * 0.45);

          return Column(
            children: [
              // 1. TOP GRAPHIC STAGE
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: heroH,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [bgTop, bgBot],
                        ),
                      ),
                    ),
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _ambientCtrl,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _PediatricVectorPainter(
                              kind: widget.kind,
                              isDark: isDark,
                              progress: _ambientCtrl.value,
                            ),
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          // Centered Floating Illustration inside a soft luminous spotlight
                          Positioned.fill(
                            top: 10,
                            bottom: widget.heroSubtitle != null ? 26 : 8,
                            child: AnimatedBuilder(
                              animation: _ambientCtrl,
                              builder: (context, child) {
                                final dy =
                                    math.sin(_ambientCtrl.value * math.pi) * 5;
                                return Transform.translate(
                                  offset: Offset(0, dy),
                                  child: child,
                                );
                              },
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 340),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.92,
                                        end: 1.0,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                                  child: Image.asset(
                                    resolvedImage,
                                    key: ValueKey(resolvedImage),
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (widget.onBack != null)
                            Positioned(
                              top: 2,
                              left: 8,
                              child: IconButton(
                                onPressed: widget.onBack,
                                icon: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 20,
                                  color: isDark ? Colors.white : AppColors.ink,
                                ),
                              ),
                            ),
                          if (widget.heroSubtitle != null)
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 8,
                              child: Text(
                                widget.heroSubtitle!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.small.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : AppColors.ink.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. BOTTOM SHEET CONTAINER
              Expanded(
                child: FadeTransition(
                  opacity: _sheetFade,
                  child: SlideTransition(
                    position: _sheetSlide,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: sheetBg,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                        border: Border(
                          top: BorderSide(
                            color: isDark
                                ? accent.withValues(alpha: 0.45)
                                : AppColors.line,
                            width: 1.2,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isDark ? Colors.black : AppColors.navy)
                                .withValues(alpha: isDark ? 0.45 : 0.08),
                            blurRadius: 20,
                            offset: const Offset(0, -6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(13),
                        ),
                        child: SafeArea(
                          top: false,
                          child: SingleChildScrollView(
                            padding:
                                const EdgeInsets.fromLTRB(22, 20, 22, 18),
                            child: Column(
                              children: [
                                widget.child,
                                const SizedBox(height: 18),
                                const Center(
                                  child: BrandMark(
                                    size: 30,
                                    showName: true,
                                    light: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _PediatricVectorPainter extends CustomPainter {
  const _PediatricVectorPainter({
    required this.kind,
    required this.isDark,
    required this.progress,
  });

  final AuthHeroKind kind;
  final bool isDark;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final floatDy = math.sin(progress * math.pi) * 4;

    final orbColors = switch (kind) {
      AuthHeroKind.roleSelection => const [Color(0xFF2DD4BF), Color(0xFF38BDF8)],
      AuthHeroKind.login => const [Color(0xFF2DD4BF), Color(0xFF0EA5E9)],
      AuthHeroKind.signup => const [Color(0xFF34D399), Color(0xFF0D9488)],
      AuthHeroKind.doctorSignup => const [Color(0xFF818CF8), Color(0xFF38BDF8)],
    };

    // 1. Luminous spotlight behind the center hero (makes dark mode pop cleanly)
    final center = Offset(w * 0.5, h * 0.50 + floatDy * 0.3);
    final spotlightR = math.min(w, h) * 0.52;
    final spotlightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          isDark
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.72),
          orbColors[0].withValues(alpha: isDark ? 0.24 : 0.16),
          orbColors[1].withValues(alpha: isDark ? 0.08 : 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: spotlightR));
    canvas.drawCircle(center, spotlightR, spotlightPaint);

    // 2. Crisp concentric vector care rings
    final ringPaint = Paint()
      ..color = (isDark ? orbColors[0] : orbColors[1])
          .withValues(alpha: isDark ? 0.28 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, spotlightR * 0.78, ringPaint);

    final outerRingPaint = Paint()
      ..color = (isDark ? Colors.white : orbColors[1])
          .withValues(alpha: isDark ? 0.12 : 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.14);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: spotlightR * 2.15,
        height: spotlightR * 1.12,
      ),
      outerRingPaint,
    );
    canvas.restore();

    // 3. Corner clinical medical cross vector (top-right)
    final crossCenter = Offset(w * 0.87, h * 0.28 - floatDy * 0.4);
    final crossPaint = Paint()
      ..color = (isDark ? orbColors[0] : orbColors[1])
          .withValues(alpha: isDark ? 0.34 : 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: crossCenter, width: 22, height: 8),
        const Radius.circular(2),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: crossCenter, width: 8, height: 22),
        const Radius.circular(2),
      ),
      crossPaint,
    );

    // 4. Glowing ECG pulse wave along lower hero
    final wavePaint = Paint()
      ..color = (isDark ? orbColors[0] : orbColors[1])
          .withValues(alpha: isDark ? 0.45 : 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final waveY = h * 0.86;
    final path = Path()
      ..moveTo(0, waveY)
      ..lineTo(w * 0.14, waveY)
      ..lineTo(w * 0.17, waveY - 8)
      ..lineTo(w * 0.20, waveY + 10)
      ..lineTo(w * 0.23, waveY - 14)
      ..lineTo(w * 0.26, waveY + 6)
      ..lineTo(w * 0.29, waveY)
      ..lineTo(w, waveY);
    canvas.drawPath(path, wavePaint);

    // Traveling pulse dot along the ECG wave
    final dotX = w * (0.08 + progress * 0.84);
    final dotPaint = Paint()
      ..color = (isDark ? Colors.white : orbColors[0])
          .withValues(alpha: isDark ? 0.85 : 0.70);
    canvas.drawCircle(Offset(dotX, waveY), 3.0, dotPaint);

    // 5. Subtle geometric dot-matrix sparkles
    final starPaint = Paint()
      ..color = (isDark ? Colors.white : orbColors[1])
          .withValues(alpha: isDark ? 0.42 : 0.28);
    const stars = [
      Offset(0.12, 0.28),
      Offset(0.20, 0.18),
      Offset(0.84, 0.56),
      Offset(0.14, 0.66),
    ];
    for (var i = 0; i < stars.length; i++) {
      final p = stars[i];
      canvas.drawCircle(
        Offset(w * p.dx, h * p.dy),
        i.isEven ? 2.2 : 1.5,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PediatricVectorPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark ||
      oldDelegate.kind != kind;
}

/// Vibrant gradient primary button matching the split auth UI.
class AuthGradientButton extends StatelessWidget {
  const AuthGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.colors = const [Color(0xFF6366F1), Color(0xFF0EA5E9)],
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final disabled = loading || onPressed == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: disabled
                  ? colors.map((c) => c.withValues(alpha: 0.45)).toList()
                  : colors,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: colors.first.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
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
