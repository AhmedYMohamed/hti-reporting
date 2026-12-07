import 'package:flutter/material.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppTokens.turquoise,
      onPrimary: AppTokens.onAccent,
      secondary: AppTokens.blue,
      onSecondary: Colors.white,
      tertiary: AppTokens.indigo,
      onTertiary: Colors.white,
      error: AppTokens.statusRejected,
      onError: Colors.white,
      surface: AppTokens.surface,
      onSurface: AppTokens.navy,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.beige,
      fontFamily: 'NotoKufiArabic',
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w700, color: AppTokens.navy),
        titleLarge: TextStyle(fontSize: 20, height: 28 / 20, fontWeight: FontWeight.w600, color: AppTokens.navy),
        bodyLarge: TextStyle(fontSize: 15, height: 24 / 15, fontWeight: FontWeight.w400, color: AppTokens.navy),
        labelLarge: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500, color: AppTokens.navy),
        bodySmall: TextStyle(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400, color: AppTokens.navy),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: Color(0xFFE6EAF1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.blue, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: AppTokens.turquoise,
          foregroundColor: AppTokens.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.surface,
        selectedColor: AppTokens.navy,
        labelStyle: const TextStyle(color: AppTokens.navy, fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppTokens.navy,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
