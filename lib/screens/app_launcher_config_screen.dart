import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/colors.dart';
import '../providers/persistent_storage_providers.dart';

/// Model for application launcher configuration
class AppLauncher {
  final String id;
  final String name;
  final String path;
  final String? icon;
  final String? description;
  final bool isInstalled;
  final String category; // 'IDE', 'Browser', 'Terminal', etc.

  AppLauncher({
    required this.id,
    required this.name,
    required this.path,
    this.icon,
    this.description,
    required this.isInstalled,
    required this.category,
  });

  /// Convert to Map for persistent storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'icon': icon,
      'description': description,
      'isInstalled': isInstalled,
      'category': category,
    };
  }

  /// Create from Map for persistent storage
  factory AppLauncher.fromMap(Map<String, dynamic> map) {
    return AppLauncher(
      id: map['id'] as String,
      name: map['name'] as String,
      path: map['path'] as String,
      icon: map['icon'] as String?,
      description: map['description'] as String?,
      isInstalled: map['isInstalled'] as bool? ?? false,
      category: map['category'] as String? ?? 'Other',
    );
  }
}

/// Model for emulator configuration
class Emulator {
  final String id;
  final String name;
  final String type; // 'android', 'ios', 'web'
  final String? version;
  final bool isInstalled;
  final String? path;
  final String? adbPath;

  Emulator({
    required this.id,
    required this.name,
    required this.type,
    this.version,
    required this.isInstalled,
    this.path,
    this.adbPath,
  });

  /// Convert to Map for persistent storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'version': version,
      'isInstalled': isInstalled,
      'path': path,
      'adbPath': adbPath,
    };
  }

  /// Create from Map for persistent storage
  factory Emulator.fromMap(Map<String, dynamic> map) {
    return Emulator(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      version: map['version'] as String?,
      isInstalled: map['isInstalled'] as bool? ?? false,
      path: map['path'] as String?,
      adbPath: map['adbPath'] as String?,
    );
  }
}

/// Provider for app launchers with persistent storage
final appLaunchersProvider = FutureProvider<List<AppLauncher>>((ref) async {
  final persistentLaunchers = await ref.watch(
    persistentAppLaunchersProvider.future,
  );
  if (persistentLaunchers.isNotEmpty) {
    return persistentLaunchers.map((map) => AppLauncher.fromMap(map)).toList();
  }

  // Return default launchers if none stored
  return [
    AppLauncher(
      id: 'vscode',
      name: 'VS Code',
      path: '/usr/bin/code',
      icon: '💻',
      description: 'Visual Studio Code',
      isInstalled: true,
      category: 'IDE',
    ),
    AppLauncher(
      id: 'intellij',
      name: 'IntelliJ IDEA',
      path: '/opt/idea/bin/idea.sh',
      icon: '🧠',
      description: 'IntelliJ IDEA IDE',
      isInstalled: false,
      category: 'IDE',
    ),
    AppLauncher(
      id: 'android-studio',
      name: 'Android Studio',
      path: '/opt/android-studio/bin/studio.sh',
      icon: '🤖',
      description: 'Android Development IDE',
      isInstalled: false,
      category: 'IDE',
    ),
    AppLauncher(
      id: 'xcode',
      name: 'Xcode',
      path: '/Applications/Xcode.app',
      icon: '🍎',
      description: 'iOS Development IDE',
      isInstalled: false,
      category: 'IDE',
    ),
    AppLauncher(
      id: 'chrome',
      name: 'Chrome',
      path: '/usr/bin/google-chrome',
      icon: '🔵',
      description: 'Google Chrome Browser',
      isInstalled: true,
      category: 'Browser',
    ),
    AppLauncher(
      id: 'firefox',
      name: 'Firefox',
      path: '/usr/bin/firefox',
      icon: '🦊',
      description: 'Firefox Browser',
      isInstalled: true,
      category: 'Browser',
    ),
  ];
});

