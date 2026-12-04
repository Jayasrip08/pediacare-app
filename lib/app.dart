import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'providers.dart';

class PediaCareApp extends ConsumerWidget {
  const PediaCareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;
    return MaterialApp.router(
      title: 'PediaCare',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: mode,
      scrollBehavior: const _SmoothScrollBehavior(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Enforce authentic mobile viewport constraint across desktop/web
        return ColoredBox(
          color: isDark ? const Color(0xFF060911) : const Color(0xFFF1F5F9),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ClipRect(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shown when SUPABASE_URL / SUPABASE_ANON_KEY were not provided at build time.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.settings_suggest_rounded, size: 56, color: AppColors.orange),
                const SizedBox(height: 16),
                Text('Supabase is not configured', style: AppText.h1, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  'Run the app with\n--dart-define-from-file=env.json\n(see env.example.json and README).',
                  style: AppText.muted,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}
