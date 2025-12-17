import 'package:flutter/material.dart';

/// PM Stack color palette inspired by pmgui-react slate theme
class AppColors {
  AppColors._();

  // ============================================
  // CONTEXT-AWARE GETTERS (Use these in widgets)
  // ============================================

  /// Get background color based on current theme
  static Color getBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? background
        : backgroundLight;
  }

  /// Get surface color based on current theme
  static Color getSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surface
        : surfaceLightTheme;
  }

  /// Get text primary color based on current theme
  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textPrimary
        : textPrimaryLight;
  }

  /// Get text secondary color based on current theme
  static Color getTextSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textSecondary
        : textSecondaryLight;
  }

  /// Get text muted color based on current theme
  static Color getTextMuted(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textMuted
        : textMutedLight;
  }

  /// Get border color based on current theme
  static Color getBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? border
        : borderLightTheme;
  }

  // ============================================
  // DARK THEME COLORS (static constants)
  // ============================================

  // Base colors (slate theme)
  static const background = Color(0xFF0F172A); // slate-950
  static const surface = Color(0xFF1E293B); // slate-800
  static const surfaceLight = Color(0xFF334155); // slate-700
  static const surfaceHover = Color(0xFF475569); // slate-600
  static const border = Color(0xFF475569); // slate-600
  static const borderLight = Color(0xFF64748B); // slate-500

  // Text colors
  static const textPrimary = Color(0xFFF8FAFC); // slate-50
  static const textSecondary = Color(0xFF94A3B8); // slate-400
  static const textMuted = Color(0xFF64748B); // slate-500
  static const textDisabled = Color(0xFF475569); // slate-600

  // Accent colors (for gradients and highlights)
  static const accentBlue = Color(0xFF3B82F6); // blue-500
  static const accentBlueDark = Color(0xFF1D4ED8); // blue-700
  static const accentBlueLight = Color(0xFF60A5FA); // blue-400

  static const accentPurple = Color(0xFF8B5CF6); // violet-500
  static const accentPurpleDark = Color(0xFF6D28D9); // violet-700
  static const accentPurpleLight = Color(0xFFA78BFA); // violet-400

  static const accentGreen = Color(0xFF22C55E); // green-500
  static const accentGreenDark = Color(0xFF15803D); // green-700
  static const accentGreenLight = Color(0xFF4ADE80); // green-400

  static const accentOrange = Color(0xFFF97316); // orange-500
  static const accentOrangeDark = Color(0xFFC2410C); // orange-700
  static const accentOrangeLight = Color(0xFFFB923C); // orange-400

  static const accentPink = Color(0xFFEC4899); // pink-500
  static const accentPinkDark = Color(0xFFBE185D); // pink-700
  static const accentPinkLight = Color(0xFFF472B6); // pink-400

  static const accentCyan = Color(0xFF06B6D4); // cyan-500
  static const accentCyanDark = Color(0xFF0E7490); // cyan-700
  static const accentCyanLight = Color(0xFF22D3EE); // cyan-400

  static const accentRed = Color(0xFFEF4444); // red-500

  // Status colors
  static const success = Color(0xFF22C55E); // green-500
  static const successBg = Color(0x1A22C55E); // green-500 with 10% opacity
  static const warning = Color(0xFFFBBF24); // amber-400
  static const warningBg = Color(0x1AFBBF24);
  static const error = Color(0xFFEF4444); // red-500
  static const errorBg = Color(0x1AEF4444);
  static const info = Color(0xFF3B82F6); // blue-500
  static const infoBg = Color(0x1A3B82F6);

  // ============================================
  // LIGHT THEME COLORS
  // ============================================

  static const backgroundLight = Color(0xFFF8FAFC); // slate-50
  static const surfaceLightTheme = Color(0xFFFFFFFF); // white
  static const surfaceLightHover = Color(0xFFF1F5F9); // slate-100
  static const borderLightTheme = Color(0xFFE2E8F0); // slate-200
  static const borderLightDark = Color(0xFFCBD5E1); // slate-300
  static const textPrimaryLight = Color(0xFF0F172A); // slate-950
  static const textSecondaryLight = Color(0xFF475569); // slate-600
  static const textMutedLight = Color(0xFF94A3B8); // slate-400

  // ============================================
  // CATEGORY COLORS (for plugin/service categories)
  // ============================================

  static const categoryVersionControl = accentOrange;
  static const categoryContainers = accentCyan;
  static const categoryDatabases = accentPurple;
  static const categoryAiTools = accentPink;
  static const categoryDevelopment = accentGreen;
  static const categoryFileTools = accentBlue;
  static const categorySecurity = accentRed;

  // ============================================
  // GRADIENTS
  // ============================================

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentBlue, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient categoryGradient(Color color) => LinearGradient(
        colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  // ============================================
  // SHADOWS
  // ============================================

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get cardShadowHover => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 30,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  // Canonical primary accent used across themes
  static const primary = accentBlue;

  // Helper to access primary accent based on theme
  static Color primaryThemed(BuildContext context) {
    // For now, primary accent is the same in both themes
    return primary;
  }

  // ============================================
  // THEME-AWARE HELPERS
  // ============================================

  /// Color for content (icons, text) on gradient backgrounds.
  /// Gradients are dark in both themes, so white works universally.
  static Color onGradient(BuildContext context) {
    return Colors.white;
  }

  /// Color for badge borders that need to contrast with surface.
  static Color badgeBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : surfaceLightTheme;
  }

  /// Primary text color based on current theme.
  static Color textPrimaryThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textPrimary
        : textPrimaryLight;
  }

  /// Secondary text color based on current theme.
  static Color textSecondaryThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textSecondary
        : textSecondaryLight;
  }

  /// Muted text color based on current theme.
  static Color textMutedThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textMuted
        : textMutedLight;
  }

  /// Surface color based on current theme.
  static Color surfaceThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surface
        : surfaceLightTheme;
  }

  /// Background color based on current theme.
  static Color backgroundThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? background
        : backgroundLight;
  }

  /// Border color based on current theme.
  static Color borderThemed(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? border
        : borderLightTheme;
  }
}

