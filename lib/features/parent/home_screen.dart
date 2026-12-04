import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';
import 'parent_bottom_nav.dart';

class ParentHomeScreen extends ConsumerStatefulWidget {
  const ParentHomeScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends ConsumerState<ParentHomeScreen> {
  void _showEditChildSheet(BuildContext context, Child child) {
    final nameCtrl = TextEditingController(text: child.name);
    final weightCtrl = TextEditingController(
      text: child.weightKg != null ? child.weightKg!.toStringAsFixed(1) : '',
    );
    final heightCtrl = TextEditingController(
      text: child.heightCm != null ? child.heightCm!.toStringAsFixed(0) : '',
    );
    final bloodCtrl = TextEditingController(text: child.bloodGroup ?? '');
    final allergyCtrl = TextEditingController(text: child.allergies ?? '');
    final formKey = GlobalKey<FormState>();

    showAppSheet<void>(
      context,
      builder: (ctx) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Child Details', style: AppText.h2),
            const SizedBox(height: 4),
            Text('Update vitals & profile for ${child.name}', style: AppText.small),
            const SizedBox(height: 14),
            TextFormField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Child Name *',
                prefixIcon: Icon(Icons.child_care_rounded),
              ),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter name' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.monitor_weight_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: heightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Height (cm)',
                      prefixIcon: Icon(Icons.height_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: bloodCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Blood Group',
                      hintText: 'e.g. O+',
                      prefixIcon: Icon(Icons.bloodtype_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: allergyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Allergies',
                      hintText: 'e.g. None',
                      prefixIcon: Icon(Icons.warning_amber_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'Save Child Details',
              icon: Icons.check_rounded,
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final w = double.tryParse(weightCtrl.text.trim());
                final h = double.tryParse(heightCtrl.text.trim());
                final bg = bloodCtrl.text.trim();
                final al = allergyCtrl.text.trim();
                final updated = child.copyWith(
                  name: nameCtrl.text.trim(),
                  weightKg: w ?? child.weightKg,
                  heightCm: h ?? child.heightCm,
                  bloodGroup: bg.isEmpty ? null : bg,
                  allergies: al.isEmpty ? null : al,
                );
                ref.read(localChildrenProvider.notifier).updateChild(updated);
                ref.invalidate(childrenProvider);
                Navigator.pop(ctx);
                showToast(context, 'Updated details for ${updated.name}');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChildPicker(BuildContext context) {
    final List<Child> children = ref.watch(childrenProvider).valueOrNull ?? ref.watch(localChildrenProvider);
    final selectedId = ref.watch(selectedChildIdProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Child Profile',
                      style: AppText.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/parent/child/add');
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Child', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (children.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.child_care_rounded, size: 40, color: AppColors.muted),
                          const SizedBox(height: 8),
                          Text('No child profiles found', style: AppText.h3.copyWith(color: Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 4),
                          const Text('Add your child to start tracking health records.', style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  )
                else
                  ...children.map((c) {
                  final isSelected = c.id == selectedId;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.lavender.withValues(alpha: 0.6) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Theme.of(context).dividerColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: isSelected ? AppColors.primary : Theme.of(context).dividerColor,
                        child: Text(
                          c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      title: Text(
                        c.name,
                        style: AppText.h3.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        '${c.age} • ${c.gender[0].toUpperCase()}${c.gender.substring(1)}${c.bloodGroup != null ? ' • ${c.bloodGroup}' : ''}${c.weightKg != null ? ' • ${c.weightKg} kg' : ''}',
                        style: AppText.muted.copyWith(fontSize: 12),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 24)
                          : null,
                      onTap: () {
                        Haptics.selection();
                        ref.read(selectedChildIdProvider.notifier).state = c.id;
                        Navigator.pop(ctx);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNotificationsSheet(BuildContext context, Appointment? upcomingAppt) {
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
                  Text('Notifications & Alerts', style: AppText.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                  if (upcomingAppt != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(8)),
                      child: const Text('1 New', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (upcomingAppt != null)
                _buildNotificationItem(
                  icon: Icons.event_available_rounded,
                  iconColor: AppColors.mint,
                  title: 'Upcoming Consultation',
                  subtitle: '${upcomingAppt.doctorName ?? "Pediatrician Checkup"} is confirmed for ${fmtDayDate(upcomingAppt.scheduledAt)} at ${fmtTime(upcomingAppt.scheduledAt)}.',
                  time: 'Confirmed',
                  onTap: () {
                    Navigator.pop(ctx);
                    context.go('/parent/appointments');
                  },
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.notifications_none_rounded, size: 40, color: AppColors.muted),
                        const SizedBox(height: 8),
                        Text('No New Notifications', style: AppText.h3.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 4),
                        const Text('You will be alerted about upcoming visits and vaccine schedules here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem({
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
    final selectedChildAsync = ref.watch(selectedChildProvider);
    final allChildren = ref.watch(childrenProvider).valueOrNull ?? const [];
    final currentChild = selectedChildAsync.valueOrNull ?? (allChildren.isNotEmpty ? allChildren.first : null);
    final apptsAsync = currentChild != null ? ref.watch(childAppointmentsProvider(currentChild.id)) : null;
    final upcomingAppt = apptsAsync?.valueOrNull?.where((a) => a.isUpcoming).firstOrNull;
    final rxAsync = currentChild != null ? ref.watch(prescriptionsProvider(currentChild.id)) : null;
    final activeRx = rxAsync?.valueOrNull?.firstOrNull;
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
                onPressed: () => _showNotificationsSheet(context, upcomingAppt),
              ),
              if (upcomingAppt != null)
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
                22,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E40AF), AppColors.primary, Color(0xFF0EA5E9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(
                    size: 46,
                    showName: true,
                    light: true,
                    subtitle: 'PARENT CARE PORTAL',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          currentChild != null ? Icons.child_care_rounded : Icons.family_restroom_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            currentChild != null
                                ? 'Active Child: ${currentChild.name}'
                                : 'No active child selected',
                            style: AppText.small.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
              leading: const IconBadge(icon: Icons.chat_bubble_outline_rounded, color: AppColors.orange, size: 38),
              title: Text('Message Doctor', style: AppText.bodyBold),
              subtitle: Text('Direct chat with your pediatrician', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/parent/chat');
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.qr_code_scanner_rounded, color: AppColors.primary, size: 38),
              title: Text('Join a Clinic', style: AppText.bodyBold),
              subtitle: Text('Scan clinic QR or enter join code', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/parent/join-clinic');
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.show_chart_rounded, color: AppColors.mint, size: 38),
              title: Text('Growth Charts', style: AppText.bodyBold),
              subtitle: Text('Weight, height & WHO percentiles', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/parent/growth');
              },
            ),
            ListTile(
              leading: const IconBadge(icon: Icons.person_outline_rounded, color: Color(0xFF0EA5E9), size: 38),
              title: Text('Parent Profile & Settings', style: AppText.bodyBold),
              subtitle: Text('Account details & preferences', style: AppText.small),
              onTap: () {
                Navigator.pop(context);
                context.push('/parent/profile');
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
              leading: const IconBadge(icon: Icons.medical_services_outlined, color: AppColors.purple, size: 38),
              title: Text('Doctor Portal Login', style: AppText.bodyBold),
              subtitle: Text('Switch to clinician account', style: AppText.small),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authRepositoryProvider).signOut();
                ref.read(currentUserRoleProvider.notifier).state = null;
                if (context.mounted) {
                  context.go('/login?role=doctor');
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
                  message: 'You can sign back in any time.',
                  confirmLabel: 'Sign out',
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                Navigator.pop(context);
                await ref.read(authRepositoryProvider).signOut();
                ref.read(currentUserRoleProvider.notifier).state = null;
                ref.invalidate(childrenProvider);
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
                          'Hello! 👋',
                          style: AppText.h1.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your children's health at a glance.",
                          style: AppText.muted.copyWith(fontSize: 13.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Parent profile avatar (Enlarged 3D Illustration)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: const Color(0xFFE0F2FE),
                      child: Image.asset(
                        'assets/images/parent_family.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Child Selector Card (Dynamic) - Soft Lavender Tint, Rounded, No rigid border
              if (currentChild == null)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => context.push('/parent/child/add'),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.lavender.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Add Your Child Profile', style: AppText.h3.copyWith(fontWeight: FontWeight.w800, fontSize: 15)),
                                const SizedBox(height: 2),
                                const Text('Track vaccinations, growth charts & digital prescriptions', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 14),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showChildPicker(context),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard
                            : AppColors.lavender.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkLine
                              : AppColors.primary.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.asset(
                                  'assets/images/avatar_child.png',
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            currentChild.name,
                                            style: AppText.h3.copyWith(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                              color: isDark ? AppColors.darkInk : Theme.of(context).colorScheme.onSurface,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (currentChild.bloodGroup != null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary.withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              currentChild.bloodGroup!,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: isDark ? AppColors.primaryLight : AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${currentChild.age} • ${currentChild.gender[0].toUpperCase()}${currentChild.gender.substring(1)}',
                                      style: AppText.muted.copyWith(
                                        fontSize: 12.5,
                                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => _showEditChildSheet(context, currentChild),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : Colors.white.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.edit_outlined,
                                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurface
                                      : Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Divider(
                            height: 1,
                            color: isDark
                                ? AppColors.darkLine
                                : AppColors.primary.withValues(alpha: 0.12),
                          ),
                          const SizedBox(height: 10),
                          _ChildVitalsStrip(child: currentChild),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),

              // Emergency SOS Quick Access Pill
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/parent/emergency'),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFFDC2626),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 14),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Emergency SOS & Pediatric First Aid',
                            style: TextStyle(
                              color: Color(0xFFB91C1C),
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFDC2626), size: 13),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Quick Actions Grid (3x2)
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 10,
                childAspectRatio: 0.80,
                children: [
                  _QuickActionTile(
                    title: 'Book\nAppointment',
                    imageAsset: 'assets/images/book_appointment.png',
                    onTap: () => context.push('/parent/book'),
                  ),
                  _QuickActionTile(
                    title: 'Medicine\nTracker',
                    imageAsset: 'assets/images/prescription_badge.png',
                    onTap: () => context.push('/parent/med-tracker'),
                  ),
                  _QuickActionTile(
                    title: 'Symptom\nChecker',
                    imageAsset: 'assets/images/teleconsult_badge.png',
                    onTap: () => context.push('/parent/symptom-checker'),
                  ),
                  _QuickActionTile(
                    title: 'Vaccination\nTracker',
                    imageAsset: 'assets/images/vaccination_badge.png',
                    onTap: () => context.push('/parent/vaccines'),
                  ),
                  _QuickActionTile(
                    title: 'Growth &\nMilestones',
                    imageAsset: 'assets/images/growth_badge.png',
                    onTap: () => context.push('/parent/milestones'),
                  ),
                  _QuickActionTile(
                    title: 'Emergency\nHotline',
                    imageAsset: 'assets/images/confirmed_badge.png',
                    onTap: () => context.push('/parent/emergency'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Upcoming Appointment Banner (Clickable to Parent Appointments)
              if (upcomingAppt != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEFF6FF), Color(0xFFF0FDF4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Upcoming Visit',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                if (upcomingAppt.tokenNo != null) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Token #${upcomingAppt.tokenNo}',
                                      style: const TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              upcomingAppt.doctorName ?? 'Pediatrician Checkup',
                              style: AppText.h3.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '${fmtDayDate(upcomingAppt.scheduledAt)} • ${fmtTime(upcomingAppt.scheduledAt)}',
                              style: AppText.muted.copyWith(fontSize: 11.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: () => context.push('/parent/appointments'),
                        child: const Text('View', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Active Dose Reminder Card (Only when active prescription exists)
              if (activeRx != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.medication_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Active Prescription',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeRx.diagnosis?.isNotEmpty == true ? activeRx.diagnosis! : 'Doctor Prescription',
                              style: AppText.h3.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Prescribed by ${activeRx.doctorName ?? "Pediatrician"}',
                              style: AppText.muted.copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: () => context.push('/parent/med-tracker'),
                        child: const Text('Track', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Next Vaccination Banner Card with 3D Vaccine Asset (Clickable to Vaccine Tracker)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/parent/vaccines'),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.lavender, AppColors.mintSoft],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Immunization',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.mint,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.mint.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Digital Card',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentChild != null ? 'Vaccine Schedule' : 'Immunization Tracker',
                                style: AppText.h2.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentChild != null
                                    ? 'Tap to check ${currentChild.name}\'s WHO / IAP vaccine milestones'
                                    : 'Add a child profile to track vaccines & due dates',
                                style: AppText.muted.copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        // 3D Syringe & Vaccine graphic (Enlarged)
                        Image.asset(
                          'assets/images/vaccination_badge.png',
                          width: 76,
                          height: 76,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
        ),
      ),
      bottomNavigationBar:
          widget.embedded ? null : const ParentBottomNav(currentIndex: 0),
    );
  }
}

class _ChildVitalsStrip extends StatelessWidget {
  const _ChildVitalsStrip({required this.child});

  final Child child;

  @override
  Widget build(BuildContext context) {
    final hasAllergy = child.allergies != null &&
        child.allergies!.trim().isNotEmpty &&
        child.allergies!.trim().toLowerCase() != 'none';
    final bmi = (child.weightKg != null &&
            child.heightCm != null &&
            child.heightCm! > 0)
        ? child.weightKg! / ((child.heightCm! / 100) * (child.heightCm! / 100))
        : null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _VitalChip(
            icon: Icons.monitor_weight_outlined,
            label: 'Weight',
            value: child.weightKg != null
                ? '${child.weightKg!.toStringAsFixed(1)} kg'
                : 'Not set',
            color: AppColors.primary,
            bg: AppColors.primarySoft,
          ),
          const SizedBox(width: 8),
          _VitalChip(
            icon: Icons.height_rounded,
            label: 'Height',
            value: child.heightCm != null
                ? '${child.heightCm!.toStringAsFixed(0)} cm'
                : 'Not set',
            color: AppColors.mint,
            bg: AppColors.mintSoft,
          ),
          if (bmi != null) ...[
            const SizedBox(width: 8),
            _VitalChip(
              icon: Icons.speed_rounded,
              label: 'BMI',
              value: bmi.toStringAsFixed(1),
              color: AppColors.purple,
              bg: AppColors.lavender,
            ),
          ],
          if (hasAllergy) ...[
            const SizedBox(width: 8),
            _VitalChip(
              icon: Icons.warning_amber_rounded,
              label: 'Allergy',
              value: child.allergies!,
              color: AppColors.danger,
              bg: AppColors.dangerSoft,
            ),
          ],
        ],
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  const _VitalChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isDark ? AppColors.darkLine : color.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            '$label: ',
            style: AppText.small.copyWith(
              color: isDark ? AppColors.darkMuted : AppColors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
          Text(
            value,
            style: AppText.small.copyWith(
              color: isDark ? AppColors.darkInk : Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.title,
    required this.imageAsset,
    required this.onTap,
  });

  final String title;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                imageAsset,
                width: 64,
                height: 64,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyBold.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkInk : Theme.of(context).colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
