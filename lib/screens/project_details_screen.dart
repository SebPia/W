import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'dart:convert';
import '../theme/colors.dart';

/// Model for detected package.json
class PackageConfig {
  final String path;
  final String name;
  final String? version;
  final String? description;
  final List<String> scripts;
  final List<String> dependencies;
  final Map<String, dynamic> raw;

  PackageConfig({
    required this.path,
    required this.name,
    this.version,
    this.description,
    required this.scripts,
    required this.dependencies,
    required this.raw,
  });

  static Future<PackageConfig?> fromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) return null;

      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;

      final scripts =
          (json['scripts'] as Map<String, dynamic>?)?.keys.toList() ?? [];
      final deps = <String>[
        ...(json['dependencies'] as Map<String, dynamic>?)?.keys ?? [],
        ...(json['devDependencies'] as Map<String, dynamic>?)?.keys ?? [],
      ];

      return PackageConfig(
        path: filePath,
        name: json['name'] ?? 'Unknown',
        version: json['version'],
        description: json['description'],
        scripts: scripts,
        dependencies: deps,
        raw: json,
      );
    } catch (e) {
      return null;
    }
  }
}

/// Model for detected project type
class ProjectType {
  final String name;
  final IconData icon;
  final Color color;
  final List<String> runCommands;
  final bool hasMobile;
  final bool hasWeb;
  final bool hasDesktop;

  const ProjectType({
    required this.name,
    required this.icon,
    required this.color,
    required this.runCommands,
    this.hasMobile = false,
    this.hasWeb = false,
    this.hasDesktop = false,
  });

  static ProjectType detect(String projectPath, List<PackageConfig> packages) {
    // Check for Flutter
    final pubspecFile = File('$projectPath/pubspec.yaml');
    if (pubspecFile.existsSync()) {
      final content = pubspecFile.readAsStringSync();
      if (content.contains('flutter:')) {
        return const ProjectType(
          name: 'Flutter',
          icon: Icons.flutter_dash,
          color: Colors.blue,
          runCommands: ['flutter run', 'flutter build'],
          hasMobile: true,
          hasWeb: true,
          hasDesktop: true,
        );
      }
      return const ProjectType(
        name: 'Dart',
        icon: Icons.code,
        color: Colors.teal,
        runCommands: ['dart run'],
      );
    }

    // Check for React/Next.js
    for (final pkg in packages) {
      if (pkg.dependencies.contains('react')) {
        if (pkg.dependencies.contains('next')) {
          return const ProjectType(
            name: 'Next.js',
            icon: Icons.web,
            color: Colors.black,
            runCommands: ['npm run dev', 'npm run build'],
            hasWeb: true,
          );
        }
        if (pkg.dependencies.contains('react-native')) {
          return const ProjectType(
            name: 'React Native',
            icon: Icons.phone_android,
            color: Colors.cyan,
            runCommands: ['npm start', 'npm run android', 'npm run ios'],
            hasMobile: true,
          );
        }
        return const ProjectType(
          name: 'React',
          icon: Icons.web,
          color: Colors.cyan,
          runCommands: ['npm start', 'npm run build'],
          hasWeb: true,
        );
      }
      if (pkg.dependencies.contains('vue')) {
        return const ProjectType(
          name: 'Vue.js',
          icon: Icons.web,
          color: Colors.green,
          runCommands: ['npm run serve', 'npm run build'],
          hasWeb: true,
        );
      }
      if (pkg.dependencies.contains('express') || pkg.dependencies.contains('fastify')) {
        return const ProjectType(
          name: 'Node.js API',
          icon: Icons.dns,
          color: Colors.green,
          runCommands: ['npm start', 'npm run dev'],
        );
      }
    }

    // Check for Python
    final requirementsFile = File('$projectPath/requirements.txt');
    final pyprojectFile = File('$projectPath/pyproject.toml');
    if (requirementsFile.existsSync() || pyprojectFile.existsSync()) {
      return const ProjectType(
        name: 'Python',
        icon: Icons.code,
        color: Colors.yellow,
        runCommands: ['python main.py', 'pip install -r requirements.txt'],
      );
    }

    return const ProjectType(
      name: 'Unknown',
      icon: Icons.folder,
      color: Colors.grey,
      runCommands: [],
    );
  }
}

