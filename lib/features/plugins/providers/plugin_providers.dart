import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/plugin.dart';
import '../models/plugin_info.dart';
import '../services/plugin_manager.dart';
import '../services/license_manager.dart';
import '../data/plugin_repository.dart';
import '../../settings/providers/ai_configured_provider.dart';

/// Provider for the PluginRepository singleton
final pluginRepositoryProvider = Provider<PluginRepository>((ref) {
  return PluginRepository.instance;
});

/// Provider for the LicenseManager singleton
final licenseManagerProvider = Provider<LicenseManager>((ref) {
  return LicenseManager.instance;
});

/// Provider for the PluginManager singleton
final pluginManagerProvider = Provider<PluginManager>((ref) {
  return PluginManager.instance;
});

/// Provider for initialization state
final pluginManagerInitProvider = FutureProvider<void>((ref) async {
  final manager = ref.watch(pluginManagerProvider);
  await manager.initialize();
});

/// Provider for all available plugins with their current status
final availablePluginsProvider = Provider<List<PluginInfo>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  return manager.getAllPluginsWithStatus();
});

/// Provider for installed plugin IDs
final installedPluginIdsProvider = Provider<Set<String>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  return manager.installedPluginIds;
});

/// Provider for installed plugins (full info)
final installedPluginsProvider = Provider<List<PluginInfo>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  final installedIds = manager.installedPluginIds;
  return manager
      .getAllPluginsWithStatus()
      .where((p) => installedIds.contains(p.id))
      .toList();
});

/// Provider for active plugin IDs
final activePluginIdsProvider = Provider<Set<String>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  return manager.activePluginIds;
});

/// Provider for active plugins
final activePluginsProvider = Provider<List<Plugin>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  return manager.activePlugins;
});

/// Provider for sidebar items from active plugins
/// Filters out AI tools if they're not configured
final pluginSidebarItemsProvider = Provider<List<SidebarItem>>((ref) {
  ref.watch(pluginManagerInitProvider);
  ref.watch(pluginStateProvider);
  final manager = ref.watch(pluginManagerProvider);
  final aiConfigured = ref.watch(aiToolsConfiguredProvider);

  // Get all sidebar items from active plugins
  final allItems = manager.getSidebarItems();

  // Filter out AI-related plugins if not configured
  if (!aiConfigured) {
    // Remove AI plugin (lm-studio) from sidebar if AI not configured
    return allItems.where((item) {
      // Check if this is an AI-related plugin route
      final route = item.route.toString();
      return !route.contains('/ai');
    }).toList();
  }

  return allItems;
});

/// Provider for a specific plugin's info
final pluginInfoProvider = Provider.family<PluginInfo?, String>((ref, id) {
  ref.watch(pluginStateProvider);
  final plugins = ref.watch(availablePluginsProvider);
  try {
    return plugins.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
});

/// Provider for plugins by category
final pluginsByCategoryProvider =
    Provider.family<List<PluginInfo>, PluginCategory>((ref, category) {
      ref.watch(pluginStateProvider);
      final plugins = ref.watch(availablePluginsProvider);
      return plugins.where((p) => p.category == category).toList();
    });

/// State notifier for plugin state changes
/// This is used to trigger rebuilds when plugins are installed/uninstalled/activated/deactivated
class PluginStateNotifier extends StateNotifier<int> {
  PluginStateNotifier() : super(0);

  void notifyChange() {
    state = state + 1;
  }
}

final pluginStateProvider = StateNotifierProvider<PluginStateNotifier, int>((
  ref,
) {
  return PluginStateNotifier();
});

/// Actions for managing plugins
class PluginActions {
  PluginActions(this.ref);
  final Ref ref;

  PluginManager get _manager => ref.read(pluginManagerProvider);
  PluginStateNotifier get _notifier => ref.read(pluginStateProvider.notifier);

  Future<bool> installPlugin(String pluginId) async {
    final result = await _manager.installPlugin(pluginId);
    if (result) {
      _notifier.notifyChange();
    }
    return result;
  }

  Future<bool> uninstallPlugin(String pluginId) async {
    final result = await _manager.uninstallPlugin(pluginId);
    if (result) {
      _notifier.notifyChange();
    }
    return result;
  }

  Future<bool> activatePlugin(String pluginId) async {
    final result = await _manager.activatePlugin(pluginId);
    if (result) {
      _notifier.notifyChange();
    }
    return result;
  }

  Future<bool> deactivatePlugin(String pluginId) async {
    final result = await _manager.deactivatePlugin(pluginId);
    if (result) {
      _notifier.notifyChange();
    }
    return result;
  }

  /// Toggle plugin activation
  Future<bool> togglePlugin(String pluginId) async {
    if (_manager.isActive(pluginId)) {
      return deactivatePlugin(pluginId);
    } else {
      return activatePlugin(pluginId);
    }
  }
}

/// Provider for plugin actions
final pluginActionsProvider = Provider<PluginActions>((ref) {
  return PluginActions(ref);
});

/// Provider for license initialization
final licenseManagerInitProvider = FutureProvider<void>((ref) async {
  final manager = ref.watch(licenseManagerProvider);
  await manager.initialize();
});

/// Provider for plugin license status
final pluginLicenseProvider = Provider.family<LicenseInfo?, String>((
  ref,
  pluginId,
) {
  ref.watch(licenseManagerInitProvider);
  ref.watch(licenseStateProvider);
  final manager = ref.watch(licenseManagerProvider);
  return manager.getLicense(pluginId);
});

/// Provider for all licensed plugin IDs
final licensedPluginIdsProvider = Provider<List<String>>((ref) {
  ref.watch(licenseManagerInitProvider);
  ref.watch(licenseStateProvider);
  final manager = ref.watch(licenseManagerProvider);
  return manager.getLicensedPlugins();
});

/// State notifier for license state changes
class LicenseStateNotifier extends StateNotifier<int> {
  LicenseStateNotifier() : super(0);

  void notifyChange() {
    state = state + 1;
  }
}

final licenseStateProvider = StateNotifierProvider<LicenseStateNotifier, int>((
  ref,
) {
  return LicenseStateNotifier();
});

/// Actions for managing licenses
class LicenseActions {
  LicenseActions(this.ref);
  final Ref ref;

  LicenseManager get _manager => ref.read(licenseManagerProvider);
  LicenseStateNotifier get _notifier => ref.read(licenseStateProvider.notifier);

  Future<LicenseInfo> activateLicense({
    required String pluginId,
    required String licenseKey,
    String? email,
  }) async {
    final result = await _manager.activateLicense(
      pluginId: pluginId,
      licenseKey: licenseKey,
      email: email,
    );
    _notifier.notifyChange();
    return result;
  }

  Future<void> deactivateLicense(String pluginId) async {
    await _manager.deactivateLicense(pluginId);
    _notifier.notifyChange();
  }

  Future<void> refreshLicenses() async {
    await _manager.refreshLicenses();
    _notifier.notifyChange();
  }
}

/// Provider for license actions
final licenseActionsProvider = Provider<LicenseActions>((ref) {
  return LicenseActions(ref);
});
