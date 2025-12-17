import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/plugin_info.dart';

/// Repository for managing installed plugins
class PluginRepository {
  PluginRepository._();
  static final instance = PluginRepository._();

  Directory? _appDataDir;
  Directory? _pluginsDir;
  File? _installedFile;

  final Map<String, PluginInfo> _installedPlugins = {};
  final Map<String, Map<String, dynamic>> _pluginSettings = {};
  bool _initialized = false;

  /// Initialize the repository
  Future<void> initialize() async {
    if (_initialized) return;

    _appDataDir = await _getAppDataDirectory();
    _pluginsDir = Directory('${_appDataDir!.path}/plugins');
    _installedFile = File('${_pluginsDir!.path}/installed.json');

    // Create directories if they don't exist
    if (!await _pluginsDir!.exists()) {
      await _pluginsDir!.create(recursive: true);
    }

    await _loadInstalled();
    _initialized = true;
  }

  /// Get application data directory
  Future<Directory> _getAppDataDirectory() async {
    final appSupport = await getApplicationSupportDirectory();
    final dir = Directory('${appSupport.path}/pmstack_flutter');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Load installed plugins from disk
  Future<void> _loadInstalled() async {
    try {
      if (!await _installedFile!.exists()) {
        return;
      }

      final data = await _installedFile!.readAsString();
      final json = jsonDecode(data) as Map<String, dynamic>;

      final plugins = json['plugins'] as Map<String, dynamic>?;
      if (plugins != null) {
        _installedPlugins.clear();
        for (final entry in plugins.entries) {
          final pluginJson = entry.value as Map<String, dynamic>;
          final pluginInfo = AvailablePlugins.getById(entry.key);

          if (pluginInfo != null) {
            _installedPlugins[entry.key] = pluginInfo.copyWith(
              isInstalled: true,
              isActive: pluginJson['isActive'] as bool? ?? true,
            );
          }
        }
      }

      // Load plugin-specific settings
      for (final pluginId in _installedPlugins.keys) {
        await _loadPluginSettings(pluginId);
      }
    } catch (e) {
      // Ignore errors, start fresh
    }
  }

  /// Save installed plugins to disk
  Future<void> _saveInstalled() async {
    try {
      final data = {
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'plugins': _installedPlugins.map(
          (k, v) => MapEntry(k, {
            'id': v.id,
            'version': v.version,
            'isActive': v.isActive,
            'installedAt': DateTime.now().toIso8601String(),
          }),
        ),
      };

      await _installedFile!.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
    } catch (e) {
      // Ignore errors
    }
  }

  /// Get directory for a specific plugin
  Directory _getPluginDirectory(String pluginId) {
    return Directory('${_pluginsDir!.path}/$pluginId');
  }

  /// Load settings for a specific plugin
  Future<void> _loadPluginSettings(String pluginId) async {
    try {
      final pluginDir = _getPluginDirectory(pluginId);
      final settingsFile = File('${pluginDir.path}/settings.json');

      if (await settingsFile.exists()) {
        final data = await settingsFile.readAsString();
        final json = jsonDecode(data) as Map<String, dynamic>;
        _pluginSettings[pluginId] =
            json['settings'] as Map<String, dynamic>? ?? {};
      }
    } catch (e) {
      // Ignore errors
    }
  }

  /// Save settings for a specific plugin
  Future<void> _savePluginSettings(String pluginId) async {
    try {
      final pluginDir = _getPluginDirectory(pluginId);

      if (!await pluginDir.exists()) {
        await pluginDir.create(recursive: true);
      }

      final settingsFile = File('${pluginDir.path}/settings.json');
      final data = {
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'settings': _pluginSettings[pluginId] ?? {},
      };

      await settingsFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
    } catch (e) {
      // Ignore errors
    }
  }

  /// Get all installed plugins
  List<PluginInfo> getInstalledPlugins() {
    return _installedPlugins.values.toList();
  }

  /// Get all active plugins
  List<PluginInfo> getActivePlugins() {
    return _installedPlugins.values.where((p) => p.isActive).toList();
  }

  /// Check if a plugin is installed
  bool isInstalled(String pluginId) {
    return _installedPlugins.containsKey(pluginId);
  }

  /// Check if a plugin is active
  bool isActive(String pluginId) {
    final plugin = _installedPlugins[pluginId];
    return plugin != null && plugin.isActive;
  }

  /// Install a plugin
  Future<void> install(String pluginId) async {
    final pluginInfo = AvailablePlugins.getById(pluginId);
    if (pluginInfo == null) {
      throw Exception('Plugin not found: $pluginId');
    }

    // Check if already installed
    if (_installedPlugins.containsKey(pluginId)) {
      return;
    }

    // Mark as installed and active
    _installedPlugins[pluginId] = pluginInfo.copyWith(
      isInstalled: true,
      isActive: true,
    );

    // Create plugin directory
    final pluginDir = _getPluginDirectory(pluginId);
    if (!await pluginDir.exists()) {
      await pluginDir.create(recursive: true);
    }

    // Save plugin metadata
    final metadataFile = File('${pluginDir.path}/plugin.json');
    await metadataFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(pluginInfo.toJson()),
    );

    await _saveInstalled();
  }

