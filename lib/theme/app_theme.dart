import 'package:flutter/material.dart';

class AppTheme {
  // Futuristic Color Palette
  static const Color primaryDark = Color(0xFF0A0E27);
  static const Color secondaryDark = Color(0xFF141B2D);
  static const Color cardDark = Color(0xFF1A1F3A);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentBlue = Color(0xFF0066FF);
  static const Color accentGreen = Color(0xFF00FF88);
  static const Color textPrimary = Color(0xFFE8E8E8);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color errorRed = Color(0xFFFF3B5C);
  static const Color warningOrange = Color(0xFFFFA500);
  static const Color successGreen = Color(0xFF00FF88);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      
      colorScheme: const ColorScheme.dark(
        primary: accentCyan,
        secondary: accentBlue,
        surface: cardDark,
        error: errorRed,
        onPrimary: primaryDark,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: secondaryDark,
        foregroundColor: accentCyan,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: accentCyan,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(color: accentCyan),
      ),

      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: accentCyan.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentCyan.withOpacity(0.15),
          foregroundColor: accentCyan,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: accentCyan.withOpacity(0.5), width: 1.5),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.25,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.15,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.25,
        ),
        labelLarge: TextStyle(
          color: accentCyan,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Glassmorphism effect
  static BoxDecoration glassmorphism({
    Color? color,
    double opacity = 0.1,
    double blur = 10,
  }) {
    return BoxDecoration(
      color: (color ?? cardDark).withOpacity(opacity),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: accentCyan.withOpacity(0.2),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: accentCyan.withOpacity(0.1),
          blurRadius: blur,
          spreadRadius: 0,
        ),
      ],
    );
  }

  // Neon glow effect
  static List<BoxShadow> neonGlow(Color color, {double spread = 0, double blur = 20}) {
    return [
      BoxShadow(
        color: color.withOpacity(0.5),
        spreadRadius: spread,
        blurRadius: blur,
      ),
      BoxShadow(
        color: color.withOpacity(0.3),
        spreadRadius: spread,
        blurRadius: blur * 2,
      ),
    ];
  }
}

