import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../models/terminal_preset.dart';
import '../services/terminal_service.dart';
import '../widgets/terminal_widget.dart';

/// Terminal screen with tabs
class TerminalScreen extends ConsumerStatefulWidget {
  const TerminalScreen({super.key});

  @override
  ConsumerState<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends ConsumerState<TerminalScreen> {
  final List<TerminalSession> _sessions = [];
  int _activeTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _createNewTab();
  }

  @override
  void dispose() {
    for (final session in _sessions) {
      session.dispose();
    }
    super.dispose();
  }

  void _createNewTab([TerminalPreset? preset]) {
    final settings = ref.read(settingsProvider).valueOrNull;
    final TerminalSession session;

    if (preset != null) {
      session = TerminalService.instance.createSessionFromPreset(
        preset,
        workingDirectory: settings?.fileManagerRootPath,
      );
    } else {
      session = TerminalService.instance.createSession(
        shell: settings?.terminalShell,
        workingDirectory: settings?.fileManagerRootPath,
      );
    }

    setState(() {
      _sessions.add(session);
      _activeTabIndex = _sessions.length - 1;
    });

    // Send init command if preset has one
    if (preset?.initCommand != null) {
      session.sendInitCommand();
    }
  }

  void _closeTab(int index) {
    if (_sessions.length <= 1) return;

    final session = _sessions[index];
    session.dispose();

    setState(() {
      _sessions.removeAt(index);
      if (_activeTabIndex >= _sessions.length) {
        _activeTabIndex = _sessions.length - 1;
      }
    });
  }

  void _switchToTab(int index) {
    if (index >= 0 && index < _sessions.length) {
      setState(() {
        _activeTabIndex = index;
      });
    }
  }

  void _switchToNextTab() {
    if (_sessions.length > 1) {
      setState(() {
        _activeTabIndex = (_activeTabIndex + 1) % _sessions.length;
      });
    }
  }

  void _switchToPreviousTab() {
    if (_sessions.length > 1) {
      setState(() {
        _activeTabIndex =
            (_activeTabIndex - 1 + _sessions.length) % _sessions.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final fontSize = settings.valueOrNull?.terminalFontSize ?? 14;

    return CallbackShortcuts(
      bindings: {
        // Ctrl+Shift+T: New tab
        const SingleActivator(LogicalKeyboardKey.keyT,
            control: true, shift: true): _createNewTab,
        // Ctrl+Shift+W: Close current tab
        const SingleActivator(LogicalKeyboardKey.keyW,
            control: true, shift: true): () => _closeTab(_activeTabIndex),
        // Ctrl+Tab: Next tab
        const SingleActivator(LogicalKeyboardKey.tab, control: true):
            _switchToNextTab,
        // Ctrl+Shift+Tab: Previous tab
        const SingleActivator(LogicalKeyboardKey.tab,
            control: true, shift: true): _switchToPreviousTab,
        // Alt+1 through Alt+9: Switch to tab
        const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
            _switchToTab(0),
        const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
            _switchToTab(1),
        const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
            _switchToTab(2),
        const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
            _switchToTab(3),
        const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
            _switchToTab(4),
        const SingleActivator(LogicalKeyboardKey.digit6, alt: true): () =>
            _switchToTab(5),
        const SingleActivator(LogicalKeyboardKey.digit7, alt: true): () =>
            _switchToTab(6),
        const SingleActivator(LogicalKeyboardKey.digit8, alt: true): () =>
            _switchToTab(7),
        const SingleActivator(LogicalKeyboardKey.digit9, alt: true): () =>
            _switchToTab(8),
      },
      child: Focus(
        autofocus: true,
        child: Container(
          color: AppColors.backgroundThemed(context),
          child: Column(
            children: [
              // Tab bar
              _TerminalTabBar(
                context: context,
                sessions: _sessions,
                activeIndex: _activeTabIndex,
                onTabSelected: (index) {
                  setState(() {
                    _activeTabIndex = index;
                  });
                },
                onTabClosed: _closeTab,
                onNewTab: _createNewTab,
                onNewTabWithPreset: (preset) => _createNewTab(preset),
              ),
              // Terminal content
              Expanded(
                child: _sessions.isNotEmpty
                    ? IndexedStack(
                        index: _activeTabIndex,
                        children: _sessions.map((session) {
                          return TerminalWidget(
                            key: ValueKey(session.id),
                            session: session,
                            fontSize: fontSize,
                          );
                        }).toList(),
                      )
                    : _EmptyState(onCreateTab: _createNewTab),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tab bar for terminal sessions
class _TerminalTabBar extends StatelessWidget {
  const _TerminalTabBar({
    required this.context,
    required this.sessions,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onTabClosed,
    required this.onNewTab,
    required this.onNewTabWithPreset,
  });

  final BuildContext context;
  final List<TerminalSession> sessions;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<int> onTabClosed;
  final VoidCallback onNewTab;
  final ValueChanged<TerminalPreset> onNewTabWithPreset;

  @override
  Widget build(BuildContext ctx) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          // Tabs
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final isActive = index == activeIndex;
                final session = sessions[index];
                final preset = session.preset;

                return _TerminalTab(
                  context: context,
                  label: preset?.name ?? 'Terminal ${index + 1}',
                  icon: preset?.icon ?? Icons.terminal_rounded,
                  color: preset?.color ?? AppColors.accentGreen,
                  isActive: isActive,
                  onTap: () => onTabSelected(index),
                  onClose: sessions.length > 1
                      ? () => onTabClosed(index)
                      : null,
                );
              },
            ),
          ),
          // New tab button with preset menu
          PopupMenuButton<TerminalPreset?>(
            onSelected: (preset) {
              if (preset != null) {
                onNewTabWithPreset(preset);
              } else {
                onNewTab();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<TerminalPreset?>(
                value: null,
                child: Row(
                  children: [
                    Icon(Icons.terminal_rounded, size: 18),
                    SizedBox(width: 12),
                    Text('Default Terminal'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              ...TerminalPreset.allPresets().map((preset) => PopupMenuItem<TerminalPreset>(
                value: preset,
                child: Row(
                  children: [
                    Icon(preset.icon, size: 18, color: preset.color),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(preset.name),
                        if (preset.description != null)
                          Text(
                            preset.description!,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMutedThemed(context),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              )),
            ],
            tooltip: 'New terminal',
            icon: Icon(Icons.add, size: 18, color: AppColors.textSecondaryThemed(context)),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// Single terminal tab
class _TerminalTab extends StatelessWidget {
  const _TerminalTab({
    required this.context,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon = Icons.terminal_rounded,
    this.color,
    this.onClose,
  });

  final BuildContext context;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final IconData icon;
  final Color? color;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext ctx) {
    final activeColor = color ?? AppColors.accentGreen;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.backgroundThemed(context) : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: isActive ? activeColor : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? activeColor : AppColors.textMutedThemed(context),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive
                    ? AppColors.textPrimaryThemed(context)
                    : AppColors.textSecondaryThemed(context),
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            if (onClose != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onClose,
                child: Icon(Icons.close, size: 14, color: AppColors.textMutedThemed(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state when no terminals
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateTab});

  final VoidCallback onCreateTab;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.terminal_rounded, size: 64, color: AppColors.textMutedThemed(context)),
          const SizedBox(height: 16),
          Text(
            'No terminals open',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a new terminal to get started',
            style: TextStyle(fontSize: 14, color: AppColors.textMutedThemed(context)),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onCreateTab,
            icon: const Icon(Icons.add),
            label: const Text('New Terminal'),
          ),
        ],
      ),
    );
  }
}
