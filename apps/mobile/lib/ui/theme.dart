/// 主題：淺色／深色，色彩值來自 design tokens（docs/design/design-tokens.json）。
library;

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';

class AppColorsLight {
  static const bg = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF6F7F9);
  static const border = Color(0xFFE1E4E8);
  static const text = Color(0xFF1F2328);
  static const textMuted = Color(0xFF59636E);
  static const primary = Color(0xFF3B4CCA);
  static const onPrimary = Color(0xFFFFFFFF);
  static const great = Color(0xFF1A7F37);
  static const good = Color(0xFF9A6700);
  static const tryAgain = Color(0xFFCF222E);
}

class AppColorsDark {
  static const bg = Color(0xFF0F1115);
  static const surface = Color(0xFF1A1D23);
  static const border = Color(0xFF30363D);
  static const text = Color(0xFFE6EDF3);
  static const textMuted = Color(0xFF9198A1);
  static const primary = Color(0xFF8C9EFF);
  static const onPrimary = Color(0xFF0F1115);
  static const great = Color(0xFF3FB950);
  static const good = Color(0xFFD29922);
  static const tryAgain = Color(0xFFF85149);
}

ThemeData buildLightTheme() => _theme(Brightness.light);

ThemeData buildDarkTheme() => _theme(Brightness.dark);

ThemeData _theme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: isDark ? AppColorsDark.primary : AppColorsLight.primary,
    onPrimary: isDark ? AppColorsDark.onPrimary : AppColorsLight.onPrimary,
    secondary: isDark ? AppColorsDark.primary : AppColorsLight.primary,
    onSecondary: isDark ? AppColorsDark.onPrimary : AppColorsLight.onPrimary,
    surface: isDark ? AppColorsDark.surface : AppColorsLight.surface,
    onSurface: isDark ? AppColorsDark.text : AppColorsLight.text,
    error: isDark ? AppColorsDark.tryAgain : AppColorsLight.tryAgain,
    onError: isDark ? AppColorsDark.bg : AppColorsLight.bg,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? AppColorsDark.bg : AppColorsLight.bg,
    dividerColor: isDark ? AppColorsDark.border : AppColorsLight.border,
    textTheme: Typography.blackMountainView.copyWith(
      bodyMedium: TextStyle(fontSize: FontSizes.body, height: 1.5),
      bodyLarge: TextStyle(fontSize: FontSizes.bodyLarge, height: 1.5),
      titleMedium: TextStyle(fontSize: FontSizes.title, fontWeight: FontWeight.w600),
      headlineMedium: TextStyle(fontSize: FontSizes.headline, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(fontSize: FontSizes.caption),
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: LanguageCardMetrics.minTouchTarget / 2,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, LanguageCardMetrics.minTouchTarget),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, LanguageCardMetrics.minTouchTarget),
      ),
    ),
  );
}
