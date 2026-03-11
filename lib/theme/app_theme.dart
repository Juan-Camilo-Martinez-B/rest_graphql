import 'package:flutter/material.dart';

class AppTheme {
  static const animePink = Color(0xFFFF3CAC);
  static const skyBlue = Color(0xFF2BD2FF);
  static const violet = Color(0xFF8A2BE2);
  static const ink = Color(0xFF13111A);
  static const paper = Color(0xFFFDFBFF);
  static const background = Color(0xFFF7F6FF);

  static Color withAlphaFraction(Color color, double opacity) {
    return color.withAlpha((opacity * 255).round());
  }

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: violet,
      brightness: Brightness.light,
    ).copyWith(
      primary: violet,
      secondary: animePink,
      tertiary: skyBlue,
      surface: paper,
      onSurface: ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.2),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        bodyMedium: TextStyle(height: 1.35),
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 8,
        shadowColor: withAlphaFraction(violet, 0.20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  static LinearGradient backgroundGradient() {
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFE6F3),
        Color(0xFFE9F7FF),
        Color(0xFFF0E9FF),
      ],
    );
  }

  static List<BoxShadow> softShadow(Color color) {
    return [
      BoxShadow(
        color: withAlphaFraction(color, 0.18),
        blurRadius: 22,
        offset: const Offset(0, 12),
      ),
      BoxShadow(
        color: withAlphaFraction(Colors.black, 0.05),
        blurRadius: 10,
        offset: const Offset(0, 6),
      ),
    ];
  }
}
