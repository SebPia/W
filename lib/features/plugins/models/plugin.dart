import 'package:flutter/material.dart';
import 'plugin_info.dart';

/// Abstract base class for all plugins
///
/// Plugins can:
/// - Add sidebar navigation items
/// - Add settings panels
/// - Register routes
/// - Respond to lifecycle events (install, uninstall, activate, deactivate)
abstract class Plugin {
  /// Unique plugin identifier (must match PluginInfo.id)
  String get id;

  /// Plugin display name
  String get name;

  /// Plugin info for display in marketplace
  PluginInfo get info;

  /// Whether this plugin is currently active
  bool get isActive;

  /// Optional sidebar navigation item
  /// Return null if this plugin doesn't need a sidebar entry
  SidebarItem? get sidebarItem;

  /// Optional settings panel widget
  /// Return null if this plugin doesn't have settings
  Widget? get settingsPanel;

  /// Routes this plugin provides
  /// Format: ['/plugin-id', '/plugin-id/subpage']
  List<String> get routes;

  /// Build the main screen widget for this plugin
  Widget buildScreen(BuildContext context);

  /// Called when the plugin is installed
  Future<void> onInstall();

  /// Called when the plugin is uninstalled
  Future<void> onUninstall();

  /// Called when the plugin is activated
  Future<void> onActivate();

  /// Called when the plugin is deactivated
  Future<void> onDeactivate();

  /// Called when the app starts (for active plugins only)
  Future<void> onAppStart() async {}

  /// Called when the app is about to close
  Future<void> onAppClose() async {}
}

/// Sidebar navigation item for plugins
class SidebarItem {
  const SidebarItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
    this.color,
    this.badge,
    this.order = 100,
  });

  /// Unique identifier
  final String id;

  /// Display label
  final String label;

  /// Icon to show
  final IconData icon;

  /// Route path (e.g., '/terminal')
  final String route;

  /// Accent color for this item
  final Color? color;

  /// Optional badge text (e.g., '3' for notifications)
  final String? badge;

  /// Order in the sidebar (lower = higher)
  final int order;
}

/// Mixin for plugins that need to store settings
mixin PluginSettingsMixin on Plugin {
  /// Load plugin-specific settings
  Future<Map<String, dynamic>> loadSettings();

  /// Save plugin-specific settings
  Future<void> saveSettings(Map<String, dynamic> settings);
}

/// Mixin for plugins that provide services
mixin PluginServiceMixin on Plugin {
  /// Check if the underlying service is available (e.g., git is installed)
  Future<bool> isServiceAvailable();

  /// Get service version (e.g., 'git version 2.34.1')
  Future<String?> getServiceVersion();
}

/// Base implementation with common functionality
abstract class BasePlugin implements Plugin {
  BasePlugin({this.active = false});

  bool active;

  @override
  bool get isActive => active;

  @override
  SidebarItem? get sidebarItem => null;

  @override
  Widget? get settingsPanel => null;

  @override
  List<String> get routes => ['/$id'];

  @override
  Future<void> onInstall() async {}

  @override
  Future<void> onUninstall() async {}

  @override
  Future<void> onActivate() async {
    active = true;
  }

  @override
  Future<void> onDeactivate() async {
    active = false;
  }

  @override
  Future<void> onAppStart() async {}

  @override
  Future<void> onAppClose() async {}
}
