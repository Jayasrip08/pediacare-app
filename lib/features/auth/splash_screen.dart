import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _exitCtrl;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _footerFade;
  late final Animation<double> _progressAnim;

  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;

  bool _proceeding = false;

  @override
  void initState() {
    super.initState();

    // 1. Choreographed entrance (1.75s)
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );

    _logoFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.32, 0.72, curve: Curves.easeOutCubic),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.32, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.45, 0.85, curve: Curves.easeOut),
    );
    _progressAnim = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.20, 0.96, curve: Curves.easeInOutCubic),
    );

    // 2. Ambient breathing halo & concentric ring pulse
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    // 3. Smooth fade-out & subtle zoom before route transition (320ms)
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeInOutCubic),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeOutCubic),
    );

    _introCtrl.forward().whenComplete(() {
      if (mounted) _proceed();
    });
  }

  Future<void> _proceed() async {
    if (_proceeding || !mounted) return;
    _proceeding = true;

    String targetRoute = '/onboarding';
    UserRole? targetRole;
    String? targetDoctorId;

    final session = Supabase.instance.client.auth.currentSession;
    final user = session?.user;
    if (user != null) {
      try {
        final profile =
            await ref.read(authRepositoryProvider).fetchProfile(user.id);
        if (profile != null && profile.role == UserRole.doctor) {
          targetRole = UserRole.doctor;
          targetDoctorId = user.id;
          targetRoute = '/doctor/dashboard';
        } else {
          targetRole = UserRole.parent;
          targetRoute = '/parent/home';
        }
      } catch (_) {
        targetRole = UserRole.parent;
        targetRoute = '/parent/home';
      }
    }

    if (!mounted) return;
    await _exitCtrl.forward();
    if (!mounted) return;

    ref.read(currentUserRoleProvider.notifier).state = targetRole;
    if (targetDoctorId != null) {
      ref.read(activeDoctorIdProvider.notifier).state = targetDoctorId;
    }
    context.go(targetRoute);
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _pulseCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final sub = ref.watch(subscriptionProvider);
    final accent = sub.tier.accentColor;
    final bg = isDark ? AppColors.darkBg : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _proceed,
        child: FadeTransition(
          opacity: _exitFade,
          child: ScaleTransition(
            scale: _exitScale,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Subtle ambient corner gradient wash
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.15),
                      radius: 1.1,
                      colors: [
                        accent.withValues(alpha: isDark ? 0.16 : 0.08),
                        bg,
                      ],
                    ),
                  ),
                ),

                // Concentric breathing pulse rings behind the logo
                Center(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, _) {
                        return CustomPaint(
                          size: const Size(320, 320),
                          painter: _SplashPulsePainter(
                            progress: _pulseCtrl.value,
                            color: accent,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Main centered logo + tagline
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: const PediaCareFullLogo(height: 158),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FadeTransition(
                        opacity: _taglineFade,
                        child: SlideTransition(
                          position: _taglineSlide,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 36),
                            child: Text(
                              'Complete Child Health Care\nfor Every Stage',
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(
                                color: isDark
                                    ? AppColors.darkMuted
                                    : AppColors.muted,
                                fontSize: 14,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 3),

                      // Smooth loading bar + subtle brand footer
                      FadeTransition(
                        opacity: _footerFade,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: SizedBox(
                                width: 120,
                                height: 3.5,
                                child: AnimatedBuilder(
                                  animation: _progressAnim,
                                  builder: (context, _) {
                                    return Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor:
                                            _progressAnim.value.clamp(0.05, 1.0),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: sub.tier.gradientColors,
                                            ),
                                          ),
                                          child: const SizedBox.expand(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'PEDIATRIC CLINIC OS',
                              style: AppText.label.copyWith(
                                fontSize: 10.5,
                                letterSpacing: 1.8,
                                color: (isDark
                                        ? AppColors.darkMuted
                                        : AppColors.muted)
                                    .withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashPulsePainter extends CustomPainter {
  const _SplashPulsePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 22);
    final maxR = size.width * 0.48;

    for (var i = 0; i < 2; i++) {
      final p = (progress + i * 0.5) % 1.0;
      final radius = 58 + (maxR - 58) * Curves.easeOut.transform(p);
      final alpha = (1.0 - p) * 0.16;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashPulsePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
