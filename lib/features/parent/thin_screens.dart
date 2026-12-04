import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../shared/chat_thread_view.dart';
import '../shared/growth_view.dart';
import '../shared/records_view.dart';
import '../shared/vaccines_view.dart';
import 'child_scope.dart';
import 'parent_bottom_nav.dart';

class ParentVaccinesScreen extends StatelessWidget {
  const ParentVaccinesScreen({super.key});

  @override
  Widget build(BuildContext context) => ChildScope(
        title: 'Vaccine tracker',
        builder: (_, child) => VaccinesView(childId: child.id),
      );
}

class ParentGrowthScreen extends StatelessWidget {
  const ParentGrowthScreen({super.key});

  @override
  Widget build(BuildContext context) => ChildScope(
        title: 'Growth',
        builder: (_, child) => GrowthView(key: ValueKey(child.id), child: child),
      );
}

class ParentRecordsScreen extends StatelessWidget {
  const ParentRecordsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) => ChildScope(
        title: 'Reports & documents',
        builder: (_, child) => RecordsView(childId: child.id),
        bottomNavigationBar:
            embedded ? null : const ParentBottomNav(currentIndex: 3),
      );
}

class ParentChatScreen extends ConsumerStatefulWidget {
  const ParentChatScreen({super.key});

  @override
  ConsumerState<ParentChatScreen> createState() => _ParentChatScreenState();
}

class _ParentChatScreenState extends ConsumerState<ParentChatScreen> {
  String? _selectedDoctorId;

  @override
  Widget build(BuildContext context) {
    final allDoctors = ref.watch(doctorAccountsProvider);
    final isDark = AppColors.isDark(context);

    return ChildScope(
      title: 'Doctor chat',
      builder: (context, child) {
        final clinic = ref.watch(childClinicProvider(child.id));
        return AsyncValueView<Clinic?>(
          value: clinic,
          onRetry: () => ref.invalidate(childClinicProvider(child.id)),
          data: (c) {
            if (c == null) {
              return EmptyState(
                icon: Icons.qr_code_scanner_rounded,
                title: 'Connect your clinic',
                message: 'Scan the QR code at your pediatrician’s clinic to chat with the doctor.',
                actionLabel: 'Scan clinic QR',
                onAction: () => context.push('/parent/join-clinic'),
              );
            }

            final clinicDoctors = allDoctors
                .where((d) => d.clinicId == c.id || d.id == c.doctorId)
                .toList();
            final doctors = clinicDoctors.isNotEmpty ? clinicDoctors : allDoctors;
            final selectedDoc = doctors
                    .where((d) => d.id == _selectedDoctorId)
                    .firstOrNull ??
                doctors.firstOrNull;

            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColors.darkLine : AppColors.line,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, Color(0xFF0EA5E9)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  style: AppText.bodyBold.copyWith(fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: AppColors.mint,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        selectedDoc != null
                                            ? '${selectedDoc.name} • ${selectedDoc.specialty}'
                                            : 'Active Clinic • ${c.department.displayName}',
                                        style: AppText.small.copyWith(fontSize: 11.5),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (doctors.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: doctors.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final doc = doctors[i];
                              final active = doc.id == selectedDoc?.id;
                              return ChoiceChip(
                                label: Text(
                                  doc.name,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                                    color: active
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                selected: active,
                                selectedColor: AppColors.primary,
                                backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF3F6FB),
                                side: BorderSide(
                                  color: active
                                      ? AppColors.primary
                                      : (isDark ? AppColors.darkLine : AppColors.line),
                                ),
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => setState(() => _selectedDoctorId = doc.id),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ChatThreadView(
                    key: ValueKey('${c.id}-${child.id}-${selectedDoc?.id ?? ''}'),
                    chatKey: ChatKey(c.id, child.id),
                    myRole: UserRole.parent,
                    recipientName: selectedDoc?.name,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
