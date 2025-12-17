import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/preferences_service.dart';
import '../../settings/providers/preferences_provider.dart';
import '../app_theme.dart';
import '../../../theme/theme_variants.dart';

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._prefs) : super(ThemeMode.system) {
    _load();
  }

  final PreferencesService _prefs;

  Future<void> _load() async {
    final mode = await _prefs.getThemeMode();
    switch (mode) {
      case 'light':
        state = ThemeMode.light;
        break;
      case 'dark':
        state = ThemeMode.dark;
        break;
      default:
        state = ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setThemeMode(value);
  }
}

class SelectedThemeController extends StateNotifier<String> {
  SelectedThemeController(this._prefs) : super('default') {
    _load();
  }

  final PreferencesService _prefs;

  Future<void> _load() async {
    final themeId = await _prefs.getString('selected_theme_id') ?? 'default';
    state = themeId;
  }

  Future<void> setThemeId(String themeId) async {
    // Validate theme exists
    if (!ThemeVariants.availableThemes.any((t) => t.id == themeId)) {
      return;
    }
    state = themeId;
    await _prefs.setString('selected_theme_id', themeId);
  }
}

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>((ref) {
      final prefs = ref.read(preferencesProvider);
      return ThemeController(prefs);
    });

final selectedThemeIdProvider =
    StateNotifierProvider<SelectedThemeController, String>((ref) {
      final prefs = ref.read(preferencesProvider);
      return SelectedThemeController(prefs);
    });

final appLightThemeProvider = Provider<ThemeData>((ref) => buildLightTheme());
final appDarkThemeProvider = Provider<ThemeData>((ref) => buildDarkTheme());

/// Get the currently selected theme builder
final currentThemeBuilderProvider = Provider<ThemeData Function(Brightness)>((
  ref,
) {
  final selectedThemeId = ref.watch(selectedThemeIdProvider);

  final themeMetadata = ThemeVariants.availableThemes.firstWhere(
    (t) => t.id == selectedThemeId,
    orElse: () => ThemeVariants.availableThemes.first,
  );

  return themeMetadata.builder;
});

/// Get all available themes for the theme selector UI
final availableThemesProvider = Provider<List<ThemeMetadata>>((ref) {
  return ThemeVariants.availableThemes;
});