  /// Uninstall a plugin
  Future<void> uninstall(String pluginId) async {
    if (!_installedPlugins.containsKey(pluginId)) {
      return;
    }

    // Remove from installed list
    _installedPlugins.remove(pluginId);
    _pluginSettings.remove(pluginId);

    // Delete plugin directory
    final pluginDir = _getPluginDirectory(pluginId);
    if (await pluginDir.exists()) {
      await pluginDir.delete(recursive: true);
    }

    await _saveInstalled();
  }

  /// Activate a plugin
  Future<void> activate(String pluginId) async {
    final plugin = _installedPlugins[pluginId];
    if (plugin == null) {
      throw Exception('Plugin not installed: $pluginId');
    }

    _installedPlugins[pluginId] = plugin.copyWith(isActive: true);
    await _saveInstalled();
  }

  /// Deactivate a plugin
  Future<void> deactivate(String pluginId) async {
    final plugin = _installedPlugins[pluginId];
    if (plugin == null) {
      throw Exception('Plugin not installed: $pluginId');
    }

    _installedPlugins[pluginId] = plugin.copyWith(isActive: false);
    await _saveInstalled();
  }

  /// Get setting value for a plugin
  T? getPluginSetting<T>(String pluginId, String key, [T? defaultValue]) {
    final settings = _pluginSettings[pluginId];
    if (settings == null) return defaultValue;

    final value = settings[key];
    return value as T? ?? defaultValue;
  }

  /// Set setting value for a plugin
  Future<void> setPluginSetting(
    String pluginId,
    String key,
    dynamic value,
  ) async {
    if (!_pluginSettings.containsKey(pluginId)) {
      _pluginSettings[pluginId] = {};
    }

    _pluginSettings[pluginId]![key] = value;
    await _savePluginSettings(pluginId);
  }

  /// Get all settings for a plugin
  Map<String, dynamic> getPluginSettings(String pluginId) {
    return Map<String, dynamic>.from(_pluginSettings[pluginId] ?? {});
  }

  /// Set multiple settings for a plugin
  Future<void> setPluginSettings(
    String pluginId,
    Map<String, dynamic> settings,
  ) async {
    _pluginSettings[pluginId] = Map<String, dynamic>.from(settings);
    await _savePluginSettings(pluginId);
  }

  /// Clear all settings for a plugin
  Future<void> clearPluginSettings(String pluginId) async {
    _pluginSettings[pluginId] = {};
    await _savePluginSettings(pluginId);
  }

  /// Export all plugin data (for backup)
  Future<String> exportData() async {
    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'plugins': _installedPlugins.map(
        (k, v) => MapEntry(k, {
          'id': v.id,
          'version': v.version,
          'isActive': v.isActive,
        }),
      ),
      'settings': _pluginSettings,
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Import plugin data (from backup)
  Future<void> importData(String jsonData) async {
    try {
      final json = jsonDecode(jsonData) as Map<String, dynamic>;
      final plugins = json['plugins'] as Map<String, dynamic>?;
      final settings = json['settings'] as Map<String, dynamic>?;

      if (plugins != null) {
        for (final entry in plugins.entries) {
          final pluginData = entry.value as Map<String, dynamic>;
          final pluginId = entry.key;

          // Only import if plugin is available
          final pluginInfo = AvailablePlugins.getById(pluginId);
          if (pluginInfo != null) {
            await install(pluginId);

            if (pluginData['isActive'] == false) {
              await deactivate(pluginId);
            }
          }
        }
      }

      if (settings != null) {
        for (final entry in settings.entries) {
          final pluginId = entry.key;
          final pluginSettings = entry.value as Map<String, dynamic>;

          if (_installedPlugins.containsKey(pluginId)) {
            await setPluginSettings(pluginId, pluginSettings);
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to import plugin data: $e');
    }
  }

  /// Get statistics
  Map<String, int> getStatistics() {
    return {
      'total': _installedPlugins.length,
      'active': _installedPlugins.values.where((p) => p.isActive).length,
      'inactive': _installedPlugins.values.where((p) => !p.isActive).length,
    };
  }

  /// Reset repository (clear all data)
  Future<void> reset() async {
    _installedPlugins.clear();
    _pluginSettings.clear();

    if (await _pluginsDir!.exists()) {
      await _pluginsDir!.delete(recursive: true);
      await _pluginsDir!.create(recursive: true);
    }

    await _saveInstalled();
  }
}
