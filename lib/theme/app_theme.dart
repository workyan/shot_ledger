import 'package:flutter/material.dart';

class AppTheme {
  static const _graphite = Color(0xFF181513);
  static const _graphiteSoft = Color(0xFF26211E);
  static const _copper = Color(0xFFC18F63);
  static const _stone = Color(0xFFF6F2EE);
  static const _paper = Color(0xFFFFFCF8);
  static const _line = Color(0xFFE6D7C8);

  static ThemeData get theme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _copper,
          brightness: Brightness.light,
          surface: _paper,
        ).copyWith(
          primary: _graphite,
          secondary: _copper,
          surface: _paper,
          outline: _line,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _stone,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: _graphite,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _paper,
        indicatorColor: _copper.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? _graphite
              : _graphite.withValues(alpha: 0.72);
          return TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: _paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: _line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _paper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _line),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        selectedColor: _graphite,
        backgroundColor: _paper,
        side: const BorderSide(color: _line),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: _graphite,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
        headlineSmall: TextStyle(
          color: _graphite,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          color: _graphite,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: _graphite,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: _graphite,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: _graphiteSoft,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          color: _graphite,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
