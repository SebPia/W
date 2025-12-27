import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/theme/providers/theme_provider.dart';
import '../features/projects/providers/projects_providers.dart';
import '../theme/colors.dart';
import '../models/service_info.dart';
import '../services/service_api.dart';
import '../plugins/terminal/widgets/bottom_terminal_overlay.dart';
import '../widgets/performance_monitor.dart';
import '../widgets/recent_activity_feed.dart';
import '../widgets/notifications_center.dart';
import '../widgets/quick_actions_bar.dart';
import '../widgets/command_palette.dart' as cmd;
import '../features/ai_assistant/ai_assistant_provider.dart';
import '../features/ai_assistant/widgets/tutorial_overlay.dart';
import '../features/ai_assistant/widgets/ai_overlay.dart';
import '../features/ai_assistant/models/app_context.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key, required this.serviceApi});

  final ServiceApi serviceApi;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  ServiceApi get _serviceApi => widget.serviceApi;

  ServiceInfo? _info;
  Object? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final info = await _serviceApi.getInfo();
      if (!mounted) return;
      setState(() => _info = info);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await action();
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    final isMobile = MediaQuery.of(context).size.width < 900;

    // Update AI context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(aiAssistantProvider.notifier).updateContext(
            AppContext(
              currentRoute: '/dashboard',
              currentScreen: 'Dashboard',
              const QuickHelpButton(),
              const SizedBox(width: 8),
              screenData: {
                'serviceInfo': info,
                'loading': _loading,
              },
              availableActions: ['refresh', 'view-projects', 'open-terminal'],
            ),
          );
    });

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('pmstack'),
            actions: [
              const NotificationsCenter(),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _loading ? null : _refresh,
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
              ),
              Consumer(
                builder: (context, ref, _) => Row(
                  children: [
                    IconButton(
                      tooltip: 'Command Palette (Ctrl+P)',
                      onPressed: () => cmd.CommandPalette.show(
                        context,
                        _buildCommands(context),
                      ),
                      icon: const Icon(Icons.search),
                    ),
                    IconButton(
                      tooltip: 'Light theme',
                      onPressed: () => ref
                          .read(themeControllerProvider.notifier)
                          .setMode(ThemeMode.light),
                      icon: const Icon(Icons.light_mode),
                    ),
                    IconButton(
                      tooltip: 'Dark theme',
                      onPressed: () => ref
                          .read(themeControllerProvider.notifier)
                          .setMode(ThemeMode.dark),
                      icon: const Icon(Icons.dark_mode),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go('/files'),
                icon: const Icon(Icons.folder, size: 18),
                label: const Text('Files'),
              ),
              TextButton.icon(
                onPressed: () => context.go('/software'),
                icon: const Icon(Icons.apps, size: 18),
                label: const Text('Software'),
              ),
              TextButton.icon(
                onPressed: () => context.go('/settings'),
                icon: const Icon(Icons.settings, size: 18),
                label: const Text('Settings'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back to PM Stack',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Manage your projects, services, and development tools from one place',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        AppColors.textSecondaryThemed(context),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      _StatusCard(
                        loading: _loading,
                        status: info?.status ?? ServiceStatus.unknown,
                        version: info?.version,
                        error: _error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Quick Actions
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _runAction(() => _serviceApi.start()),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start'),
                      ),
                      FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _runAction(() => _serviceApi.stop()),
                        icon: const Icon(Icons.stop),
                        label: const Text('Stop'),
                      ),
                      FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _runAction(() => _serviceApi.restart()),
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Restart'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _runAction(() => _serviceApi.openLogs()),
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Open logs'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Popular Services Grid
                  Text(
                    'Popular Services',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _ServiceCard(
                        title: 'Git',
                        icon: Icons.integration_instructions,
                        color: AppColors.categoryVersionControl,
                        onTap: () => context.go('/git'),
                        statusText: 'v2.43.0',
                      ),
                      _ServiceCard(
                        title: 'Docker',
                        icon: Icons.favorite_border,
                        color: AppColors.categoryContainers,
                        onTap: () => context.go('/docker'),
                        isRunning: info?.status == ServiceStatus.running,
                        statusText: info?.status == ServiceStatus.running
                            ? '3 containers'
                            : 'Stopped',
                      ),
                      _ServiceCard(
                        title: 'Database',
                        icon: Icons.storage,
                        color: AppColors.categoryDatabases,
                        onTap: () => context.go('/database'),
                        statusText: 'MySQL, PostgreSQL',
                      ),
                      _ServiceCard(
                        title: 'Terminal',
                        icon: Icons.terminal,
                        color: AppColors.categoryDevelopment,
                        onTap: () {
                          // Toggle bottom terminal overlay (Ctrl+` also works)
                          ref
                              .read(bottomTerminalVisibleProvider.notifier)
                              .state = !ref.read(bottomTerminalVisibleProvider);
                        },
                        statusText: 'Ctrl+` toggle',
                      ),
                      _ServiceCard(
                        title: 'AI',
                        icon: Icons.auto_awesome,
                        color: AppColors.categoryAiTools,
                        onTap: () => context.go('/ai'),
                        statusText: 'LM Studio',
                      ),
                      _ServiceCard(
                        title: 'Screen Share',
                        icon: Icons.screen_share,
                        color: AppColors.accentPurple,
                        onTap: () => context.go('/screen-share'),
                        statusText: 'Premium',
                      ),
                      _ServiceCard(
                        title: 'Block Editor',
                        icon: Icons.dashboard_customize,
                        color: AppColors.accentPink,
                        onTap: () => context.go('/block-editor'),
                        statusText: 'Page Builder',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Recent Projects
                  Consumer(
                    builder: (context, ref, _) {
                      final projectsAsync = ref.watch(allProjectsProvider);
                      return projectsAsync.when(
                        data: (projects) {
                          final topProjects = projects.take(3).toList();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Projects',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  TextButton(
                                    onPressed: () => context.go('/projects'),
                                    child: const Text('View all'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (topProjects.isEmpty)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.folder_off,
                                            size: 48,
                                            color: AppColors.textMutedThemed(
                                              context,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No projects yet',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          FilledButton.icon(
                                            onPressed: () =>
                                                context.go('/projects'),
                                            icon: const Icon(Icons.add),
                                            label: const Text('Create Project'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: topProjects.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final project = topProjects[index];
                                    return Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.folder,
                                              size: 32,
                                              color: AppColors.accentBlue,
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    project.name,
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleMedium,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    project.description ??
                                                        'No description',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.bodySmall,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () => context.go(
                                                '/projects?path=${Uri.encodeComponent(project.path)}',
                                              ),
                                              child: const Text('Open'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          );
                        },
                        loading: () => CircularProgressIndicator(),
                        error: (err, stack) => Text('Error: $err'),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  // Performance Monitor & Activity Feed - New Widgets
                  if (!isMobile)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          flex: 2,
                          child: PerformanceMonitor(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 3,
                          child: const RecentActivityFeed(),
                        ),
                      ],
                    ),
                  if (isMobile) ...[
                    const PerformanceMonitor(),
                    const SizedBox(height: 16),
                    const RecentActivityFeed(),
                  ],
                  const SizedBox(height: 32),
                  // Settings Tip
                  Card(
                    color:
                        AppColors.surfaceThemed(context).withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: AppColors.accentBlue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Customize your workspace',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Configure commands and services in app support directory: service_config.json',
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
        ),
        // AI Tutorial Overlay
        const TutorialOverlay(),
        // AI Floating Assistant Button (from AIOverlay)
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () {
              // Show AI Overlay with full help
              showDialog(
                context: context,
                builder: (context) => const Dialog(
                  child: SizedBox(
                    width: 800,
                    height: 600,
                    child: AIOverlay(
                      child: SizedBox.shrink(),
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.psychology),
            label: const Text('AI Pomoc'),
            backgroundColor: Colors.purple,
          ),
        ),
      ],
    );
  }

  // Helper method to build commands for palette
  List<cmd.Command> _buildCommands(BuildContext context) {
    return [
      const cmd.Command(
        id: 'dashboard',
        label: 'Dashboard',
        category: 'Navigation',
        icon: Icons.dashboard,
        route: '/',
      ),
      const cmd.Command(
        id: 'projects',
        label: 'Projects',
        category: 'Navigation',
        icon: Icons.folder,
        route: '/projects',
      ),
      const cmd.Command(
        id: 'terminal',
        label: 'Terminal',
        category: 'Tools',
        icon: Icons.terminal,
        route: '/terminal',
      ),
      const cmd.Command(
        id: 'docker',
        label: 'Docker',
        category: 'Services',
        icon: Icons.dns,
        route: '/docker',
      ),
      const cmd.Command(
        id: 'files',
        label: 'File Manager',
        category: 'Tools',
        icon: Icons.folder_open,
        route: '/files',
      ),
      const cmd.Command(
        id: 'ai',
        label: 'AI Assistant',
        category: 'Tools',
        icon: Icons.smart_toy,
        route: '/ai',
      ),
      const cmd.Command(
        id: 'settings',
        label: 'Settings',
        category: 'System',
        icon: Icons.settings,
        route: '/settings',
      ),
    ];
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.loading,
    required this.status,
    required this.version,
    required this.error,
  });

  final bool loading;
  final ServiceStatus status;
  final String? version;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final statusText = switch (status) {
      ServiceStatus.running => 'RUNNING',
      ServiceStatus.stopped => 'STOPPED',
      ServiceStatus.unknown => 'UNKNOWN',
    };

    final statusColor = switch (status) {
      ServiceStatus.running => AppColors.success,
      ServiceStatus.stopped => AppColors.warning,
      ServiceStatus.unknown => AppColors.textMutedThemed(context),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(statusText, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
            if (version != null) ...[
              const SizedBox(height: 8),
              Text('v$version', style: Theme.of(context).textTheme.bodySmall),
            ],
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                'Error: $error',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isRunning = false,
    this.statusText,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isRunning;
  final String? statusText;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Card(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: isRunning
                      ? Border.all(
                          color: AppColors.success.withValues(alpha: 0.5),
                          width: 2)
                      : null,
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 28, color: color),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    if (statusText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        statusText!,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMutedThemed(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Status badge
            if (isRunning)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.4),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'RUNNING',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
