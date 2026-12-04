import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/choose_role_screen.dart';
import '../features/auth/doctor_register_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/onboarding_flow_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/doctor/chat_screens.dart';
import '../features/doctor/followups_screen.dart';
import '../features/doctor/lab_referral_screen.dart';
import '../features/doctor/opd_analytics_screen.dart';
import '../features/doctor/opd_queue_screen.dart';
import '../features/doctor/patient_detail_screen.dart';
import '../features/doctor/pediatric_calc_screen.dart';
import '../features/doctor/prescribe_screen.dart';
import '../features/doctor/vaccine_inventory_screen.dart';
import '../features/parent/add_child_screen.dart';
import '../features/parent/appointment_confirmed_screen.dart';
import '../features/parent/book_appointment_screen.dart';
import '../features/parent/emergency_screen.dart';
import '../features/parent/join_clinic_screen.dart';
import '../features/parent/med_tracker_screen.dart';
import '../features/parent/milestones_screen.dart';
import '../features/parent/profile_screen.dart';
import '../features/parent/select_doctor_screen.dart';
import '../features/parent/symptom_checker_screen.dart';
import '../features/parent/thin_screens.dart';
import '../features/parent/vaccine_tracker_screen.dart';
import '../features/parent/visits_screen.dart';
import '../features/shared/prescription_screen.dart';
import '../features/shared/subscription_screen.dart';
import '../features/shared/swipe_portal_shell.dart';
import '../models/models.dart';
import '../providers.dart';

