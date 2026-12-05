import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';

class ApplyJobTheme {
  static const Color lightSurface = Color(0xFFF8FBF7);
  static const Color lightSurfaceAlt = Color(0xFFEFF7F0);
  static const Color darkSurface = Color(0xFF09141E);
  static const Color darkSurfaceAlt = Color(0xFF102939);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color darkCard = Color(0xFF0F2130);

  static ThemeData theme(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final primary = BrandColors.green;
    final secondary = BrandColors.blue;
    final surface = isDark ? darkSurface : lightSurface;
    final surfaceAlt = isDark ? darkSurfaceAlt : lightSurfaceAlt;
    final card = isDark ? darkCard : lightCard;
    final onSurface =
        isDark ? const Color(0xFFEAF8EE) : const Color(0xFF163128);

    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: BrandColors.green,
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerLowest: surface,
        surfaceContainer: card,
        surfaceContainerHighest: surfaceAlt,
        tertiary: secondary,
      ),
      scaffoldBackgroundColor: surface,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkSurfaceAlt : lightSurfaceAlt,
        foregroundColor: onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkSurfaceAlt : const Color(0xFFF8FDF9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary.withOpacity(0.25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: secondary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: secondary,
          side: BorderSide(color: secondary.withOpacity(0.6)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
