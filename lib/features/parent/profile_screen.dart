import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../data/notification_service.dart';
import '../../providers.dart';

/// Shared profile screen for parent and doctor.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final children = ref.watch(childrenProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          AppCard(
            child: Row(
              children: [
                InitialAvatar(name: profile?.fullName ?? '?', size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile?.fullName ?? '', style: AppText.h2),
                      const SizedBox(height: 2),
                      Text(profile?.phone == null ? '' : '+${profile!.phone}', style: AppText.muted),
                      const SizedBox(height: 6),
                      StatusPill(profile?.role.name == 'doctor' ? 'Doctor' : 'Parent',
                          tone: Tone.accent),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (children.isNotEmpty) ...[
            const SectionHeader('My children'),
            for (final c in children) ...[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: InitialAvatar(name: c.name),
                title: Text(c.name, style: AppText.h3),
                subtitle: Text('${c.age} · born ${fmtDate(c.dob)}', style: AppText.small),
              ),
              const Divider(),
            ],
          ],
          const SectionHeader('Subscription'),
          Builder(
            builder: (context) {
              final sub = ref.watch(subscriptionProvider);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: IconBadge(
                  icon: Icons.workspace_premium_rounded,
                  color: sub.tier.accentColor,
                  size: 38,
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'PediaCare ${sub.tier.displayName}',
                        style: AppText.bodyBold,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        gradient:
                            LinearGradient(colors: sub.tier.gradientColors),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        sub.tier.badgeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(sub.statusSummary, style: AppText.small),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: AppColors.muted),
                onTap: () {
                  Haptics.light();
                  context.push('/subscription');
                },
              );
            },
          ),
          const Divider(),
          const SectionHeader('Appearance'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            secondary: IconBadge(
              icon: AppColors.isDark(context)
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: AppColors.primary,
              size: 38,
            ),
            title: Text('Dark Mode', style: AppText.bodyBold),
            subtitle: Text(
              AppColors.isDark(context)
                  ? 'Dark clinical theme enabled'
                  : 'Light clinical theme enabled',
              style: AppText.small,
            ),
            value: AppColors.isDark(context),
            onChanged: (v) {
              Haptics.selection();
              ref.read(themeModeProvider.notifier).state =
                  v ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const IconBadge(
              icon: Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 38,
            ),
            title: Text('Reminders & Notifications', style: AppText.bodyBold),
            subtitle: Text(
              'Test & enable appointment, vaccine & medicine alerts',
              style: AppText.small,
            ),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            onTap: () async {
              Haptics.light();
              final ok = await NotificationService.instance.requestPermissions();
              if (ok) {
                await NotificationService.instance.showInstant(
                  id: 1001,
                  title: 'PediaCare Reminders Active',
                  body: 'You will receive appointment, vaccine, and medication alerts.',
                );
                if (context.mounted) {
                  showToast(context, 'Notifications enabled • Test alert sent');
                }
              } else if (context.mounted) {
                showToast(context, 'Notification permission was denied', error: true);
              }
            },
          ),
          const Divider(),
          const SectionHeader('Privacy & support'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your child’s records are encrypted in transit and at rest, and visible only to you '
                  'and the clinic you connect with. PediaCare gives guidance only - never a diagnosis.',
                  style: AppText.small,
                ),
                const SizedBox(height: 10),
                Text('Support: ${AppConfig.supportEmail}', style: AppText.bodyBold),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Sign out',
            icon: Icons.logout_rounded,
            kind: AppButtonKind.outline,
            onPressed: () async {
              final ok = await confirmDialog(context,
                  title: 'Sign out?', message: 'You can sign back in any time.', confirmLabel: 'Sign out');
              if (ok) {
                ref.read(selectedChildIdProvider.notifier).state = null;
                ref.read(currentUserRoleProvider.notifier).state = null;
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) {
                  context.go('/choose-role');
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
