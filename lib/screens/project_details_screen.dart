import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'dart:convert';
import '../../theme/colors.dart';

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
    final packagesAsync = ref.watch(
      projectPackagesProvider(widget.projectPath),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.projectName),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.info), text: 'Overview'),
            Tab(icon: Icon(Icons.extension), text: 'Packages'),
            Tab(icon: Icon(Icons.settings), text: 'Management'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Overview
          packagesAsync.when(
            data: (packages) => _buildOverviewTab(packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          // Packages
          packagesAsync.when(
            data: (packages) => _buildPackagesTab(packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          // Management
          packagesAsync.when(
            data: (packages) => _buildManagementTab(packages),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(List<PackageConfig> packages) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Structure
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Project Structure',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  if (packages.isEmpty)
                    Text(
                      'No package.json files detected',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else if (packages.length == 1)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(
                          label: Text('📦 Single App (${packages[0].name})'),
                          backgroundColor: AppColors.accentBlue.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This is a standard single-package project',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(
                          label: Text(
                            '🏗️ Monorepo (${packages.length} packages)',
                          ),
                          backgroundColor: AppColors.accentOrange.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This monorepo contains multiple independent packages',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // AI Analysis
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
                        'AI Analysis',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._getProjectAnalysis(packages).map(
                    (insight) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(insight['icon'] ?? ''),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  insight['title'] ?? '',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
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

  Widget _buildPackagesTab(List<PackageConfig> packages) {
    if (packages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.extension_outlined,
              size: 64,
              color: AppColors.textMuted,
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
            title: Text(pkg.name),
            subtitle: Text(pkg.version ?? 'unknown'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pkg.description != null) ...[
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(pkg.description!),
                      const SizedBox(height: 16),
                    ],
                    Text('Path', style: Theme.of(context).textTheme.labelSmall),
                    Text(
                      pkg.path,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Scripts (${pkg.scripts.length})',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    if (pkg.scripts.isEmpty)
                      Text(
                        'No scripts defined',
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: pkg.scripts
                            .map(
                              (s) => Text(
                                '• $s',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            )
                            .toList(),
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

  Widget _buildManagementTab(List<PackageConfig> packages) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dependency Management',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          ...packages.asMap().entries.map(
            (entry) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.value.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              _runScript(entry.value.path, 'npm install'),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Install Dependencies'),
                        ),
                        FilledButton.icon(
                          onPressed: () =>
                              _runScript(entry.value.path, 'npm update'),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Update'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _showDependencies(entry.value),
                          icon: const Icon(Icons.list, size: 18),
                          label: Text(
                            '${entry.value.dependencies.length} deps',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _getProjectAnalysis(List<PackageConfig> packages) {
    final analysis = <Map<String, String>>[];

    if (packages.isEmpty) {
      analysis.add({
        'icon': '⚠️',
        'title': 'No Package Configuration',
        'description': 'No package.json files detected in this project',
      });
    } else if (packages.length == 1) {
      final pkg = packages[0];
      analysis.add({
        'icon': '📦',
        'title': 'Single Package Project',
        'description': '${pkg.dependencies.length} dependencies detected',
      });

      if (pkg.scripts.contains('dev') || pkg.scripts.contains('start')) {
        analysis.add({
          'icon': '▶️',
          'title': 'Development Ready',
          'description': 'Standard build scripts detected',
        });
      }
    } else {
      analysis.add({
        'icon': '🏗️',
        'title': 'Monorepo Detected',
        'description':
            '${packages.length} packages with ${packages.fold<int>(0, (sum, p) => sum + p.dependencies.length)} total dependencies',
      });

      analysis.add({
        'icon': '🔗',
        'title': 'Shared Resources',
        'description':
            'Consider shared tasks, configs, and accounts (e.g., FTP, API)',
      });
    }

    return analysis;
  }

  void _runScript(String packagePath, String command) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('🔄 Running: $command')));
  }

  void _showDependencies(PackageConfig pkg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${pkg.name} Dependencies'),
        content: SizedBox(
          width: 400,
          height: 400,
          child: ListView.builder(
            itemCount: pkg.dependencies.length,
            itemBuilder: (context, index) =>
                ListTile(title: Text(pkg.dependencies[index]), dense: true),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