/// Keeps GoRouter in sync with auth, role, and profile state.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref.listen<UserRole?>(currentUserRoleProvider, (_, __) => notifyListeners());
    _ref.listen<String>(activeDoctorIdProvider, (_, __) => notifyListeners());
    _ref.listen<String?>(userIdProvider, (_, __) => notifyListeners());
    _ref.listen<AsyncValue<Profile?>>(profileProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;

  String? redirect(GoRouterState state) {
    final loc = state.matchedLocation;
    final userRole = _ref.read(currentUserRoleProvider);
    final uid = _ref.read(userIdProvider);
    final remoteRole = uid != null ? _ref.read(profileProvider).valueOrNull?.role : null;
    final effectiveRole = remoteRole ?? userRole;

    final isPublicRoute = loc == '/splash' ||
        loc == '/onboarding' ||
        loc == '/choose-role' ||
        loc == '/login' ||
        loc == '/register' ||
        loc == '/doctor/register' ||
        loc == '/otp';

    // 0. Public routes are always accessible for auth & registration flows
    if (isPublicRoute) {
      return null;
    }

    final activeDocId = _ref.read(activeDoctorIdProvider);
    final hasLocalDoctorSession =
        effectiveRole == UserRole.doctor && activeDocId.isNotEmpty;

    // 1. Require active Supabase session on all protected routes
    //    (unless a verified local dev doctor session is active)
    if (uid == null && !hasLocalDoctorSession) {
      return '/choose-role';
    }

    // 2. Strict RBAC: Doctor Role Enforcement
    if (effectiveRole == UserRole.doctor) {
      // Doctor is strictly forbidden from accessing Parent portals
      if (loc.startsWith('/parent') || loc == '/') {
        return '/doctor/dashboard';
      }
      return null;
    }

    // 3. Strict RBAC: Parent Role Enforcement
    if (effectiveRole == UserRole.parent) {
      // Parent is strictly forbidden from accessing Doctor clinical portals
      if (loc.startsWith('/doctor') || loc == '/') {
        return '/parent/home';
      }
      return null;
    }

    return '/choose-role';
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => refresh.redirect(state),
    routes: [
      // 1. Splash Screen
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),

      // 2, 3, 4. Onboarding Flow (3 slides)
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingFlowScreen()),

      // 5. Choose Your Role
      GoRoute(path: '/choose-role', builder: (_, __) => const ChooseRoleScreen()),

      // 6. Role-specific Login Screen (Parent & Doctor)
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginScreen(
          role: state.uri.queryParameters['role'] ?? 'parent',
        ),
      ),

      // 7. Create Parent Account
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      // Phone OTP
      GoRoute(
        path: '/otp',
        builder: (_, state) => OtpScreen(phone: (state.extra as String?) ?? ''),
      ),

      // Parent Swipeable 4-Tab Shell (Home, Visits, Children Hub, Records)
      ShellRoute(
        builder: (context, state, _) => ParentSwipeShell(
          initialIndex:
              ParentSwipeShell.indexForLocation(state.matchedLocation),
        ),
        routes: [
          GoRoute(
            path: '/parent/home',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/parent/appointments',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/parent/add-child',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/parent/records',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
        ],
      ),

      // Parent Chat with Clinic / Pediatrician
      GoRoute(
        path: '/parent/chat',
        builder: (_, __) => const ParentChatScreen(),
      ),

      // Explicit Add Child Form (when clicking Add Child button)
      GoRoute(
        path: '/parent/child/add',
        builder: (_, __) => const AddChildScreen(forceAddForm: true),
      ),

      // 10. Book Appointment - Select Department
      GoRoute(path: '/parent/book', builder: (_, __) => const BookAppointmentScreen()),

      // 11. Select Doctor
      GoRoute(
        path: '/parent/select-doctor',
        builder: (_, state) => SelectDoctorScreen(
          department: state.uri.queryParameters['dept'] ?? 'Pediatrics',
        ),
      ),

      // 12. Appointment Confirmed
      GoRoute(
        path: '/parent/appointment-confirmed',
        builder: (_, state) => AppointmentConfirmedScreen(
          doctorName: state.uri.queryParameters['doc'] ?? 'Pediatrician',
          specialty: state.uri.queryParameters['spec'] ?? 'Pediatrician',
        ),
      ),

      // Doctor Swipeable 4-Tab Shell (Dashboard, Patients, Visits, Clinic)
      ShellRoute(
        builder: (context, state, _) => DoctorSwipeShell(
          initialIndex:
              DoctorSwipeShell.indexForLocation(state.matchedLocation),
        ),
        routes: [
          GoRoute(
            path: '/doctor/dashboard',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/doctor/patients',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/doctor/appointments',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/doctor/clinic',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
        ],
      ),

      // 14. Patient Details
      GoRoute(
        path: '/doctor/patient/:childId',
        builder: (_, state) => PatientDetailScreen(
          childId: state.pathParameters['childId']!,
          appointmentId: state.uri.queryParameters['appt'],
        ),
        routes: [
          GoRoute(
            path: 'prescribe',
            builder: (_, state) => PrescribeScreen(
              childId: state.pathParameters['childId']!,
              appointmentId: state.uri.queryParameters['appt'],
            ),
          ),
        ],
      ),

      // Parent Additional Screens (Vaccines, Growth, Visits)
      GoRoute(path: '/parent/vaccines', builder: (_, __) => const VaccineTrackerScreen()),
      GoRoute(path: '/parent/growth', builder: (_, __) => const ParentGrowthScreen()),
      GoRoute(path: '/parent/visits', builder: (_, __) => const ParentVisitsScreen()),
      GoRoute(path: '/parent/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/parent/join-clinic', builder: (_, __) => const JoinClinicScreen()),
      GoRoute(path: '/parent/med-tracker', builder: (_, __) => const MedTrackerScreen()),
      GoRoute(path: '/parent/symptom-checker', builder: (_, __) => const SymptomCheckerScreen()),
      GoRoute(path: '/parent/milestones', builder: (_, __) => const MilestonesScreen()),
      GoRoute(path: '/parent/emergency', builder: (_, __) => const EmergencyScreen()),

      // Doctor Additional Screens
      GoRoute(path: '/doctor/register', builder: (_, __) => const DoctorRegisterScreen()),
      GoRoute(path: '/doctor/followups', builder: (_, __) => const FollowUpsScreen()),
      GoRoute(path: '/doctor/chat', builder: (_, __) => const ChatInboxScreen()),
      GoRoute(path: '/doctor/queue', builder: (_, __) => const OpdQueueScreen()),
      GoRoute(path: '/doctor/calc', builder: (_, __) => const PediatricCalcScreen()),
      GoRoute(path: '/doctor/inventory', builder: (_, __) => const VaccineInventoryScreen()),
      GoRoute(path: '/doctor/analytics', builder: (_, __) => const OpdAnalyticsScreen()),
      GoRoute(path: '/doctor/orders', builder: (_, __) => const LabReferralScreen()),
      GoRoute(
        path: '/doctor/chat/:childId',
        builder: (_, state) => DoctorChatScreen(childId: state.pathParameters['childId']!),
      ),

      // Shared
      GoRoute(
        path: '/prescription/:id',
        builder: (_, state) => PrescriptionScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/subscription',
        builder: (_, __) => const SubscriptionScreen(),
      ),
    ],
  );
});
