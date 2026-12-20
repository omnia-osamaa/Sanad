import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color bg = Color(0xFFF3F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF14212B);
  static const Color textSecondary = Color(0xFF52606D);

  // Cohesive, high-contrast brand & feature palette
  static const Color primary = Color(0xFF0F6B6E);
  static const Color primarySoft = Color(0xFFE1F1F0);

  static const Color reader = Color(0xFF0F6B6E);
  static const Color readerDark = Color(0xFF0A4F52);

  static const Color magnifier = Color(0xFF364B8A);
  static const Color magnifierDark = Color(0xFF253568);

  static const Color medicines = Color(0xFF1F6F50);
  static const Color medicinesDark = Color(0xFF15503A);
  static const Color medicinesSoft = Color(0xFFE2F2EC);

  static const Color call = Color(0xFFB83B3B);
  static const Color callDark = Color(0xFF8F2929);

  static const Color amber = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFEF3C7);

  static const Color darkBg = Color(0xFF0B0F14);
  static const Color darkSurface = Color(0xFF161C24);

  // High-contrast mode colors (yellow/white on deep black)
  static const Color hcBg = Color(0xFF000000);
  static const Color hcSurface = Color(0xFF121212);
  static const Color hcYellow = Color(0xFFFFD60A);
  static const Color hcBorder = Color(0xFFFFD60A);
}

ThemeData buildTheme({bool highContrast = false}) {
  if (highContrast) return _buildHighContrastTheme();

  const scheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.readerDark,
    secondary: AppColors.magnifier,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE6EAF6),
    onSecondaryContainer: AppColors.magnifierDark,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.call,
    onError: Colors.white,
    outline: Color(0xFFCBD5E1),
    outlineVariant: AppColors.border,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
  );

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  final textTheme = Typography.material2021()
      .englishLike
      .merge(base.textTheme)
      .apply(
        fontSizeFactor: 1.12,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.textPrimary,
      iconTheme: IconThemeData(color: AppColors.textPrimary, size: 28),
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFDDE5EC),
        disabledForegroundColor: AppColors.textSecondary,
        elevation: 0,
        minimumSize: const Size(88, 60),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        minimumSize: const Size(88, 60),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        side: const BorderSide(color: AppColors.primary, width: 1.8),
        shape: shape,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      extendedTextStyle: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: const TextStyle(
        fontSize: 18,
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        fontSize: 18,
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2.2),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Color(0xFFF5B727),
      inactiveTrackColor: Colors.white24,
      thumbColor: Color(0xFFF5B727),
      overlayColor: Color(0x33F5B727),
      trackHeight: 6,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: const TextStyle(
        fontSize: 18,
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    ),
  );
}

ThemeData _buildHighContrastTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.hcYellow,
    onPrimary: Colors.black,
    primaryContainer: Color(0xFF2B2600),
    onPrimaryContainer: AppColors.hcYellow,
    secondary: Colors.white,
    onSecondary: Colors.black,
    surface: AppColors.hcSurface,
    onSurface: Colors.white,
    onSurfaceVariant: AppColors.hcYellow,
    error: Color(0xFFFF5C5C),
    onError: Colors.black,
    outline: AppColors.hcYellow,
    outlineVariant: AppColors.hcYellow,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.hcBg,
  );

  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
    side: const BorderSide(color: AppColors.hcYellow, width: 2),
  );

  final textTheme = Typography.material2021()
      .englishLike
      .merge(base.textTheme)
      .apply(
        fontSizeFactor: 1.15,
        bodyColor: Colors.white,
        displayColor: AppColors.hcYellow,
      );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.hcBg,
      foregroundColor: AppColors.hcYellow,
      iconTheme: IconThemeData(color: AppColors.hcYellow, size: 30),
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w900,
        color: AppColors.hcYellow,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.hcSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.hcYellow, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.hcYellow,
        foregroundColor: Colors.black,
        disabledBackgroundColor: const Color(0xFF2B2B2B),
        disabledForegroundColor: Colors.white54,
        minimumSize: const Size(88, 62),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.hcYellow,
        backgroundColor: Colors.black,
        minimumSize: const Size(88, 62),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        side: const BorderSide(color: AppColors.hcYellow, width: 2.2),
        shape: shape,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.hcYellow,
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.black,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: const TextStyle(
        fontSize: 18,
        color: AppColors.hcYellow,
        fontWeight: FontWeight.w700,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.hcYellow, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.hcYellow, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.white, width: 2.5),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.hcYellow,
      inactiveTrackColor: Colors.white30,
      thumbColor: AppColors.hcYellow,
      overlayColor: Color(0x44FFD60A),
      trackHeight: 7,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 13),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.hcYellow,
      contentTextStyle: const TextStyle(
        fontSize: 18,
        color: Colors.black,
        fontWeight: FontWeight.w800,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.hcSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.hcYellow, width: 2),
      ),
      titleTextStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: AppColors.hcYellow,
      ),
    ),
  );
}
