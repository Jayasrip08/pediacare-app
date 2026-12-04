import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';
import 'auth_vector_backdrop.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.role = 'parent'});

  final String role;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late bool _isParent;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _doctorEmailController = TextEditingController();
  final _doctorPinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isParent = widget.role != 'doctor';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _doctorEmailController.dispose();
    _doctorPinController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.medium();
      return;
    }

    setState(() => _loading = true);
    final email = _isParent
        ? _emailController.text.trim()
        : _doctorEmailController.text.trim();
    final password =
        _isParent ? _passwordController.text : _doctorPinController.text;
    try {
      final auth = ref.read(authRepositoryProvider);

      if (!email.contains('@')) {
        if (!_isParent) {
          showToast(context, 'Please enter your registered Doctor email address',
              error: true);
          return;
        }
        final phone = email.startsWith('+') ? email : '+91$email';
        await auth.sendOtp(phone);
        Haptics.medium();
        if (mounted) context.push('/otp', extra: phone);
        return;
      }

      final res = await auth.signInWithEmail(email, password);
      final user = res.user;
      if (user == null) {
        throw const AuthException(
            'Sign in failed. Please check your credentials.');
      }

      var profile = await auth.fetchProfile(user.id);

      if (_isParent) {
        if (profile != null && profile.role != UserRole.parent) {
          await auth.signOut();
          if (mounted) {
            showToast(
              context,
              'This account is registered as a Doctor. Switch to the Doctor tab.',
              error: true,
            );
          }
          return;
        }
        if (profile == null) {
          await auth.createParentProfile(
            uid: user.id,
            fullName: email.split('@').first,
          );
          profile = await auth.fetchProfile(user.id);
        }

        ref.read(currentUserRoleProvider.notifier).state = UserRole.parent;
        Haptics.medium();
        if (mounted) {
          showToast(context, 'Signed in successfully • Parent Portal');
          context.go('/parent/home');
        }
      } else {
        if (profile == null || profile.role != UserRole.doctor) {
          await auth.signOut();
          if (mounted) {
            showToast(
              context,
              'Access denied: This account does not have a verified Doctor role.',
              error: true,
            );
          }
          return;
        }

        final doctors = ref.read(doctorAccountsProvider);
        DoctorAccount? matchingDoc = doctors
            .where((d) =>
                d.id == user.id || d.email.toLowerCase() == email.toLowerCase())
            .firstOrNull;

        if (matchingDoc == null) {
          final newDoc = DoctorAccount(
            id: user.id,
            name: profile.fullName.startsWith('Dr.')
                ? profile.fullName
                : 'Dr. ${profile.fullName}',
            email: email,
            pin: '',
            specialty: 'Pediatrics',
            regNo: 'VERIFIED',
            phone: profile.phone ?? '',
            avatarPath: 'assets/images/avatar_doctor.png',
          );
          ref.read(doctorAccountsProvider.notifier).addDoctor(newDoc);
          matchingDoc = newDoc;
        }

        ref.read(activeDoctorIdProvider.notifier).state = matchingDoc.id;
        ref.read(currentUserRoleProvider.notifier).state = UserRole.doctor;
        Haptics.medium();
        if (mounted) {
          showToast(context, 'Signed in as ${matchingDoc.name}');
          context.go('/doctor/dashboard');
        }
      }
    } catch (e) {
      Haptics.medium();
      if (mounted) {
        final msg = errorMessage(e);
        final lower = msg.toLowerCase();
        if (!_isParent) {
          final matchingDoc = ref
              .read(doctorAccountsProvider)
              .where((d) =>
                  d.email.toLowerCase() == email.toLowerCase() &&
                  d.pin == password.trim())
              .firstOrNull;
          if (matchingDoc != null) {
            ref.read(activeDoctorIdProvider.notifier).state = matchingDoc.id;
            ref.read(currentUserRoleProvider.notifier).state =
                UserRole.doctor;
            showToast(context, 'Signed in as ${matchingDoc.name}');
            context.go('/doctor/dashboard');
          } else {
            showToast(
              context,
              lower.contains('email not confirmed') ||
                      lower.contains('invalid')
                  ? 'Invalid doctor email or password. Please check your credentials.'
                  : msg,
              error: true,
            );
          }
        } else if (lower.contains('email not confirmed')) {
          _showUnconfirmedEmailDialog(email);
        } else {
          showToast(context, msg, error: true);
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showUnconfirmedEmailDialog(String email) async {
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Email Not Confirmed', style: AppText.h2),
        content: Text(
          'Your account ($email) has not been confirmed yet.\n\n'
          'Check your spam folder, tap Resend below, or disable "Confirm email" in your Supabase Auth settings for instant sign-in.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Resend Email'),
          ),
        ],
      ),
    );
    if (send == true && mounted) {
      try {
        await ref.read(authRepositoryProvider).resendSignupConfirmation(email);
        if (mounted) {
          showToast(context, 'Confirmation email resent to $email');
        }
      } catch (e) {
        if (mounted) {
          showToast(context, errorMessage(e), error: true);
        }
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _loading = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      final res = await auth.signInWithGoogle();
      final user = res.user;
      if (user == null) {
        throw const AuthException('Google Sign-In did not return a user.');
      }
      final profile = await auth.fetchProfile(user.id);
      final role = profile?.role ?? UserRole.parent;
      ref.read(currentUserRoleProvider.notifier).state = role;
      if (role == UserRole.doctor) {
        ref.read(activeDoctorIdProvider.notifier).state = user.id;
      }
      Haptics.medium();
      if (mounted) {
        showToast(context, 'Signed in with Google successfully');
        context.go(role == UserRole.doctor ? '/doctor/dashboard' : '/parent/home');
      }
    } catch (e) {
      Haptics.medium();
      if (mounted) {
        showToast(context, 'Google Sign-In: ${errorMessage(e)}', error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithApple();
      Haptics.medium();
    } catch (e) {
      Haptics.medium();
      if (mounted) {
        showToast(context, 'Apple Sign-In: ${errorMessage(e)}', error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final accent =
        _isParent ? const Color(0xFF0D9488) : AppColors.primary;

    return AuthSplitScaffold(
      kind: _isParent ? AuthHeroKind.login : AuthHeroKind.doctorSignup,
      heroFraction: 0.33,
      accentColor: accent,
      heroImagePath: _isParent
          ? 'assets/images/hero_parent_home.png'
          : 'assets/images/hero_doctor_clinic.png',
      heroSubtitle: _isParent
          ? 'Warm Family Care & Growth Tracking'
          : 'Pediatric Clinic OS & OPD Management',
      onBack: () {
        Haptics.light();
        context.go('/choose-role');
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SIGN IN',
              style: AppText.h1.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isParent
                  ? 'Sign in with your parent email or phone'
                  : 'Sign in with your verified clinic email',
              style: AppText.small.copyWith(
                color: isDark ? AppColors.darkMuted : AppColors.muted,
              ),
            ),
            const SizedBox(height: 16),

            // Role Switcher Pill
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isDark ? AppColors.darkLine : AppColors.line,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _RoleSegment(
                      label: 'Parent',
                      icon: Icons.family_restroom_rounded,
                      selected: _isParent,
                      accent: const Color(0xFF0D9488),
                      onTap: () {
                        if (_isParent) return;
                        Haptics.selection();
                        setState(() => _isParent = true);
                      },
                    ),
                  ),
                  Expanded(
                    child: _RoleSegment(
                      label: 'Doctor / Clinic',
                      icon: Icons.medical_services_rounded,
                      selected: !_isParent,
                      accent: AppColors.primary,
                      onTap: () {
                        if (!_isParent) return;
                        Haptics.selection();
                        setState(() => _isParent = false);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _isParent
                  ? Column(
                      key: const ValueKey('parent_fields'),
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email or Phone Number',
                            hintText: 'Yourname@gmail.com or Phone',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter email or phone'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Enter password'
                              : null,
                        ),
                      ],
                    )
                  : Column(
                      key: const ValueKey('doctor_fields'),
                      children: [
                        TextFormField(
                          controller: _doctorEmailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Doctor Email Address',
                            hintText: 'doctor@clinic.com',
                            prefixIcon: Icon(Icons.medical_services_outlined),
                          ),
                          validator: (v) {
                            final val = v?.trim() ?? '';
                            if (val.isEmpty) return 'Enter doctor email';
                            if (!val.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _doctorPinController,
                          obscureText: _obscure,
                          keyboardType: TextInputType.visiblePassword,
                          decoration: InputDecoration(
                            labelText: 'Password / 6-Digit PIN',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Enter password or PIN'
                              : null,
                        ),
                      ],
                    ),
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final email = (_isParent
                          ? _emailController.text
                          : _doctorEmailController.text)
                      .trim();
                  if (!email.contains('@')) {
                    showToast(context, 'Enter your email address first',
                        error: true);
                    return;
                  }
                  try {
                    await Supabase.instance.client.auth
                        .resetPasswordForEmail(email);
                    if (mounted) {
                      showToast(
                          context, 'Password reset link sent to $email');
                    }
                  } catch (e) {
                    if (mounted) {
                      showToast(context, errorMessage(e), error: true);
                    }
                  }
                },
                child: Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            AuthGradientButton(
              label: _isParent ? 'Sign in' : 'Sign in to Clinic',
              loading: _loading,
              colors: _isParent
                  ? const [Color(0xFF0D9488), Color(0xFF0284C7)]
                  : const [Color(0xFF4F46E5), Color(0xFF0284C7)],
              onPressed: _handleLogin,
            ),
            const SizedBox(height: 18),

            if (_isParent) ...[
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Or continue with',
                style: AppText.small.copyWith(
                  color: isDark ? AppColors.darkMuted : AppColors.muted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SocialActionTile(
                      assetPath: 'assets/images/google_logo.png',
                      label: 'Google',
                      onTap: _loading ? null : _handleGoogleSignIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SocialActionTile(
                      assetPath: 'assets/images/apple_logo.png',
                      tintColor: isDark ? Colors.white : Colors.black,
                      label: 'Apple',
                      onTap: _loading ? null : _handleAppleSignIn,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: AppText.body.copyWith(
                      color: isDark ? AppColors.darkMuted : AppColors.muted,
                      fontSize: 13.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Haptics.light();
                      context.go('/register');
                    },
                    child: Text(
                      'Sign Up',
                      style: TextStyle(
                        color: accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'New doctor or clinic? ',
                    style: AppText.body.copyWith(
                      color: isDark ? AppColors.darkMuted : AppColors.muted,
                      fontSize: 13.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Haptics.light();
                      context.go('/doctor/register');
                    },
                    child: Text(
                      'Register Clinic',
                      style: TextStyle(
                        color: accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Protected by Role-Based Access Control & Supabase RLS',
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(
                fontSize: 11,
                color: isDark ? AppColors.darkMuted : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSegment extends StatelessWidget {
  const _RoleSegment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.white70 : AppColors.muted),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : (isDark ? Colors.white70 : AppColors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialActionTile extends StatelessWidget {
  const _SocialActionTile({
    required this.assetPath,
    required this.label,
    required this.onTap,
    this.tintColor,
  });

  final String assetPath;
  final String label;
  final VoidCallback? onTap;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkLine : AppColors.line,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                assetPath,
                width: 20,
                height: 20,
                color: tintColor,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
