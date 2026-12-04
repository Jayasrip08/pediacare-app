import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import 'auth_vector_backdrop.dart';

class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return AuthSplitScaffold(
      kind: AuthHeroKind.roleSelection,
      heroFraction: 0.35,
      heroImagePath: 'assets/images/hero_parent_home.png',
      heroSubtitle: 'Complete Child Care & Pediatric Clinic OS',
      onBack: () {
        Haptics.light();
        context.go('/onboarding');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CHOOSE YOUR PORTAL',
            style: AppText.h1.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select how you want to sign in or get started',
            style: AppText.small.copyWith(
              color: isDark ? AppColors.darkMuted : AppColors.muted,
            ),
          ),
          const SizedBox(height: 18),

          _VectorRoleTile(
            title: "I'm a Parent",
            subtitle:
                "Track your child's growth, vaccines, prescriptions, and clinic visits.",
            badge: 'FAMILY PORTAL',
            imagePath: 'assets/images/role_parent.png',
            accent: const Color(0xFF0D9488),
            tags: const ['Vaccines', 'Growth', 'Appointments'],
            onTap: () {
              Haptics.medium();
              context.go('/login?role=parent');
            },
          ),
          const SizedBox(height: 14),

          _VectorRoleTile(
            title: "I'm a Pediatrician / Clinic",
            subtitle:
                'Manage OPD queues, digital Rx PDFs, dose calculator, and specialty care.',
            badge: 'CLINIC PORTAL',
            imagePath: 'assets/images/role_doctor.png',
            accent: AppColors.primary,
            tags: const ['OPD Queue', 'Rx PDF', 'Dose Calc'],
            onTap: () {
              Haptics.medium();
              context.go('/login?role=doctor');
            },
          ),

          const SizedBox(height: 22),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 8,
              children: [
                _TrustBadge(
                  icon: Icons.verified_user_outlined,
                  label: 'Role-Verified',
                  color: AppColors.primary,
                  isDark: isDark,
                ),
                _TrustBadge(
                  icon: Icons.lock_outline_rounded,
                  label: 'RLS Protected',
                  color: const Color(0xFF0D9488),
                  isDark: isDark,
                ),
                _TrustBadge(
                  icon: Icons.favorite_outline_rounded,
                  label: 'Child-First',
                  color: const Color(0xFFF59E0B),
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorRoleTile extends StatelessWidget {
  const _VectorRoleTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.imagePath,
    required this.accent,
    required this.tags,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String imagePath;
  final Color accent;
  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.bg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.45 : 0.25),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Image.asset(imagePath, fit: BoxFit.contain),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      style: AppText.h3.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppText.small.copyWith(
                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: tags
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: accent.withValues(
                                    alpha: isDark ? 0.20 : 0.10),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : accent,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, size: 15, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppText.small.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkMuted : AppColors.muted,
          ),
        ),
      ],
    );
  }
}