/// Provider to detect all package.json files in a project
final projectPackagesProvider =
    FutureProvider.family<List<PackageConfig>, String>((
      ref,
      projectPath,
    ) async {
      final packages = <PackageConfig>[];

      try {
        final dir = Directory(projectPath);

        // Recursively search for package.json files
        await for (final entity in dir.list(recursive: true)) {
          if (entity is File && entity.path.endsWith('package.json')) {
            // Skip node_modules
            if (entity.path.contains('node_modules')) continue;

            final pkg = await PackageConfig.fromFile(entity.path);
            if (pkg != null) packages.add(pkg);
          }
        }
      } catch (e) {
        // Handle errors
      }

      return packages;
    });

/// Project Details Screen
class ProjectDetailsScreen extends ConsumerStatefulWidget {
  final String projectPath;
  final String projectName;

  const ProjectDetailsScreen({
    required this.projectPath,
    required this.projectName,
    super.key,
  });

  @override
  ConsumerState<ProjectDetailsScreen> createState() =>
      _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends ConsumerState<ProjectDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isDevMode = true;
  bool _isRunning = false;
  String? _runningPlatform;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(
      projectPackagesProvider(widget.projectPath),
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      appBar: AppBar(
        title: Text(widget.projectName),
        elevation: 0,
        actions: [
          // Dev/Prod Mode Toggle
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceThemed(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildModeChip('DEV', _isDevMode, () => setState(() => _isDevMode = true)),
                _buildModeChip('PROD', !_isDevMode, () => setState(() => _isDevMode = false)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Open in File Manager',
            onPressed: () => context.go('/files?path=${Uri.encodeComponent(widget.projectPath)}'),
          ),
          IconButton(
            icon: const Icon(Icons.terminal),
            tooltip: 'Open Terminal',
            onPressed: () => context.go('/terminal'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Overview'),
            Tab(icon: Icon(Icons.play_arrow), text: 'Run'),
            Tab(icon: Icon(Icons.extension), text: 'Packages'),
            Tab(icon: Icon(Icons.storage), text: 'Data'),
            Tab(icon: Icon(Icons.smart_toy), text: 'AI Context'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Overview
          packagesAsync.when(
            data: (packages) => _buildOverviewTab(context, packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          // Run
          packagesAsync.when(
            data: (packages) => _buildRunTab(context, packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          // Packages
          packagesAsync.when(
            data: (packages) => _buildPackagesTab(context, packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          // Data (DB, Passwords)
          _buildDataTab(context),
          // AI Context
          _buildAIContextTab(context),
        ],
      ),
    );
  }

  Widget _buildModeChip(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? (label == 'DEV' ? AppColors.accentOrange : AppColors.accentGreen)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : AppColors.textMutedThemed(context),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, List<PackageConfig> packages) {
    final projectType = ProjectType.detect(widget.projectPath, packages);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: projectType.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(projectType.icon, size: 32, color: projectType.color),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.projectName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Chip(
                              label: Text(projectType.name),
                              backgroundColor: projectType.color.withValues(alpha: 0.2),
                              labelStyle: TextStyle(color: projectType.color),
                            ),
                            const SizedBox(width: 8),
                            if (projectType.hasMobile)
                              _buildPlatformBadge(Icons.phone_android, 'Mobile'),
                            if (projectType.hasWeb)
                              _buildPlatformBadge(Icons.web, 'Web'),
                            if (projectType.hasDesktop)
                              _buildPlatformBadge(Icons.desktop_windows, 'Desktop'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quick Stats
          Text('Statistics', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard(context, '${packages.length}', 'Packages', Icons.extension, AppColors.accentBlue),
              const SizedBox(width: 12),
              _buildStatCard(context, '${packages.fold<int>(0, (sum, p) => sum + p.dependencies.length)}', 'Dependencies', Icons.link, AppColors.accentPurple),
              const SizedBox(width: 12),
              _buildStatCard(context, '${packages.fold<int>(0, (sum, p) => sum + p.scripts.length)}', 'Scripts', Icons.code, AppColors.accentGreen),
              const SizedBox(width: 12),
              _buildStatCard(context, _isDevMode ? 'DEV' : 'PROD', 'Mode', Icons.settings, _isDevMode ? AppColors.accentOrange : AppColors.accentGreen),
            ],
          ),
          const SizedBox(height: 24),

          // AI Insights
          Card(
            color: AppColors.accentBlue.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.smart_toy),
                      const SizedBox(width: 8),
                      Text(
                        'AI Insights',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._getProjectInsights(packages, projectType).map(
                    (insight) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(insight['icon'] ?? '', style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  insight['title'] ?? '',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                Text(
                                  insight['description'] ?? '',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformBadge(IconData icon, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceThemed(context),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 16, color: AppColors.textSecondaryThemed(context)),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRunTab(BuildContext context, List<PackageConfig> packages) {
    final projectType = ProjectType.detect(widget.projectPath, packages);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Platform Run Buttons
          Text('Run on Platform', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              if (projectType.hasMobile) ...[
                _buildRunButton(
                  context,
                  icon: Icons.phone_android,
                  label: 'Android',
                  color: Colors.green,
                  isRunning: _isRunning && _runningPlatform == 'android',
                  onPressed: () => _runProject('android'),
                ),
                const SizedBox(width: 12),
                _buildRunButton(
                  context,
                  icon: Icons.phone_iphone,
                  label: 'iOS',
                  color: Colors.grey,
                  isRunning: _isRunning && _runningPlatform == 'ios',
                  onPressed: () => _runProject('ios'),
                ),
                const SizedBox(width: 12),
              ],
              if (projectType.hasWeb)
                _buildRunButton(
                  context,
                  icon: Icons.web,
                  label: 'Web',
                  color: Colors.blue,
                  isRunning: _isRunning && _runningPlatform == 'web',
                  onPressed: () => _runProject('web'),
                ),
              if (projectType.hasDesktop) ...[
                const SizedBox(width: 12),
                _buildRunButton(
                  context,
                  icon: Icons.desktop_windows,
                  label: 'Linux',
                  color: Colors.orange,
                  isRunning: _isRunning && _runningPlatform == 'linux',
                  onPressed: () => _runProject('linux'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 32),

          // Available Scripts
          Text('Available Scripts', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (packages.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No package.json found',
                    style: TextStyle(color: AppColors.textMutedThemed(context)),
                  ),
                ),
              ),
            )
          else
            ...packages.map((pkg) => Card(
              child: ExpansionTile(
                leading: const Icon(Icons.folder),
                title: Text(pkg.name),
                subtitle: Text('${pkg.scripts.length} scripts'),
                children: pkg.scripts.map((script) => ListTile(
                  leading: const Icon(Icons.play_circle_outline),
                  title: Text(script),
                  trailing: FilledButton(
                    onPressed: () => _runScript(pkg.path, script),
                    child: const Text('Run'),
                  ),
                )).toList(),
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildRunButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required bool isRunning,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: isRunning ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: isRunning ? Border.all(color: AppColors.success, width: 2) : null,
                  ),
                  child: isRunning
                      ? const CircularProgressIndicator()
                      : Icon(icon, size: 32, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (isRunning)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'RUNNING',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackagesTab(BuildContext context, List<PackageConfig> packages) {
    if (packages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.extension_outlined,
              size: 64,
              color: AppColors.textMutedThemed(context),
            ),
            const SizedBox(height: 16),
            Text(
              'No packages found',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: packages.length,
      itemBuilder: (context, index) {
        final pkg = packages[index];
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.inventory_2),
            title: Text(pkg.name),
            subtitle: Text(pkg.version ?? 'unknown'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pkg.description != null) ...[
                      Text('Description', style: Theme.of(context).textTheme.labelSmall),
                      Text(pkg.description!),
                      const SizedBox(height: 16),
                    ],
                    Text('Path', style: Theme.of(context).textTheme.labelSmall),
                    Text(
                      pkg.path,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () => _runScript(pkg.path, 'npm install'),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Install'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _runScript(pkg.path, 'npm update'),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Update'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Database Connections
          Text('Database Connections', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accentPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.storage, color: AppColors.accentPurple),
              ),
              title: const Text('Project Database'),
              subtitle: const Text('Connect to project-specific database'),
              trailing: FilledButton(
                onPressed: () => context.go('/database'),
                child: const Text('Open'),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Saved Passwords
          Text('Saved Passwords', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.vpn_key),
                  title: const Text('API Keys'),
                  subtitle: const Text('Manage project API keys'),
                  trailing: IconButton(
                    icon: const Icon(Icons.visibility_off),
                    onPressed: () {},
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock),
                  title: const Text('Database Credentials'),
                  subtitle: const Text('View saved DB passwords'),
                  trailing: IconButton(
                    icon: const Icon(Icons.visibility_off),
                    onPressed: () {},
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud),
                  title: const Text('FTP/SSH Credentials'),
                  subtitle: const Text('Server access credentials'),
                  trailing: IconButton(
                    icon: const Icon(Icons.visibility_off),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go('/passwords'),
            icon: const Icon(Icons.key),
            label: const Text('Open Password Manager'),
          ),
          const SizedBox(height: 24),

          // Environment Variables
          Text('Environment', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(_isDevMode ? '.env.development' : '.env.production'),
                        backgroundColor: _isDevMode
                            ? AppColors.accentOrange.withValues(alpha: 0.2)
                            : AppColors.accentGreen.withValues(alpha: 0.2),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceThemed(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderThemed(context)),
                    ),
                    child: Text(
                      'DATABASE_URL=...\nAPI_KEY=...\nNODE_ENV=${_isDevMode ? 'development' : 'production'}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.textSecondaryThemed(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIContextTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Context Header
          Card(
            color: AppColors.accentPink.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.smart_toy, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Project Context',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Configure how AI understands and interacts with this project',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => context.go('/ai'),
                    icon: const Icon(Icons.chat),
                    label: const Text('Open AI Chat'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Project Instructions
          Text('Project Instructions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom instructions for AI when working with this project:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Example: Use Polish for comments. Follow clean architecture. Prefer functional components...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: () {},
                        child: const Text('Save'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text('Generate from code'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Code Style Preferences
          Text('Code Style', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Prefer functional components'),
                  subtitle: const Text('Use functions instead of classes where possible'),
                  value: true,
                  onChanged: (v) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('TypeScript strict mode'),
                  subtitle: const Text('Enforce strict type checking'),
                  value: true,
                  onChanged: (v) {},
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Comment language'),
                  subtitle: const Text('Language for code comments'),
                  trailing: DropdownButton<String>(
                    value: 'Polish',
                    items: ['English', 'Polish', 'German'].map((e) =>
                      DropdownMenuItem(value: e, child: Text(e))
                    ).toList(),
                    onChanged: (v) {},
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // AI Training Feedback
          Text('Training Feedback', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildFeedbackStat(context, '24', 'Total', AppColors.accentBlue),
                      _buildFeedbackStat(context, '18', 'Good', AppColors.success),
                      _buildFeedbackStat(context, '6', 'Needs work', AppColors.warning),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.history),
                    label: const Text('View Feedback History'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackStat(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  List<Map<String, String>> _getProjectInsights(List<PackageConfig> packages, ProjectType projectType) {
    final insights = <Map<String, String>>[];

    insights.add({
      'icon': '📦',
      'title': '${projectType.name} Project',
      'description': 'Detected ${packages.length} package(s) with ${packages.fold<int>(0, (sum, p) => sum + p.dependencies.length)} dependencies',
    });

    if (projectType.hasMobile || projectType.hasWeb) {
      final platforms = <String>[];
      if (projectType.hasMobile) platforms.add('mobile');
      if (projectType.hasWeb) platforms.add('web');
      if (projectType.hasDesktop) platforms.add('desktop');
      insights.add({
        'icon': '🚀',
        'title': 'Multi-platform Ready',
        'description': 'Can be deployed to: ${platforms.join(', ')}',
      });
    }

    if (_isDevMode) {
      insights.add({
        'icon': '🔧',
        'title': 'Development Mode',
        'description': 'Hot reload enabled, debug tools available',
      });
    } else {
      insights.add({
        'icon': '✅',
        'title': 'Production Mode',
        'description': 'Optimized build, minification enabled',
      });
    }

    return insights;
  }

  void _runProject(String platform) {
    setState(() {
      _isRunning = true;
      _runningPlatform = platform;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Starting $platform... (${_isDevMode ? 'dev' : 'prod'} mode)')),
    );

    // Simulate running
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isRunning = false;
          _runningPlatform = null;
        });
      }
    });
  }

  void _runScript(String packagePath, String script) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Running: $script')),
    );
  }
}
