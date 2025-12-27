import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/core/providers/service_api_provider.dart';
import '../features/files/providers/file_service_provider.dart';
import '../features/settings/providers/settings_providers.dart';
import '../features/plugins/providers/plugin_providers.dart';
import '../features/settings/providers/ai_configured_provider.dart';
import '../features/ai_assistant/screens/ai_tools_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/file_manager_screen.dart';
import '../screens/software_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/projects_screen.dart';
import '../screens/ai_dev_mode_screen.dart';
import '../screens/git_integration_screen.dart';
import '../screens/task_manager_screen.dart';
import '../screens/project_details_screen.dart';
import '../screens/password_manager_screen.dart';
import '../screens/app_launcher_config_screen.dart';
import '../screens/installer_wizard_screen.dart';
import '../widgets/app_shell.dart';

// Plugin screens
import '../plugins/terminal/screens/terminal_screen.dart';
import '../plugins/code_editor/screens/editor_screen.dart';
import '../plugins/git/screens/git_screen.dart';
import '../plugins/docker/screens/docker_screen.dart';
import '../plugins/database/screens/database_screen.dart';
import '../plugins/ai/screens/ai_screen.dart';

// Feature screens
import '../features/screen_sharing/screens/screen_share_screen.dart';
import '../plugins/block_editor/screens/block_editor_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Installer wizard (full screen, no shell)
      GoRoute(
        path: '/installer',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: InstallerWizardScreen()),
      ),
      // Shell route wraps all pages with sidebar
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          // Dashboard
          GoRoute(
            path: '/',
            pageBuilder: (context, state) {
              final serviceApi = ref.watch(serviceApiProvider);
              return NoTransitionPage(
                child: DashboardScreen(serviceApi: serviceApi),
              );
            },
          ),
          // Projects
          GoRoute(
            path: '/projects',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: ProjectsScreen());
            },
          ),
          // Files
          GoRoute(
            path: '/files',
            pageBuilder: (context, state) {
              final fileService = ref.watch(fileServiceProvider);
              final settings = ref.watch(settingsProvider);
              final rootPath = settings.valueOrNull?.fileManagerRootPath;
              return NoTransitionPage(
                child: FileManagerScreen(
                  fileService: fileService,
                  initialRoot: rootPath,
                ),
              );
            },
          ),
          // Software (Plugin Marketplace)
          GoRoute(
            path: '/software',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: SoftwareScreen());
            },
          ),
          // Settings
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: SettingsScreen());
            },
          ),
          // Password Manager
          GoRoute(
            path: '/passwords',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: PasswordManagerScreen());
            },
          ),
          // AI Tools
          GoRoute(
            path: '/ai-tools',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: AIToolsScreen());
            },
          ),
          // App Launcher Configuration
          GoRoute(
            path: '/app-config',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: AppLauncherConfigScreen());
            },
          ),
          // Plugin: Terminal
          GoRoute(
            path: '/terminal',
            pageBuilder: (context, state) {
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('terminal');
              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(pluginName: 'Terminal'),
                );
              }
              return const NoTransitionPage(child: TerminalScreen());
            },
          ),
          // Plugin: Code Editor
          GoRoute(
            path: '/editor',
            pageBuilder: (context, state) {
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('code-editor');
              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(pluginName: 'Code Editor'),
                );
              }
              return const NoTransitionPage(child: EditorScreen());
            },
          ),
          // Plugin: Git
          GoRoute(
            path: '/git',
            pageBuilder: (context, state) {
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('git-integration');
              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(pluginName: 'Git Integration'),
                );
              }
              return const NoTransitionPage(child: GitScreen());
            },
          ),
          // Plugin: Docker
          GoRoute(
            path: '/docker',
            pageBuilder: (context, state) {
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('docker-integration');
              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(
                    pluginName: 'Docker Integration',
                  ),
                );
              }
              return const NoTransitionPage(child: DockerScreen());
            },
          ),
          // Plugin: Database
          GoRoute(
            path: '/database',
            pageBuilder: (context, state) {
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('database-manager');
              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(pluginName: 'Database Manager'),
                );
              }
              return const NoTransitionPage(child: DatabaseScreen());
            },
          ),
          // Plugin: AI (LM Studio)
          GoRoute(
            path: '/ai',
            pageBuilder: (context, state) {
              final aiConfigured = ref.watch(aiToolsConfiguredProvider);
              final isActive = ref
                  .watch(activePluginIdsProvider)
                  .contains('lm-studio');

              // Check if AI is configured first
              if (!aiConfigured) {
                return const NoTransitionPage(child: _AINotConfiguredScreen());
              }

              if (!isActive) {
                return const NoTransitionPage(
                  child: _PluginNotActiveScreen(pluginName: 'LM Studio'),
                );
              }
              return const NoTransitionPage(child: AIScreen());
            },
          ),
          // AI Developer Mode (for testing)
          GoRoute(
            path: '/ai-dev-mode',
            pageBuilder: (context, state) {
              final aiConfigured = ref.watch(aiToolsConfiguredProvider);

              // Check if AI is configured first
              if (!aiConfigured) {
                return const NoTransitionPage(child: _AINotConfiguredScreen());
              }

              return const NoTransitionPage(child: AIDevModeScreen());
            },
          ),
          // Git Integration (standalone auth & management)
          GoRoute(
            path: '/git-integration',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: GitIntegrationScreen());
            },
          ),
          // Task Manager (processes and ports)
          GoRoute(
            path: '/task-manager',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: TaskManagerScreen());
            },
          ),
          // Project Details (with package detection)
          GoRoute(
            path: '/project-details',
            pageBuilder: (context, state) {
              final path = Uri.decodeComponent(
                state.uri.queryParameters['path'] ?? '',
              );
              final name = state.uri.queryParameters['name'] ?? 'Project';
              return NoTransitionPage(
                child: ProjectDetailsScreen(
                  projectPath: path,
                  projectName: name,
                ),
              );
            },
          ),
          // Screen Sharing (LAN)
          GoRoute(
            path: '/screen-share',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: ScreenShareScreen());
            },
          ),
          // Block Editor
          GoRoute(
            path: '/block-editor',
            pageBuilder: (context, state) {
              return const NoTransitionPage(child: BlockEditorScreen());
            },
          ),
        ],
      ),
    ],
  );
});

/// Screen shown when AI tools are not configured
class _AINotConfiguredScreen extends StatelessWidget {
  const _AINotConfiguredScreen();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.smart_toy_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'AI Tools Not Configured',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            'Configure LM Studio URL or add an AI provider API key',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => GoRouter.of(context).go('/settings'),
            child: const Text('Go to Settings'),
          ),
        ],
      ),
    );
  }
}

/// Screen shown when a plugin is not active
class _PluginNotActiveScreen extends StatelessWidget {
  const _PluginNotActiveScreen({required this.pluginName});
  final String pluginName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.extension_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            '$pluginName not installed',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text('Install it from the Software page'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => GoRouter.of(context).go('/software'),
            child: const Text('Go to Software'),
          ),
        ],
      ),
    );
  }
}
