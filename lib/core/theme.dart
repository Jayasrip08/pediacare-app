import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pediacare Design System Colors
class AppColors {
  AppColors._();

  // Primary Brand Colors (#3478ED)
  static const primary = Color(0xFF3478ED);
  static const primaryDark = Color(0xFF2460D0);
  static const primaryLight = Color(0xFF5991F2);
  static const primarySoft = Color(0xFFEFF5FF);

  // Mint Green (#36C6B0)
  static const mint = Color(0xFF36C6B0);
  static const mintSoft = Color(0xFFE8F9F6);

  // Soft Lavender (#E9EDFF)
  static const lavender = Color(0xFFE9EDFF);
  static const lavenderDark = Color(0xFF7A8CD9);

  // Clean White Surfaces (#FFFFFF) & Base
  static const bg = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF8FAFC);
  static const cardBg = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const line = Color(0xFFE2E8F0);
  static const cardBorder = Color(0xFFE8EEF5);

  // Backward-compatibility aliases
  static const orange = primary;
  static const orangeSoft = lavender;
  static const navy = primary;
  static const navyLight = primaryLight;

  // Accents & Department Colors
  static const success = mint;
  static const successSoft = mintSoft;
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const info = primary;
  static const infoSoft = lavender;

  static const cyan = Color(0xFF0EA5E9);
  static const cyanSoft = Color(0xFFE0F2FE);
  static const pink = Color(0xFFEC4899);
  static const pinkSoft = Color(0xFFFCE7F3);
  static const purple = Color(0xFF8B5CF6);
  static const purpleSoft = lavender;
  static const amber = Color(0xFFF59E0B);
  static const amberSoft = Color(0xFFFEF3C7);
  static const green = mint;
  static const greenSoft = mintSoft;

  // Dark Mode Palette
  static const darkBg = Color(0xFF0B1120);
  static const darkSurface = Color(0xFF111827);
  static const darkCard = Color(0xFF1E293B);
  static const darkLine = Color(0xFF334155);
  static const darkInk = Color(0xFFF1F5F9);
  static const darkMuted = Color(0xFF94A3B8);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}

/// Typography: Plus Jakarta Sans (Modern Healthcare Headers) + Inter (Clinical Body)
/// Base text styles leave `color` null so they automatically adapt to
/// Light and Dark themes via `Theme.of(context).textTheme`.
class AppText {
  AppText._();

  static TextStyle display = GoogleFonts.plusJakartaSans(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.18,
  );
  static TextStyle h1 = GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    height: 1.24,
  );
  static TextStyle h2 = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.28,
  );
  static TextStyle h3 = GoogleFonts.plusJakartaSans(
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.15,
    height: 1.32,
  );
  static TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    height: 1.45,
  );
  static TextStyle bodyBold = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static TextStyle muted = GoogleFonts.inter(
    fontSize: 13,
    color: const Color(0xFF7C8B9E),
    height: 1.4,
  );
  static TextStyle small = GoogleFonts.inter(
    fontSize: 12,
    color: const Color(0xFF7C8B9E),
    height: 1.35,
  );
  static TextStyle label = GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    letterSpacing: 0.9,
  );
  static TextStyle brandWordmark = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.1,
  );
}

const _smoothPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: CupertinoPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
  },
);

ThemeData? _lightThemeCache;
ThemeData? _darkThemeCache;

ThemeData buildTheme() {
  if (_lightThemeCache != null) return _lightThemeCache!;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.mint,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    error: AppColors.danger,
    outline: AppColors.line,
  );

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: w),
      );

  _lightThemeCache = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppText.h2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: AppText.muted,
      hintStyle: AppText.muted,
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.primary, 1.8),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.8),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: AppColors.lavender,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: -0.1,
          color: selected ? AppColors.primary : AppColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.primary : AppColors.muted,
          size: 24,
        );
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
      contentTextStyle: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.line,
    ),
    pageTransitionsTheme: _smoothPageTransitions,
  );
  return _lightThemeCache!;
}

ThemeData buildDarkTheme() {
  if (_darkThemeCache != null) return _darkThemeCache!;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColors.primaryLight,
    onPrimary: Colors.white,
    secondary: AppColors.mint,
    onSecondary: Colors.white,
    surface: AppColors.darkCard,
    onSurface: AppColors.darkInk,
    error: AppColors.danger,
    outline: AppColors.darkLine,
  );

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: w),
      );

  _darkThemeCache = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.darkBg,
    cardColor: AppColors.darkCard,
    canvasColor: AppColors.darkSurface,
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
      bodyColor: AppColors.darkInk,
      displayColor: AppColors.darkInk,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkSurface,
      foregroundColor: AppColors.darkInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppText.h2.copyWith(color: AppColors.darkInk),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: AppText.muted.copyWith(color: AppColors.darkMuted),
      hintStyle: AppText.muted.copyWith(color: AppColors.darkMuted),
      border: border(AppColors.darkLine),
      enabledBorder: border(AppColors.darkLine),
      focusedBorder: border(AppColors.primaryLight, 1.8),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.darkCard,
      contentTextStyle: GoogleFonts.inter(
        color: AppColors.darkInk,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.darkLine, space: 1, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryLight,
      linearTrackColor: AppColors.darkLine,
    ),
    pageTransitionsTheme: _smoothPageTransitions,
  );
  return _darkThemeCache!;
}
