import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../parent/parent_bottom_nav.dart';

class DoctorBottomNav extends StatelessWidget {
  const DoctorBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    const items = <_DoctorTabItem>[
      _DoctorTabItem(
        label: 'PediaCare',
        route: '/doctor/dashboard',
        isBrandLogo: true,
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
      ),
      _DoctorTabItem(
        label: 'Patients',
        route: '/doctor/patients',
        icon: Icons.people_outline_rounded,
        activeIcon: Icons.people_rounded,
      ),
      _DoctorTabItem(
        label: 'Visits',
        route: '/doctor/appointments',
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
      ),
      _DoctorTabItem(
        label: 'Clinic',
        route: '/doctor/clinic',
        icon: Icons.local_hospital_outlined,
        activeIcon: Icons.local_hospital_rounded,
      ),
    ];

    return ModernPediatricBottomBar(
      currentIndex: currentIndex,
      items: items,
      onTap: (i) {
        if (i == currentIndex) return;
        context.go(items[i].route);
      },
    );
  }
}

class _DoctorTabItem implements NavBarTabItem {
  const _DoctorTabItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
    this.isBrandLogo = false,
  });

  @override
  final String label;
  @override
  final String route;
  @override
  final IconData icon;
  @override
  final IconData activeIcon;
  @override
  final bool isBrandLogo;
}
