import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';
import 'auth_vector_backdrop.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.medium();
      return;
    }
    setState(() => _loading = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final res = await auth.signUpWithEmail(email, password);
      if (res.session == null) {
        Haptics.medium();
        if (mounted) {
          showToast(
            context,
            'Account created! Please confirm your email, then sign in.',
          );
          context.go('/login?role=parent');
        }
        return;
      }
      final uid = res.user?.id ?? ref.read(userIdProvider);
      if (uid != null) {
        await auth.createParentProfile(
          uid: uid,
          fullName: _nameController.text.trim(),
        );
      }
      ref.read(currentUserRoleProvider.notifier).state = UserRole.parent;
      Haptics.medium();
      if (mounted) {
        showToast(context, 'Account created successfully!');
        context.go('/parent/home');
      }
    } catch (e) {
      Haptics.medium();
      if (mounted) {
        showToast(context, errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    const accent = Color(0xFF0D9488);

    return AuthSplitScaffold(
      kind: AuthHeroKind.signup,
      heroFraction: 0.30,
      accentColor: accent,
      heroImagePath: 'assets/images/hero_parent_home.png',
      heroSubtitle: 'Warm Home-First Child Care & Alerts',
      onBack: () {
        Haptics.light();
        context.go('/login?role=parent');
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SIGN UP',
              style: AppText.h1.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track vaccines, WHO growth & clinic visits in one place',
              style: AppText.small.copyWith(
                color: isDark ? AppColors.darkMuted : AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),

            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your full name' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                hintText: 'Yourname@gmail.com',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (v) =>
                  v == null || !v.contains('@') ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) => v == null || v.trim().length < 10
                  ? 'Enter valid phone number'
                  : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _passwordController,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Strong Password (min 8 characters)',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: validateStrongPassword,
            ),
            PasswordStrengthMeter(password: _passwordController.text),
            const SizedBox(height: 20),

            AuthGradientButton(
              label: 'Create Parent Account',
              loading: _loading,
              colors: const [Color(0xFF0D9488), Color(0xFF0284C7)],
              onPressed: _handleSignUp,
            ),
            const SizedBox(height: 18),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: AppText.body.copyWith(
                    color: isDark ? AppColors.darkMuted : AppColors.muted,
                    fontSize: 13.5,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Haptics.light();
                    context.go('/login?role=parent');
                  },
                  child: const Text(
                    'Sign in',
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
        ),
      ),
    );
  }
}
