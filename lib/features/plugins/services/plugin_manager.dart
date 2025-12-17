import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/plugin.dart';
import '../models/plugin_info.dart';

/// Manages plugin installation, activation, and lifecycle
class PluginManager {
  PluginManager._();
  static final instance = PluginManager._();

  final Map<String, Plugin> _registeredPlugins = {};
  final Set<String> _installedPluginIds = {};
  final Set<String> _activePluginIds = {};

  bool _initialized = false;

  /// Initialize the plugin manager
  Future<void> initialize() async {
    if (_initialized) return;

    await _loadInstalledPlugins();
    _initialized = true;
  }

  /// Register a plugin implementation
  void registerPlugin(Plugin plugin) {
    _registeredPlugins[plugin.id] = plugin;
  }

  /// Get all registered plugins
  List<Plugin> get registeredPlugins => _registeredPlugins.values.toList();

  /// Get all installed plugin IDs
  Set<String> get installedPluginIds => Set.unmodifiable(_installedPluginIds);

  /// Get all active plugin IDs
  Set<String> get activePluginIds => Set.unmodifiable(_activePluginIds);

  /// Get installed and active plugins
  List<Plugin> get activePlugins {
    return _registeredPlugins.values
        .where((p) => _activePluginIds.contains(p.id))
        .toList();
  }

  /// Check if a plugin is installed
  bool isInstalled(String pluginId) => _installedPluginIds.contains(pluginId);

  /// Check if a plugin is active
  bool isActive(String pluginId) => _activePluginIds.contains(pluginId);

  /// Get plugin by ID
  Plugin? getPlugin(String id) => _registeredPlugins[id];

  /// Get plugin info with installation status
  PluginInfo getPluginInfoWithStatus(PluginInfo baseInfo) {
    return baseInfo.copyWith(
      isInstalled: isInstalled(baseInfo.id),
      isActive: isActive(baseInfo.id),
    );
  }

  /// Get all available plugins with their current status
  List<PluginInfo> getAllPluginsWithStatus() {
    return AvailablePlugins.all
        .map((info) => getPluginInfoWithStatus(info))
        .toList();
  }

  /// Install a plugin
  Future<bool> installPlugin(String pluginId) async {
    final plugin = _registeredPlugins[pluginId];
    if (plugin == null) {
      // Plugin not registered (implementation not available)
      // For now, just mark as installed
      _installedPluginIds.add(pluginId);
      await _saveInstalledPlugins();
      return true;
    }

    try {
      await plugin.onInstall();
      _installedPluginIds.add(pluginId);
      await _saveInstalledPlugins();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Uninstall a plugin
  Future<bool> uninstallPlugin(String pluginId) async {
    final plugin = _registeredPlugins[pluginId];

    try {
      if (plugin != null) {
        await plugin.onDeactivate();
        await plugin.onUninstall();
      }
      _installedPluginIds.remove(pluginId);
      _activePluginIds.remove(pluginId);
      await _saveInstalledPlugins();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Activate a plugin
  Future<bool> activatePlugin(String pluginId) async {
    if (!isInstalled(pluginId)) {
      // Install first if not installed
      final installed = await installPlugin(pluginId);
      if (!installed) return false;
    }

    final plugin = _registeredPlugins[pluginId];
    if (plugin != null) {
      try {
        await plugin.onActivate();
      } catch (e) {
        return false;
      }
    }

    _activePluginIds.add(pluginId);
    await _saveInstalledPlugins();
    return true;
  }

  /// Deactivate a plugin
  Future<bool> deactivatePlugin(String pluginId) async {
    final plugin = _registeredPlugins[pluginId];

    try {
      if (plugin != null) {
        await plugin.onDeactivate();
      }
      _activePluginIds.remove(pluginId);
      await _saveInstalledPlugins();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get all sidebar items from active plugins
  List<SidebarItem> getSidebarItems() {
    final items = <SidebarItem>[];
    for (final plugin in activePlugins) {
      final item = plugin.sidebarItem;
      if (item != null) {
        items.add(item);
      }
    }
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  /// Notify all active plugins that the app is starting
  Future<void> notifyAppStart() async {
    for (final plugin in activePlugins) {
      await plugin.onAppStart();
    }
  }

  /// Notify all active plugins that the app is closing
  Future<void> notifyAppClose() async {
    for (final plugin in activePlugins) {
      await plugin.onAppClose();
    }
  }

  // ============================================
  // PERSISTENCE
  // ============================================

  Future<File> get _pluginsFile async {
    final dir = await getApplicationSupportDirectory();
    final pluginsDir = Directory('${dir.path}/plugins');
    if (!await pluginsDir.exists()) {
      await pluginsDir.create(recursive: true);
    }
    return File('${pluginsDir.path}/installed.json');
  }

  Future<void> _loadInstalledPlugins() async {
    try {
      final file = await _pluginsFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;

        _installedPluginIds.clear();
        _activePluginIds.clear();

        final installed = data['installed'] as List<dynamic>?;
        if (installed != null) {
          _installedPluginIds.addAll(installed.cast<String>());
        }

        final active = data['active'] as List<dynamic>?;
        if (active != null) {
          _activePluginIds.addAll(active.cast<String>());
        }
      }
    } catch (e) {
      // Ignore errors, start with empty state
    }
  }

  Future<void> _saveInstalledPlugins() async {
    try {
      final file = await _pluginsFile;
      final data = {
        'installed': _installedPluginIds.toList(),
        'active': _activePluginIds.toList(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (e) {
      // Ignore errors
    }
  }
}
