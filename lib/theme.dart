import 'package:flutter/material.dart';

const Color _brandGreen = Color(0xFF4FAE7B);
const Color _brandBlue = Color(0xFF7AAFC8);
const Color _danger = Color(0xFFDD3E3E);
const Color _surface = Color(0xFFFCFDFB);
const Color _surfaceAlt = Color(0xFFEEF7F1);
const Color _bg = Color(0xFFF8FCF9);
const Color _darkBg = Color(0xFF050807);
const Color _darkSurface = Color(0xFF0A1210);
const Color _darkSurfaceAlt = Color(0xFF14261D);

class BrandColors {
  static const Color green = _brandGreen;
  static const Color blue = _brandBlue;
  static const Color danger = _danger;
  static const Color surface = _surface;
  static const Color surfaceAlt = _surfaceAlt;
  static const Color background = _bg;
  static const Color darkBackground = _darkBg;
  static const Color darkSurface = _darkSurface;
  static const Color darkSurfaceAlt = _darkSurfaceAlt;
}

final TextTheme _textThemeLightMode = TextTheme(
  displayLarge: TextStyle(
      fontSize: 34, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
  headlineMedium: TextStyle(
      fontSize: 24, fontWeight: FontWeight.w700, color: Colors.grey.shade900),
  headlineSmall: TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, color: Colors.grey.shade900),
  titleLarge: TextStyle(
      fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade900),
  titleMedium: TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade900),
  titleSmall: TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade900),
  bodyLarge: TextStyle(fontSize: 16, color: Colors.grey.shade800),
  bodyMedium: TextStyle(fontSize: 14, color: Colors.grey.shade700),
  bodySmall: TextStyle(fontSize: 12, color: Colors.grey.shade600),
  labelLarge: const TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
);

final TextTheme _textThemeDarkMode = const TextTheme(
  displayLarge:
      TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
  headlineMedium:
      TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
  headlineSmall:
      TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
  titleLarge:
      TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
  titleMedium:
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
  titleSmall:
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
  bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFE0E0E0)),
  bodyMedium: TextStyle(fontSize: 14, color: Color(0xFFD0D0D0)),
  bodySmall: TextStyle(fontSize: 12, color: Color(0xFFC0C0C0)),
  labelLarge:
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
);

final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
  seedColor: _brandGreen,
  brightness: Brightness.light,
  primary: _brandGreen,
  secondary: _brandBlue,
  tertiary: _brandBlue,
  background: _bg,
  surface: _surface,
  error: _danger,
).copyWith(
  onSurfaceVariant: const Color(0xFF5F6B65),
  onSurface: const Color(0xFF111827),
  surfaceContainerHighest: _surfaceAlt,
  outline: const Color(0xFF8FCFA3),
  inverseSurface: const Color(0xFF111827),
  inversePrimary: _brandGreen.withOpacity(0.9),
  onPrimary: Colors.white,
  onSecondary: Colors.white,
);

final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
  seedColor: _brandGreen,
  brightness: Brightness.dark,
  primary: _brandGreen,
  secondary: _brandBlue,
  tertiary: _brandBlue,
  background: _darkBg,
  surface: _darkSurface,
  error: _danger,
).copyWith(
  onSurface: const Color(0xFFEAF1ED),
  onSurfaceVariant: const Color(0xFFBAC8C1),
  surfaceContainerHighest: _darkSurfaceAlt,
  outline: const Color(0xFF6FA8C8),
  inverseSurface: const Color(0xFFEEF3F5),
  inversePrimary: _brandGreen.withOpacity(0.8),
  onPrimary: Colors.white,
  onSecondary: Colors.white,
);

final ThemeData appLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: _bg,
  colorScheme: _lightColorScheme,
  appBarTheme: AppBarTheme(
    backgroundColor: _bg,
    foregroundColor: _lightColorScheme.onSurface,
    centerTitle: true,
    elevation: 0,
    iconTheme: IconThemeData(color: _brandGreen),
    titleTextStyle: TextStyle(
      color: _lightColorScheme.onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    elevation: 2,
    color: _surface,
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: _surface,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(
      color: _lightColorScheme.onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    contentTextStyle: TextStyle(color: _lightColorScheme.onSurfaceVariant),
  ),
  dividerTheme: DividerThemeData(color: Colors.black.withOpacity(0.12)),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: _surface,
    surfaceTintColor: Colors.transparent,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _brandGreen,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: _brandGreen,
      side: BorderSide(color: _brandGreen.withOpacity(0.8)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _brandGreen),
    ),
    hintStyle: TextStyle(color: Colors.grey.shade500),
    labelStyle: TextStyle(color: Colors.grey.shade700),
    floatingLabelStyle: const TextStyle(color: _brandGreen),
    prefixIconColor: _brandGreen,
    suffixIconColor: _brandGreen,
  ),
  textTheme: _textThemeLightMode,
  visualDensity: VisualDensity.adaptivePlatformDensity,
);

final ThemeData appDarkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: _darkBg,
  colorScheme: _darkColorScheme,
  appBarTheme: AppBarTheme(
    backgroundColor: _darkSurfaceAlt,
    foregroundColor: Colors.white,
    centerTitle: true,
    elevation: 0,
    iconTheme: IconThemeData(color: _brandGreen),
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    color: _darkSurface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    elevation: 1,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: _darkSurface,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    contentTextStyle: const TextStyle(color: Color(0xFFD0D0D0)),
  ),
  dividerTheme: DividerThemeData(color: Colors.white.withOpacity(0.14)),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: _darkSurface,
    surfaceTintColor: Colors.transparent,
  ),
  listTileTheme: const ListTileThemeData(
    textColor: Color(0xFFE0E0E0),
    iconColor: Color(0xFFB8C5BF),
  ),
  popupMenuTheme: const PopupMenuThemeData(
    color: _darkSurfaceAlt,
    textStyle: TextStyle(color: Colors.white),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: _darkSurfaceAlt,
    contentTextStyle: TextStyle(color: Colors.white),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _brandGreen,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: _brandBlue,
      side: BorderSide(color: _brandBlue.withOpacity(0.75)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _darkSurfaceAlt,
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade700),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade700),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _brandGreen),
    ),
    hintStyle: const TextStyle(color: Colors.grey),
    labelStyle: const TextStyle(color: Color(0xFFBAC8C1)),
    floatingLabelStyle: const TextStyle(color: _brandGreen),
    prefixIconColor: _brandGreen,
    suffixIconColor: _brandGreen,
  ),
  iconTheme: const IconThemeData(color: Color(0xFFBAC8C1)),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: _brandGreen,
    selectionColor: Color(0x664FAE7B),
    selectionHandleColor: _brandGreen,
  ),
  textTheme: _textThemeDarkMode,
);
