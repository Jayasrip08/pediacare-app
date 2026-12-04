import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets.dart';
import '../../providers.dart';

class DoctorShell extends ConsumerWidget {
  const DoctorShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread =
        ref.watch(doctorStatsProvider).valueOrNull?.unreadMessages ?? 0;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            color: Colors.white,
            child: shell,
          ),
        ),
      ),
      bottomNavigationBar: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            color: Colors.white,
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                const NavigationDestination(
                    icon: Opacity(opacity: 0.72, child: PediaCareTwinLogo(size: 22)),
                    selectedIcon: PediaCareTwinLogo(size: 24),
                    label: 'PediaCare'),
                const NavigationDestination(
                    icon: Icon(Icons.groups_outlined),
                    selectedIcon: Icon(Icons.groups_rounded),
                    label: 'Patients'),
                const NavigationDestination(
                    icon: Icon(Icons.event_repeat_outlined),
                    selectedIcon: Icon(Icons.event_repeat_rounded),
                    label: 'Follow-ups'),
                NavigationDestination(
                  icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.chat_bubble_outline_rounded)),
                  selectedIcon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.chat_bubble_rounded)),
                  label: 'Chat',
                ),
                const NavigationDestination(
                    icon: Icon(Icons.local_hospital_outlined),
                    selectedIcon: Icon(Icons.local_hospital_rounded),
                    label: 'Clinic'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