/// Navigation item color mapping
class NavItemColors {
  final Color primary;
  final Color background;
  final IconData icon;

  const NavItemColors({
    required this.primary,
    required this.background,
    required this.icon,
  });

  static const dashboard = NavItemColors(
    primary: AppColors.accentBlue,
    background: Color(0xFF1E3A5F),
    icon: Icons.dashboard_rounded,
  );

  static const projects = NavItemColors(
    primary: AppColors.accentPurple,
    background: Color(0xFF2D1B4E),
    icon: Icons.folder_special_rounded,
  );

  static const files = NavItemColors(
    primary: AppColors.accentCyan,
    background: Color(0xFF164E63),
    icon: Icons.folder_open_rounded,
  );

  static const terminal = NavItemColors(
    primary: AppColors.accentGreen,
    background: Color(0xFF14532D),
    icon: Icons.terminal_rounded,
  );

  static const git = NavItemColors(
    primary: AppColors.accentOrange,
    background: Color(0xFF7C2D12),
    icon: Icons.commit_rounded,
  );

  static const docker = NavItemColors(
    primary: AppColors.accentCyan,
    background: Color(0xFF0E4D5C),
    icon: Icons.view_in_ar_rounded,
  );

  static const database = NavItemColors(
    primary: AppColors.accentPurple,
    background: Color(0xFF3B0764),
    icon: Icons.storage_rounded,
  );

  static const ai = NavItemColors(
    primary: AppColors.accentPink,
    background: Color(0xFF831843),
    icon: Icons.auto_awesome_rounded,
  );

  static const software = NavItemColors(
    primary: AppColors.accentOrange,
    background: Color(0xFF7C2D12),
    icon: Icons.extension_rounded,
  );

  static const settings = NavItemColors(
    primary: AppColors.textSecondary,
    background: AppColors.surfaceLight,
    icon: Icons.settings_rounded,
  );
}