/// Provider for emulators with persistent storage
final emulatorsProvider = FutureProvider<List<Emulator>>((ref) async {
  final persistentEmulators = await ref.watch(
    persistentEmulatorsProvider.future,
  );
  if (persistentEmulators.isNotEmpty) {
    return persistentEmulators.map((map) => Emulator.fromMap(map)).toList();
  }

  // Return default emulators if none stored
  return [
    Emulator(
      id: 'android-emulator',
      name: 'Android Emulator',
      type: 'android',
      version: '13.0',
      isInstalled: false,
      path: '~/Android/Sdk/emulator/emulator',
      adbPath: '~/Android/Sdk/platform-tools/adb',
    ),
    Emulator(
      id: 'ios-simulator',
      name: 'iOS Simulator',
      type: 'ios',
      version: '16.0',
      isInstalled: false,
      path: '/Applications/Xcode.app',
    ),
    Emulator(
      id: 'flutter-web',
      name: 'Flutter Web',
      type: 'web',
      isInstalled: true,
      path: 'flutter run -d web',
    ),
  ];
});

/// App Launcher/Emulator Configuration Screen
class AppLauncherConfigScreen extends ConsumerStatefulWidget {
  const AppLauncherConfigScreen({super.key});

  @override
  ConsumerState<AppLauncherConfigScreen> createState() =>
      _AppLauncherConfigScreenState();
}

