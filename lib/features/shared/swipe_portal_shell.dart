import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../doctor/appointments_screen.dart';
import '../doctor/clinic_screen.dart';
import '../doctor/dashboard_screen.dart';
import '../doctor/patients_screen.dart';
import '../parent/add_child_screen.dart';
import '../parent/appointments_screen.dart';
import '../parent/home_screen.dart';
import '../parent/parent_bottom_nav.dart';
import '../parent/thin_screens.dart';

class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});
  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _ShellTab implements NavBarTabItem {
  const _ShellTab({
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

class ParentSwipeShell extends StatefulWidget {
  const ParentSwipeShell({super.key, required this.initialIndex});

  final int initialIndex;

  static int indexForLocation(String loc) {
    if (loc.startsWith('/parent/appointments')) return 1;
    if (loc.startsWith('/parent/add-child')) return 2;
    if (loc.startsWith('/parent/records')) return 3;
    return 0;
  }

  @override
  State<ParentSwipeShell> createState() => _ParentSwipeShellState();
}

class _ParentSwipeShellState extends State<ParentSwipeShell> {
  late final PageController _pageCtrl;
  late int _currentIndex;
  bool _programmaticJump = false;

  static const _tabs = <_ShellTab>[
    _ShellTab(
      label: 'PediaCare',
      route: '/parent/home',
      isBrandLogo: true,
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _ShellTab(
      label: 'Visits',
      route: '/parent/appointments',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    _ShellTab(
      label: 'Children',
      route: '/parent/add-child',
      icon: Icons.child_care_outlined,
      activeIcon: Icons.child_care_rounded,
    ),
    _ShellTab(
      label: 'Records',
      route: '/parent/records',
      icon: Icons.description_outlined,
      activeIcon: Icons.description_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageCtrl = PageController(initialPage: widget.initialIndex);
  }

  @override
  void didUpdateWidget(covariant ParentSwipeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != _currentIndex && _pageCtrl.hasClients) {
      _currentIndex = widget.initialIndex;
      _programmaticJump = true;
      _pageCtrl
          .animateToPage(
            widget.initialIndex,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
        if (mounted) _programmaticJump = false;
      });
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _onTapTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _programmaticJump = true;
    _pageCtrl
        .animateToPage(
          index,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
      if (mounted) _programmaticJump = false;
    });
    context.go(_tabs[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageCtrl,
        onPageChanged: (i) {
          setState(() => _currentIndex = i);
          if (!_programmaticJump) {
            Haptics.selection();
            context.go(_tabs[i].route);
          }
        },
        children: const [
          _KeepAlivePage(child: ParentHomeScreen(embedded: true)),
          _KeepAlivePage(child: ParentAppointmentsScreen(embedded: true)),
          _KeepAlivePage(child: AddChildScreen(embedded: true)),
          _KeepAlivePage(child: ParentRecordsScreen(embedded: true)),
        ],
      ),
      bottomNavigationBar: ModernPediatricBottomBar(
        currentIndex: _currentIndex,
        pageListenable: _pageCtrl,
        items: _tabs,
        onTap: _onTapTab,
      ),
    );
  }
}

class DoctorSwipeShell extends StatefulWidget {
  const DoctorSwipeShell({super.key, required this.initialIndex});

  final int initialIndex;

  static int indexForLocation(String loc) {
    if (loc.startsWith('/doctor/patients')) return 1;
    if (loc.startsWith('/doctor/appointments')) return 2;
    if (loc.startsWith('/doctor/clinic')) return 3;
    return 0;
  }

  @override
  State<DoctorSwipeShell> createState() => _DoctorSwipeShellState();
}

class _DoctorSwipeShellState extends State<DoctorSwipeShell> {
  late final PageController _pageCtrl;
  late int _currentIndex;
  bool _programmaticJump = false;

  static const _tabs = <_ShellTab>[
    _ShellTab(
      label: 'PediaCare',
      route: '/doctor/dashboard',
      isBrandLogo: true,
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    _ShellTab(
      label: 'Patients',
      route: '/doctor/patients',
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    _ShellTab(
      label: 'Visits',
      route: '/doctor/appointments',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    _ShellTab(
      label: 'Clinic',
      route: '/doctor/clinic',
      icon: Icons.local_hospital_outlined,
      activeIcon: Icons.local_hospital_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageCtrl = PageController(initialPage: widget.initialIndex);
  }

  @override
  void didUpdateWidget(covariant DoctorSwipeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != _currentIndex && _pageCtrl.hasClients) {
      _currentIndex = widget.initialIndex;
      _programmaticJump = true;
      _pageCtrl
          .animateToPage(
            widget.initialIndex,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
        if (mounted) _programmaticJump = false;
      });
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _onTapTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _programmaticJump = true;
    _pageCtrl
        .animateToPage(
          index,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
      if (mounted) _programmaticJump = false;
    });
    context.go(_tabs[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageCtrl,
        onPageChanged: (i) {
          setState(() => _currentIndex = i);
          if (!_programmaticJump) {
            Haptics.selection();
            context.go(_tabs[i].route);
          }
        },
        children: const [
          _KeepAlivePage(child: DoctorDashboardScreen(embedded: true)),
          _KeepAlivePage(child: PatientsScreen(embedded: true)),
          _KeepAlivePage(child: DoctorAppointmentsScreen(embedded: true)),
          _KeepAlivePage(child: ClinicScreen(embedded: true)),
        ],
      ),
      bottomNavigationBar: ModernPediatricBottomBar(
        currentIndex: _currentIndex,
        pageListenable: _pageCtrl,
        items: _tabs,
        onTap: _onTapTab,
      ),
    );
  }
}
