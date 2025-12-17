import 'package:flutter/material.dart';
import 'colors.dart';
import '../features/theme/app_theme.dart';

/// Theme metadata for marketplace
class ThemeMetadata {
  final String id;
  final String name;
  final String? description;
  final String author;
  final Color primaryColor;
  final bool isDark;
  final ThemeData Function(Brightness brightness) builder;

  const ThemeMetadata({
    required this.id,
    required this.name,
    this.description,
    required this.author,
    required this.primaryColor,
    required this.isDark,
    required this.builder,
  });
}

/// Additional premium color themes for PM Stack
class ThemeVariants {
  ThemeVariants._();

  static TextTheme _createTextTheme(Color textColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      headlineLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
    );
  }

  // ============================================
  // FOREST THEME (Green-based, nature inspired)
  // ============================================

  static ThemeData forestTheme(Brightness brightness) {
    const forestLight = Color(0xFF40916C);
    const forestAccent = Color(0xFF95D5B2);

    if (brightness == Brightness.light) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: forestLight,
          onPrimary: Colors.white,
          secondary: Color(0xFF52B788),
          tertiary: forestAccent,
          error: Color(0xFFEF4444),
        ),
        textTheme: _createTextTheme(Colors.black),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF081C15),
      colorScheme: ColorScheme.dark(
        primary: forestLight,
        onPrimary: Colors.white,
        secondary: Color(0xFF52B788),
        tertiary: forestAccent,
        surface: Color(0xFF0B3818),
        error: Color(0xFFEF4444),
      ),
      textTheme: _createTextTheme(Color(0xFFD8F3DC)),
    );
  }

  // ============================================
  // OCEAN THEME (Blue-based, calm waters)
  // ============================================

  static ThemeData oceanTheme(Brightness brightness) {
    const oceanBlue = Color(0xFF247BA0);

    if (brightness == Brightness.light) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: oceanBlue,
          secondary: Color(0xFF468AD0),
          error: Color(0xFFFF6B6B),
        ),
        textTheme: _createTextTheme(Colors.black),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF051424),
      colorScheme: ColorScheme.dark(
        primary: oceanBlue,
        onPrimary: Colors.white,
        secondary: Color(0xFF468AD0),
        surface: Color(0xFF0F1E35),
        error: Color(0xFFFF6B6B),
      ),
      textTheme: _createTextTheme(Color(0xFFE8F4F8)),
    );
  }

  // ============================================
  // SUNSET THEME (Orange-based, warm vibes)
  // ============================================

  static ThemeData sunsetTheme(Brightness brightness) {
    const sunsetOrange = Color(0xFFFF6B35);

    if (brightness == Brightness.light) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: sunsetOrange,
          secondary: Color(0xFFF77F00),
          error: Color(0xFFFF5252),
        ),
        textTheme: _createTextTheme(Colors.black),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF1A0E12),
      colorScheme: ColorScheme.dark(
        primary: sunsetOrange,
        secondary: Color(0xFFF77F00),
        surface: Color(0xFF2D1F24),
        error: Color(0xFFFF5252),
      ),
      textTheme: _createTextTheme(Color(0xFFFFE8D6)),
    );
  }

  // ============================================
  // MIDNIGHT THEME (Deep purple, elegant)
  // ============================================

  static ThemeData midnightTheme(Brightness brightness) {
    const midnightViolet = Color(0xFF5B21B6);

    if (brightness == Brightness.light) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: midnightViolet,
          secondary: Color(0xFF7C3AED),
          error: Color(0xFFEC4899),
        ),
        textTheme: _createTextTheme(Colors.black),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF0F051A),
      colorScheme: ColorScheme.dark(
        primary: midnightViolet,
        secondary: Color(0xFF7C3AED),
        surface: Color(0xFF1E0E42),
        error: Color(0xFFEC4899),
      ),
      textTheme: _createTextTheme(Color(0xFFEDE9FE)),
    );
  }

  // ============================================
  // CYBER THEME (Neon, futuristic)
  // ============================================

  static ThemeData cyberTheme(Brightness brightness) {
    const cyberCyan = Color(0xFF00D9FF);

    if (brightness == Brightness.light) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: cyberCyan,
          secondary: Color(0xFFFF006E),
          error: Color(0xFFFF006E),
        ),
        textTheme: _createTextTheme(Colors.black),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF0D0221),
      colorScheme: ColorScheme.dark(
        primary: cyberCyan,
        secondary: Color(0xFFFF006E),
        surface: Color(0xFF1A0033),
        error: Color(0xFFFF006E),
      ),
      textTheme: _createTextTheme(cyberCyan),
    );
  }

  // ============================================
  // LIGHT MINIMAL THEME
  // ============================================

  static ThemeData lightMinimalTheme(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Color(0xFF121212),
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF1F2937),
          secondary: Color(0xFF6366F1),
          error: Color(0xFFEF4444),
        ),
        textTheme: _createTextTheme(Color(0xFFFFFFFF)),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Color(0xFFFAFAFA),
      colorScheme: ColorScheme.light(
        primary: Color(0xFF1F2937),
        secondary: Color(0xFF6366F1),
        error: Color(0xFFEF4444),
      ),
      textTheme: _createTextTheme(Color(0xFF1F2937)),
    );
  }

  /// All available themes
  static final availableThemes = <ThemeMetadata>[
    ThemeMetadata(
      id: 'default',
      name: 'Default',
      description: 'Classic dark theme',
      author: 'PM Stack',
      primaryColor: AppColors.accentOrange,
      isDark: true,
      builder: (brightness) =>
          brightness == Brightness.light ? buildLightTheme() : buildDarkTheme(),
    ),
    ThemeMetadata(
      id: 'forest',
      name: 'Forest',
      description: 'Nature-inspired green',
      author: 'PM Stack',
      primaryColor: Color(0xFF40916C),
      isDark: true,
      builder: forestTheme,
    ),
    ThemeMetadata(
      id: 'ocean',
      name: 'Ocean',
      description: 'Calm blue waters',
      author: 'PM Stack',
      primaryColor: Color(0xFF247BA0),
      isDark: true,
      builder: oceanTheme,
    ),
    ThemeMetadata(
      id: 'sunset',
      name: 'Sunset',
      description: 'Warm orange vibes',
      author: 'PM Stack',
      primaryColor: Color(0xFFFF6B35),
      isDark: true,
      builder: sunsetTheme,
    ),
    ThemeMetadata(
      id: 'midnight',
      name: 'Midnight',
      description: 'Elegant purple',
      author: 'PM Stack',
      primaryColor: Color(0xFF5B21B6),
      isDark: true,
      builder: midnightTheme,
    ),
    ThemeMetadata(
      id: 'cyber',
      name: 'Cyber',
      description: 'Futuristic neon',
      author: 'PM Stack',
      primaryColor: Color(0xFF00D9FF),
      isDark: true,
      builder: cyberTheme,
    ),
    ThemeMetadata(
      id: 'light-minimal',
      name: 'Light Minimal',
      description: 'Clean and minimal',
      author: 'PM Stack',
      primaryColor: Color(0xFF1F2937),
      isDark: false,
      builder: lightMinimalTheme,
    ),
  ];
}
