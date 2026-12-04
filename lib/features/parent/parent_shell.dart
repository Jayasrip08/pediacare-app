import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets.dart';

class ParentShell extends StatelessWidget {
  const ParentShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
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
              destinations: const [
                NavigationDestination(
                    icon: Opacity(opacity: 0.72, child: PediaCareTwinLogo(size: 22)),
                    selectedIcon: PediaCareTwinLogo(size: 24),
                    label: 'PediaCare'),
                NavigationDestination(
                    icon: Icon(Icons.vaccines_outlined),
                    selectedIcon: Icon(Icons.vaccines_rounded),
                    label: 'Vaccines'),
                NavigationDestination(
                    icon: Icon(Icons.show_chart_rounded),
                    selectedIcon: Icon(Icons.stacked_line_chart_rounded),
                    label: 'Growth'),
                NavigationDestination(
                    icon: Icon(Icons.event_note_outlined),
                    selectedIcon: Icon(Icons.event_note_rounded),
                    label: 'Visits'),
                NavigationDestination(
                    icon: Icon(Icons.chat_bubble_outline_rounded),
                    selectedIcon: Icon(Icons.chat_bubble_rounded),
                    label: 'Chat'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
