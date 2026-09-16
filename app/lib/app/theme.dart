import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Barvy z vizuálu obce Tvarožná Lhota (web tvaroznalhota.cz) – viz PLAN.md.
abstract final class AppColors {
  static const green = Color(0xFF2A8444);
  static const greenDark = Color(0xFF065A3B);
  static const lime = Color(0xFF8DC63F);
  static const red = Color(0xFFB73B3B);
  static const text = Color(0xFF2F282A);
  static const cream = Color(0xFFFFF8E9);
  static const creamDark = Color(0xFFF4EEE2);
  static const highlight = Color(0xFFFFE6B1);
}

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.green,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE0F4C4),
    onPrimaryContainer: AppColors.greenDark,
    secondary: AppColors.red,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFFFE0DE),
    onSecondaryContainer: Color(0xFF5C1212),
    tertiary: AppColors.lime,
    onTertiary: AppColors.text,
    error: AppColors.red,
    onError: Colors.white,
    surface: AppColors.cream,
    onSurface: AppColors.text,
    surfaceContainerHighest: AppColors.creamDark,
    onSurfaceVariant: Color(0xFF6F6A6B),
    outline: Color(0xFFC9C3B6),
    outlineVariant: Color(0xFFE6E0D3),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: AppColors.cream,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.greenDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(fontFamily: 'Figtree', fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontFamily: 'Figtree', fontSize: 12, fontWeight: FontWeight.w600)),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE6E0D3)),
      ),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.creamDark,
      side: BorderSide.none,
      labelStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xCCFFFFFF),
      indicatorColor: AppColors.lime,
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w500),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFE6E0D3), space: 1),
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
  );
}
