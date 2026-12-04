import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/subscription_model.dart';
import '../../providers.dart';
import '../shared/subscription_screen.dart';
import 'doctor_bottom_nav.dart';

class DoctorDashboardScreen extends ConsumerStatefulWidget {
  const DoctorDashboardScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends ConsumerState<DoctorDashboardScreen> {
  void _showDoctorAlertsSheet(BuildContext context) {
    final patients = ref.read(currentDoctorPatientsProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Doctor Clinical Alerts', style: AppText.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                  if (patients.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.mint.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text('${patients.length} Active', style: const TextStyle(color: AppColors.mint, fontWeight: FontWeight.w800, fontSize: 11)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (patients.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.notifications_none_rounded, size: 40, color: AppColors.muted),
                        const SizedBox(height: 8),
                        Text('No Active Clinical Alerts', style: AppText.h3.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 4),
                        const Text('Patient check-ins, appointments, and cold-chain updates will appear here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                )
              else ...[
                _buildAlertItem(
                  icon: Icons.person_pin_circle_outlined,
                  iconColor: AppColors.primary,
                  title: 'Patient Consultations',
                  subtitle: '${patients.first.name} (${patients.first.ageGender}) in patient roster.',
                  time: 'Active',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.go('/doctor/patients');
                  },
                ),
                const SizedBox(height: 10),
                _buildAlertItem(
                  icon: Icons.inventory_2_outlined,
                  iconColor: Colors.amber.shade700,
                  title: 'Vaccine Inventory & Cold Chain',
                  subtitle: 'Monitor vaccine stocks and cold-chain temperature unit.',
                  time: 'Active',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/doctor/inventory');
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5), overflow: TextOverflow.ellipsis)),
                      Text(time, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDoc = ref.watch(currentDoctorAccountProvider);
    final clinic = ref.watch(myClinicProvider).valueOrNull;
    final docPatients = ref.watch(currentDoctorPatientsProvider);

    final isDark = AppColors.isDark(context);
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded,
                color: Theme.of(context).colorScheme.onSurface, size: 24),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        centerTitle: true,
        title: const PediaCareWordmark(fontSize: 22),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications_none_rounded,
                    color: Theme.of(context).colorScheme.onSurface, size: 24),
                onPressed: () => _showDoctorAlertsSheet(context),
              ),
              if (docPatients.isNotEmpty)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 20,
                20,
                20,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E3A8A), AppColors.primary, Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(
                    size: 44,
                    showName: true,
                    light: true,
                    subtitle: 'CLINICAL PORTAL',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset(
                            currentDoc.avatarPath,
                            width: 42,
                            height: 42,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentDoc.name,
                                style: AppText.h3.copyWith(color: Colors.white, fontSize: 14.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                currentDoc.regNo.isNotEmpty
                                    ? '${currentDoc.specialty} • ${currentDoc.regNo}'
                                    : currentDoc.specialty,
                                style: AppText.small.copyWith(color: Colors.white70, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const IconBadge(icon: Icons.event_repeat_rounded, color: AppColors.primary, size: 38),
              title: Text('Follow-ups & Missed Visits', style: AppText.bodyBold),
              subtitle: Text('Track due reviews & patient recalls', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/doctor/followups');
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.chat_bubble_outline_rounded, color: AppColors.mint, size: 38),
              title: Text('Patient Messages', style: AppText.bodyBold),
              subtitle: Text('Parent inbox & clinical chats', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/doctor/chat');
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Divider(),
            ),
            SwitchListTile(
              secondary: IconBadge(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: AppColors.primary,
                size: 38,
              ),
              title: Text('Dark Mode', style: AppText.bodyBold.copyWith(color: Theme.of(context).colorScheme.onSurface)),
              subtitle: Text(isDark ? 'Dark theme active' : 'Light theme active', style: AppText.small),
              value: isDark,
              onChanged: (v) {
                ref.read(themeModeProvider.notifier).state =
                    v ? ThemeMode.dark : ThemeMode.light;
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.workspace_premium_rounded, color: AppColors.primary, size: 38),
              title: Text('Subscription Plan', style: AppText.bodyBold),
              subtitle: Text('Manage Basic, Plus & Pro', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/subscription');
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.family_restroom_rounded, color: AppColors.purple, size: 38),
              title: Text('Parent Portal Login', style: AppText.bodyBold),
              subtitle: Text('Switch to parent account', style: AppText.small),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authRepositoryProvider).signOut();
                ref.read(activeDoctorIdProvider.notifier).state = '';
                ref.read(currentUserRoleProvider.notifier).state = null;
                if (context.mounted) {
                  context.go('/login?role=parent');
                }
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.logout_rounded, color: AppColors.danger, size: 38),
              title: Text('Sign Out', style: AppText.bodyBold.copyWith(color: AppColors.danger)),
              onTap: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Sign out?',
                  message: 'You can sign back in to the Doctor Portal any time.',
                  confirmLabel: 'Sign out',
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                Navigator.pop(context);
                await ref.read(authRepositoryProvider).signOut();
                ref.read(activeDoctorIdProvider.notifier).state = '';
                ref.read(currentUserRoleProvider.notifier).state = null;
                if (context.mounted) {
                  context.go('/choose-role');
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          children: [
              // Greeting Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${currentDoc.name} 👋',
                          style: AppText.h1.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          clinic != null ? clinic.name : 'Setup Clinic Practice to Accept Bookings',
                          style: AppText.muted.copyWith(
                            fontSize: 13,
                            color: clinic != null ? AppColors.muted : const Color(0xFFD97706),
                            fontWeight: clinic != null ? FontWeight.normal : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 50,
                      height: 50,
                      color: const Color(0xFFEDE9FE),
                      child: Image.asset(
                        currentDoc.avatarPath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // CLINIC ALERT BANNER IF NOT CONFIGURED
              if (clinic == null) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => context.go('/doctor/clinic'),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_business_rounded, color: Colors.white, size: 16),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Clinic Practice Not Registered',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF92400E), fontSize: 13),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Tap here to add your clinic name, hours & departments.',
                                  style: TextStyle(color: Color(0xFFB45309), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFB45309), size: 13),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Live OPD Queue Active Banner
              Builder(
                builder: (context) {
                  final activeQueue = docPatients
                      .where((p) => p.status != 'Completed' && p.status != 'Cancelled')
                      .toList();
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => context.push('/doctor/queue'),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3478ED), Color(0xFF1E40AF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                  activeQueue.isNotEmpty ? '#1' : 'OPD',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'NOW SERVING • Live Queue',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${activeQueue.length} In Queue',
                                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    activeQueue.isNotEmpty
                                        ? '${activeQueue.first.name} (${activeQueue.first.ageDisplay} • ${activeQueue.first.condition})'
                                        : 'No active patient waiting in queue',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              // 4 Stat Cards Grid (2x2) Scoped to this Doctor (Dynamic & Clickable)
              Builder(
                builder: (context) {
                  final activeVisits = docPatients
                      .where((p) => p.status != 'Cancelled')
                      .length;
                  final upcomingVisits = docPatients
                      .where((p) =>
                          p.status != 'Completed' && p.status != 'Cancelled')
                      .length;
                  final followUpsCount =
                      ref.watch(missedFollowupsProvider).valueOrNull?.length ??
                          docPatients
                              .where((p) => p.status == 'Completed')
                              .length;
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: "Today's Visits",
                              value: '$activeVisits',
                              icon: Icons.calendar_today_rounded,
                              iconColor: AppColors.primary,
                              bgColor: AppColors.lavender,
                              onTap: () => context.go('/doctor/appointments'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _StatCard(
                              label: 'Upcoming',
                              value: '$upcomingVisits',
                              icon: Icons.access_time_rounded,
                              iconColor: const Color(0xFF8B5CF6),
                              bgColor: AppColors.lavender,
                              onTap: () => context.go('/doctor/appointments'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: 'Assigned Patients',
                              value: '${docPatients.length}',
                              icon: Icons.people_outline_rounded,
                              iconColor: AppColors.primary,
                              bgColor: AppColors.lavender,
                              onTap: () => context.push('/doctor/patients'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _StatCard(
                              label: 'Follow-ups',
                              value: '$followUpsCount',
                              icon: Icons.check_circle_outline_rounded,
                              iconColor: AppColors.mint,
                              bgColor: AppColors.mintSoft,
                              onTap: () => context.push('/doctor/followups'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),

              // Doctor Clinical Modules Bento Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.isDark(context) ? AppColors.darkLine : AppColors.line,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: AppColors.isDark(context) ? 0.08 : 0.05),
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
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, Color(0xFF0EA5E9)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.grid_view_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clinical Tools & Modules',
                                style: AppText.h3.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Quick-launch clinical suite',
                                style: AppText.small.copyWith(
                                  fontSize: 11.5,
                                  color: AppColors.isDark(context) ? AppColors.darkMuted : AppColors.muted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Text(
                            '6 MODULES',
                            style: AppText.label.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.24,
                      children: [
                        _ToolTile(
                          title: 'Live OPD Queue',
                          subtitle: 'Token triage & wait room',
                          icon: Icons.queue_play_next_rounded,
                          color: AppColors.primary,
                          bg: AppColors.lavender,
                          onTap: () => context.push('/doctor/queue'),
                        ),
                        _ToolTile(
                          title: 'Dose & Resus Calc',
                          subtitle: 'Weight-based drugs & fluids',
                          icon: Icons.calculate_rounded,
                          color: const Color(0xFFDC2626),
                          bg: const Color(0xFFFEE2E2),
                          onTap: () => context.push('/doctor/calc'),
                        ),
                        _ToolTile(
                          title: 'Vaccine Stock',
                          subtitle: 'Cold chain & batch sensor',
                          icon: Icons.inventory_2_rounded,
                          color: AppColors.mint,
                          bg: AppColors.mintSoft,
                          onTap: () => context.push('/doctor/inventory'),
                        ),
                        _ToolTile(
                          title: 'OPD Analytics',
                          subtitle: 'Diagnosis & visit trends',
                          icon: Icons.analytics_rounded,
                          color: const Color(0xFF8B5CF6),
                          bg: AppColors.lavender,
                          badge: ref.watch(subscriptionProvider).tier.hasOpdAnalytics ? null : 'PRO',
                          onTap: () {
                            if (!ref.read(subscriptionProvider).tier.hasOpdAnalytics) {
                              showUpgradeSheet(
                                context,
                                featureName: 'OPD Analytics',
                                requiredTier: SubscriptionTier.pro,
                              );
                              return;
                            }
                            context.push('/doctor/analytics');
                          },
                        ),
                        _ToolTile(
                          title: 'Lab & Referrals',
                          subtitle: 'STAT panels & letters',
                          icon: Icons.assignment_rounded,
                          color: const Color(0xFFF59E0B),
                          bg: const Color(0xFFFEF3C7),
                          onTap: () => context.push('/doctor/orders'),
                        ),
                        _ToolTile(
                          title: 'Patient Directory',
                          subtitle: 'Charts & health records',
                          icon: Icons.people_alt_rounded,
                          color: const Color(0xFF0EA5E9),
                          bg: const Color(0xFFE0F2FE),
                          onTap: () => context.push('/doctor/patients'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today's Appointments enclosed in a single card element
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.isDark(context) ? AppColors.darkLine : AppColors.line,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            "Today's Appointments (${docPatients.length})",
                            style: AppText.h2.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/doctor/appointments'),
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                    const SizedBox(height: 6),
                    if (docPatients.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 18),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.lavender.withValues(alpha: 0.6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.event_available_rounded, size: 34, color: AppColors.primary),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No Scheduled Patients for ${currentDoc.name}',
                              style: AppText.h3.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'This doctor currently has 0 assigned patients. Parents who scan your Clinic QR code will appear here.',
                              style: AppText.muted.copyWith(fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            FilledButton.tonalIcon(
                              onPressed: () => context.go('/doctor/clinic'),
                              icon: const Icon(Icons.qr_code_rounded, size: 18),
                              label: const Text('View Clinic QR Code', style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      )
                    else
                      for (var i = 0; i < docPatients.length; i++) ...[
                        InkWell(
                          onTap: () {
                            Haptics.light();
                            context.push('/doctor/patient/${docPatients[i].id}');
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    docPatients[i].avatarPath,
                                    width: 46,
                                    height: 46,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        docPatients[i].name,
                                        style: AppText.h3.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${docPatients[i].ageDisplay} • ${docPatients[i].condition}',
                                        style: AppText.muted.copyWith(fontSize: 12.5),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.lavender.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    docPatients[i].time,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (i < docPatients.length - 1) const Divider(height: 1),
                      ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
        ),
      ),
      bottomNavigationBar:
          widget.embedded ? null : const DoctorBottomNav(currentIndex: 0),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                Haptics.light();
                onTap!();
              },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : bgColor.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark ? AppColors.darkLine : iconColor.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: AppText.h2.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: isDark ? AppColors.darkInk : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      label,
                      style: AppText.muted.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: iconColor.withValues(alpha: 0.7),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: isDark ? 0.16 : 0.08),
            isDark ? AppColors.darkSurface : Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.28 : 0.18),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Haptics.light();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -10,
                child: Icon(
                  icon,
                  size: 56,
                  color: color.withValues(alpha: isDark ? 0.09 : 0.06),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [color, color.withValues(alpha: 0.78)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(icon, color: Colors.white, size: 20),
                        ),
                        if (badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: color.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              badge!,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: color,
                                letterSpacing: 0.4,
                              ),
                            ),
                          )
                        else
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: isDark ? 0.18 : 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.north_east_rounded,
                              size: 14,
                              color: color,
                            ),
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppText.bodyBold.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.darkInk : Theme.of(context).colorScheme.onSurface,
                            height: 1.15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppText.small.copyWith(
                            fontSize: 11,
                            color: isDark ? AppColors.darkMuted : AppColors.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