class _AppLauncherConfigScreenState
    extends ConsumerState<AppLauncherConfigScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterCategory = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final launchersAsync = ref.watch(appLaunchersProvider);
    final emulatorsAsync = ref.watch(emulatorsProvider);

    return launchersAsync.when(
      data: (launchers) {
        return emulatorsAsync.when(
          data: (emulators) {
            final filteredLaunchers = _filterCategory == 'all'
                ? launchers
                : launchers
                      .where((l) => l.category == _filterCategory)
                      .toList();

            return _buildAppLauncherUI(context, filteredLaunchers, emulators);
          },
          loading: () => Container(
            color: AppColors.background,
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => Container(
            color: AppColors.background,
            child: Center(child: Text('Error loading emulators: $err')),
          ),
        );
      },
      loading: () => Container(
        color: AppColors.background,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Container(
        color: AppColors.background,
        child: Center(child: Text('Error loading launchers: $err')),
      ),
    );
  }

  Widget _buildAppLauncherUI(
    BuildContext context,
    List<AppLauncher> filteredLaunchers,
    List<Emulator> emulators,
  ) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderLight.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚙️ Application Configuration',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Configure IDEs, browsers, emulators, and marketplace plugins',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _showPluginMarketplace(context),
                      child: const Text('🛒 Plugin Marketplace'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab bar
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderLight.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.apps), text: 'Applications'),
                Tab(icon: Icon(Icons.phone_android), text: 'Emulators'),
                Tab(icon: Icon(Icons.extension), text: 'Plugins'),
              ],
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Applications tab
                _buildApplicationsTab(context, filteredLaunchers),
                // Emulators tab
                _buildEmulatorsTab(context, emulators),
                // Plugins tab
                _buildPluginsTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationsTab(
    BuildContext context,
    List<AppLauncher> launchers,
  ) {
    final categories = {'all': 'All', 'IDE': 'IDEs', 'Browser': 'Browsers'};

    return Column(
      children: [
        // Category filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: categories.entries.map((entry) {
                final isSelected = _filterCategory == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(entry.value),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _filterCategory = entry.key);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        // Applications list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: launchers.length,
            itemBuilder: (context, index) {
              final launcher = launchers[index];
              return _ApplicationCard(
                launcher: launcher,
                onLaunch: () => _launchApp(context, launcher),
                onConfigure: () => _configureApp(context, launcher),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmulatorsTab(BuildContext context, List<Emulator> emulators) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Android section
        _buildEmulatorSection(
          context,
          'Android',
          '🤖',
          emulators.where((e) => e.type == 'android').toList(),
        ),
        const SizedBox(height: 24),
        // iOS section
        _buildEmulatorSection(
          context,
          'iOS',
          '🍎',
          emulators.where((e) => e.type == 'ios').toList(),
        ),
        const SizedBox(height: 24),
        // Web section
        _buildEmulatorSection(
          context,
          'Web',
          '🌐',
          emulators.where((e) => e.type == 'web').toList(),
        ),
        const SizedBox(height: 24),
        // ADB Tools
        _buildAdbToolsSection(context),
      ],
    );
  }

  Widget _buildEmulatorSection(
    BuildContext context,
    String title,
    String icon,
    List<Emulator> emulators,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$icon $title Emulators',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...emulators.map((emulator) {
          return Card(
            color: AppColors.surface,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: AppColors.borderLight.withValues(alpha: 0.3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: emulator.isInstalled
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      emulator.isInstalled
                          ? Icons.check_circle
                          : Icons.cloud_download,
                      color: emulator.isInstalled ? Colors.green : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          emulator.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (emulator.version != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Version: ${emulator.version}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                        if (emulator.path != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Path: ${emulator.path}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontFamily: 'monospace',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: emulator.isInstalled
                        ? () => _launchEmulator(context, emulator)
                        : () => _downloadEmulator(context, emulator),
                    child: Text(emulator.isInstalled ? 'Launch' : 'Install'),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAdbToolsSection(BuildContext context) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔧 ADB Tools',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Android Debug Bridge utilities for device management',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.tonal(
                  onPressed: () => _showAdbDevices(context),
                  child: const Text('List Devices'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: () => _openAdbDocs(context),
                  child: const Text('ADB Docs'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: () => _downloadADB(context),
                  child: const Text('Download ADB'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPluginsTab(BuildContext context) {
    final plugins = [
      {
        'name': 'Marketplace Plugins',
        'icon': '🛒',
        'description': 'Browse and install community plugins',
        'count': '150+',
      },
      {
        'name': 'Dev Tools',
        'icon': '🛠️',
        'description': 'Compiler, formatter, and analysis tools',
        'count': '30+',
      },
      {
        'name': 'Build Systems',
        'icon': '🏗️',
        'description': 'Gradle, Maven, NPM, cargo integrations',
        'count': '15+',
      },
      {
        'name': 'Cloud Integrations',
        'icon': '☁️',
        'description': 'AWS, Azure, GCP, Firebase plugins',
        'count': '20+',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: plugins.map((plugin) {
        return Card(
          color: AppColors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: AppColors.borderLight.withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(plugin['icon']!, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plugin['name']!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plugin['description']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${plugin['count']} available',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.accentBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => _showPluginMarketplace(context),
                  child: const Text('Browse'),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _launchApp(BuildContext context, AppLauncher launcher) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Launching ${launcher.name}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _configureApp(BuildContext context, AppLauncher launcher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Configure ${launcher.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Executable Path',
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: launcher.path),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Arguments (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${launcher.name} configured!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _launchEmulator(BuildContext context, Emulator emulator) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting ${emulator.name}...'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _downloadEmulator(BuildContext context, Emulator emulator) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening download page for ${emulator.name}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAdbDevices(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connected Devices'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No devices connected',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            const Text(
              'Connect an Android device or start an emulator to see devices here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openAdbDocs(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening ADB documentation...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _downloadADB(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening Android SDK Platform Tools download page...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showPluginMarketplace(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.borderLight.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      '🛒 Plugin Marketplace',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: 64,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Plugin Marketplace',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Browse and install plugins from the community marketplace',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Visit Marketplace'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Application card widget
class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.launcher,
    required this.onLaunch,
    required this.onConfigure,
  });

  final AppLauncher launcher;
  final VoidCallback onLaunch;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: launcher.isInstalled
              ? AppColors.accentGreen.withValues(alpha: 0.3)
              : AppColors.borderLight.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: launcher.isInstalled
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  launcher.icon ?? '📦',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        launcher.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (launcher.isInstalled)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Installed',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Not installed',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (launcher.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      launcher.description!,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (launcher.isInstalled)
              FilledButton.icon(
                onPressed: onLaunch,
                icon: const Icon(Icons.play_arrow, size: 16),
                label: const Text('Launch'),
              )
            else
              OutlinedButton(
                onPressed: onConfigure,
                child: const Text('Configure'),
              ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onConfigure,
              icon: const Icon(Icons.settings, size: 16),
              label: const Text('Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
