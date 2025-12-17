import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../features/projects/providers/projects_providers.dart';
import '../features/projects/services/recent_projects_service.dart';
import '../features/settings/providers/settings_providers.dart';
import '../providers/floating_window_providers.dart';
import '../plugins/terminal/widgets/floating_terminal_panel.dart';
import '../services/window/window_manager_service.dart';
import 'sidebar.dart';
import 'command_palette.dart';
import 'notifications.dart';
import 'ai_companion/ai_companion_bubble.dart';
import 'floating_overlays.dart';

/// Main app shell with sidebar and content area
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final isCtrl = HardwareKeyboard.instance.isControlPressed;
    final isShift = HardwareKeyboard.instance.isShiftPressed;

    // Ctrl+Shift+P - Command Palette
    if (isCtrl && isShift && event.logicalKey == LogicalKeyboardKey.keyP) {
      _showCommandPalette();
      return;
    }

    // Ctrl+P - Quick file open (go to files)
    if (isCtrl && !isShift && event.logicalKey == LogicalKeyboardKey.keyP) {
      GoRouter.of(context).go('/files');
      return;
    }

    // Ctrl+, - Settings
    if (isCtrl && event.logicalKey == LogicalKeyboardKey.comma) {
      GoRouter.of(context).go('/settings');
      return;
    }

    // Ctrl+` - Toggle floating terminal
    if (isCtrl && event.logicalKey == LogicalKeyboardKey.backquote) {
      _toggleFloatingTerminal();
      return;
    }

    // Ctrl+Shift+E - Toggle floating terminal (React app style)
    if (isCtrl && isShift && event.logicalKey == LogicalKeyboardKey.keyE) {
      _toggleFloatingTerminal();
      return;
    }

    // Ctrl+Shift+A - Toggle AI companion
    if (isCtrl && isShift && event.logicalKey == LogicalKeyboardKey.keyA) {
      _toggleAICompanion();
      return;
    }
  }

  void _toggleFloatingTerminal() {
    final current = ref.read(floatingTerminalVisibleProvider);
    ref.read(floatingTerminalVisibleProvider.notifier).state = !current;
  }

  void _toggleAICompanion() {
    final current = ref.read(aiCompanionVisibleProvider);
    ref.read(aiCompanionVisibleProvider.notifier).state = !current;
  }

  void _showCommandPalette() {
    CommandPalette.show(context, getDefaultCommands());
  }

  @override
  Widget build(BuildContext context) {
    return NotificationOverlay(
      child: KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        autofocus: true,
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: AppColors.backgroundThemed(context),
              body: Row(
                children: [
                  // Sidebar
                  const AppSidebar(),
                  // Main content
                  Expanded(
                    child: Column(
                      children: [
                        // Header
                        _AppHeader(onCommandPalette: _showCommandPalette),
                        // Content
                        Expanded(
                          child: Container(
                            color: AppColors.backgroundThemed(context),
                            child: widget.child,
                          ),
                        ),
                        // Status bar
                        const _StatusBar(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Floating Terminal Panel
            const FloatingTerminalPanel(),
            // Floating Help Button (bottom-right corner)
            const FloatingHelpButton(),
            // AI Companion Bubble (conditionally shown based on settings) - Draggable
            Consumer(
              builder: (context, ref, _) {
                final settings = ref.watch(settingsProvider);
                final terminalVisible =
                    ref.watch(floatingTerminalVisibleProvider);
                final pos = ref.watch(aiCompanionPosProvider);
                final screenSize = MediaQuery.of(context).size;

                // Hide AI bubble when terminal is visible
                if (terminalVisible) return const SizedBox.shrink();

                return settings.when(
                  data: (s) {
                    if (s.aiCompanionEnabled &&
                        s.aiCompanionSuggestionFrequency != 'off') {
                      // Bubble size (approximate)
                      const bubbleWidth = 56.0;
                      const bubbleHeight = 56.0;

                      return Positioned(
                        left: pos.getLeft(screenSize.width, bubbleWidth),
                        top: pos.getTop(screenSize.height, bubbleHeight),
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            final newPos = pos.updateFromDrag(
                              details.delta,
                              screenSize,
                            );
                            ref.read(aiCompanionPosProvider.notifier).state =
                                newPos;
                          },
                          child: const AICompanionBubble(),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// App header with branding and quick actions
class _AppHeader extends ConsumerWidget {
  const _AppHeader({required this.onCommandPalette});

  final VoidCallback onCommandPalette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final showMinimizeToTray = settings.valueOrNull?.minimizeToTray ?? false;
    final isDesktop =
        Platform.isLinux || Platform.isWindows || Platform.isMacOS;
    final allProjectsAsync = ref.watch(allProjectsProvider);
    final selectedProject = ref.watch(selectedProjectProvider);

    return Container(
      height: AppTheme.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          // Page title with project switcher
          Expanded(
            child: Row(
              children: [
                Text(
                  'PM Stack',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryThemed(context),
                  ),
                ),
                ...allProjectsAsync.when(
                  data: (allProjects) {
                    if (allProjects.isEmpty) return [];
                    return [
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.borderThemed(context).withValues(alpha: 0.3),
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: DropdownButton<ProjectEntry?>(
                          value: selectedProject,
                          underline: const SizedBox(),
                          isDense: true,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                          dropdownColor: AppColors.surfaceThemed(context),
                          items: [
                            DropdownMenuItem<ProjectEntry?>(
                              value: null,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  'Select a project...',
                                  style: TextStyle(color: AppColors.textMutedThemed(context)),
                                ),
                              ),
                            ),
                            ...allProjects.map((project) {
                              return DropdownMenuItem<ProjectEntry?>(
                                value: project,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(project.name),
                                      if (project.framework != null) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                AppColors.accentBlue.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(3),
                                          ),
                                          child: Text(
                                            project.framework!,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppColors.accentBlue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                          onChanged: (project) {
                            ref.read(selectedProjectProvider.notifier).state =
                                project;
                            if (project != null) {
                              // Navigate to project details with encoded path
                              final encodedPath = Uri.encodeComponent(project.path);
                              GoRouter.of(context).go(
                                '/project-details?path=$encodedPath&name=${Uri.encodeComponent(project.name)}',
                              );
                            }
                          },
                        ),
                      ),
                    ];
                  },
                  loading: () => [],
                  error: (_, __) => [],
                ),
              ],
            ),
          ),
          // Quick actions
          _HeaderButton(
            icon: Icons.search_rounded,
            tooltip: 'Command Palette (Ctrl+Shift+P)',
            onPressed: onCommandPalette,
          ),
          _HeaderButton(
            icon: Icons.add_rounded,
            tooltip: 'New Project',
            onPressed: () {
              GoRouter.of(context).go('/projects');
            },
          ),
          _NotificationButton(),
          // Minimize to tray button (desktop only)
          if (isDesktop && showMinimizeToTray) ...[
            const SizedBox(width: 4),
            _HeaderButton(
              icon: Icons.minimize_rounded,
              tooltip: 'Minimize to Tray',
              onPressed: () {
                WindowManagerService.instance.hideToTray();
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Header button widget
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 20,
      color: AppColors.textSecondaryThemed(context),
      tooltip: tooltip,
    );
  }
}

/// Notification button with badge
class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: NotificationManager.instance,
      builder: (context, _) {
        final count = NotificationManager.instance.notifications.length;

        return Stack(
          children: [
            IconButton(
              onPressed: () {
                if (count > 0) {
                  NotificationManager.instance.dismissAll();
                } else {
                  NotificationManager.instance.info(
                    'No notifications',
                    message: 'You\'re all caught up!',
                  );
                }
              },
              icon: Icon(
                count > 0
                    ? Icons.notifications_active
                    : Icons.notifications_outlined,
              ),
              iconSize: 20,
              color:
                  count > 0 ? AppColors.accentOrange : AppColors.textSecondaryThemed(context),
              tooltip: count > 0 ? '$count notifications' : 'Notifications',
            ),
            if (count > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    count > 9 ? '9+' : '$count',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.onGradient(context),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Status bar at the bottom
class _StatusBar extends ConsumerWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final rootPath = settings.valueOrNull?.fileManagerRootPath ?? '/home';
    final terminalVisible = ref.watch(floatingTerminalVisibleProvider);

    return Container(
      height: AppTheme.statusBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          top: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          // Status items
          _StatusItem(
            icon: Icons.check_circle_outline,
            label: 'Ready',
            color: AppColors.success,
          ),
          const SizedBox(width: 16),
          _StatusItem(
            icon: Icons.folder_outlined,
            label: rootPath.length > 40
                ? '...${rootPath.substring(rootPath.length - 37)}'
                : rootPath,
            color: AppColors.textMutedThemed(context),
          ),
          const Spacer(),
          // Terminal toggle button
          _TerminalToggleButton(
            isActive: terminalVisible,
            onPressed: () {
              ref.read(floatingTerminalVisibleProvider.notifier).state =
                  !terminalVisible;
            },
          ),
          const SizedBox(width: 12),
          // Keyboard shortcut hint
          _StatusItem(
            icon: Icons.keyboard_rounded,
            label: 'Ctrl+Shift+P',
            color: AppColors.textMutedThemed(context),
          ),
          const SizedBox(width: 16),
          // Version
          Text(
            'v2.0.0',
            style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context)),
          ),
        ],
      ),
    );
  }
}

class _TerminalToggleButton extends StatelessWidget {
  const _TerminalToggleButton({
    required this.isActive,
    required this.onPressed,
  });

  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Toggle Terminal (Ctrl+`)',
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.accentGreen.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.terminal_rounded,
                size: 14,
                color: isActive ? AppColors.accentGreen : AppColors.textMutedThemed(context),
              ),
              const SizedBox(width: 4),
              Text(
                'Terminal',
                style: TextStyle(
                  fontSize: 11,
                  color: isActive ? AppColors.accentGreen : AppColors.textMutedThemed(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  const _StatusItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context))),
      ],
    );
  }
}
