import 'package:flutter/material.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static const fontFamily = 'Noto Kufi Arabic';

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppTokens.blue600,
      onPrimary: Colors.white,
      secondary: AppTokens.turquoise500,
      onSecondary: AppTokens.navy900,
      tertiary: AppTokens.indigo700,
      onTertiary: Colors.white,
      error: AppTokens.danger,
      onError: Colors.white,
      surface: AppTokens.surface,
      onSurface: AppTokens.text,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.bg,
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontFamily: fontFamily, fontSize: 24, height: 1.3, fontWeight: FontWeight.w700, color: AppTokens.text),
        titleLarge: TextStyle(fontFamily: fontFamily, fontSize: 20, height: 1.35, fontWeight: FontWeight.w700, color: AppTokens.text),
        titleMedium: TextStyle(fontFamily: fontFamily, fontSize: 17, height: 1.4, fontWeight: FontWeight.w700, color: AppTokens.text),
        bodyLarge: TextStyle(fontFamily: fontFamily, fontSize: 14, height: 1.8, fontWeight: FontWeight.w500, color: AppTokens.text),
        bodyMedium: TextStyle(fontFamily: fontFamily, fontSize: 13, height: 1.8, fontWeight: FontWeight.w500, color: AppTokens.text),
        labelLarge: TextStyle(fontFamily: fontFamily, fontSize: 15, height: 1.2, fontWeight: FontWeight.w700, color: Colors.white),
        labelMedium: TextStyle(fontFamily: fontFamily, fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w600, color: AppTokens.text),
        bodySmall: TextStyle(fontFamily: fontFamily, fontSize: 11, height: 1.4, fontWeight: FontWeight.w500, color: AppTokens.textSecondary),
      ),
    );
  }
}
