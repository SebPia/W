import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../services/terminal_service.dart';
import 'terminal_widget.dart';

/// Provider for floating terminal panel visibility
final floatingTerminalVisibleProvider = StateProvider<bool>((ref) => false);

/// Provider for floating terminal panel height (percentage of screen)
final floatingTerminalHeightProvider = StateProvider<double>((ref) => 0.35);

/// Floating terminal panel that appears at the bottom of the screen
class FloatingTerminalPanel extends ConsumerStatefulWidget {
  const FloatingTerminalPanel({super.key});

  @override
  ConsumerState<FloatingTerminalPanel> createState() =>
      _FloatingTerminalPanelState();
}

class _FloatingTerminalPanelState extends ConsumerState<FloatingTerminalPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  final List<TerminalSession> _sessions = [];
  int _activeTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _slideAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (final session in _sessions) {
      session.dispose();
    }
    super.dispose();
  }

  void _createNewTab() {
    final settings = ref.read(settingsProvider).valueOrNull;
    final session = TerminalService.instance.createSession(
      shell: settings?.terminalShell,
      workingDirectory: settings?.fileManagerRootPath,
    );
    setState(() {
      _sessions.add(session);
      _activeTabIndex = _sessions.length - 1;
    });
  }

  void _closeTab(int index) {
    if (_sessions.isEmpty) return;

    final session = _sessions[index];
    session.dispose();

    setState(() {
      _sessions.removeAt(index);
      if (_sessions.isEmpty) {
        // Hide panel when last tab is closed
        ref.read(floatingTerminalVisibleProvider.notifier).state = false;
      } else if (_activeTabIndex >= _sessions.length) {
        _activeTabIndex = _sessions.length - 1;
      }
    });
  }

  void _ensureSession() {
    if (_sessions.isEmpty) {
      _createNewTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVisible = ref.watch(floatingTerminalVisibleProvider);
    final heightPercent = ref.watch(floatingTerminalHeightProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final panelHeight =
        (screenHeight * heightPercent).clamp(80.0, screenHeight);

    // Animate based on visibility
    if (isVisible) {
      _ensureSession();
      _animationController.forward();
    } else {
      _animationController.reverse();
    }

    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        if (_slideAnimation.value == 0 || panelHeight <= 0) {
          return const SizedBox.shrink();
        }

        return Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: panelHeight * _slideAnimation.value,
          child: ClipRect(
            child: child,
          ),
        );
      },
      child: _buildPanel(panelHeight),
    );
  }

  Widget _buildPanel(double panelHeight) {
    final settings = ref.watch(settingsProvider);
    final fontSize = settings.valueOrNull?.terminalFontSize ?? 14;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: AppColors.accentGreen, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Resize handle
          _ResizeHandle(
            onDrag: (delta) {
              final currentHeight = ref.read(floatingTerminalHeightProvider);
              final screenHeight = MediaQuery.of(context).size.height;
              final newHeight =
                  (currentHeight - delta / screenHeight).clamp(0.15, 0.7);
              ref.read(floatingTerminalHeightProvider.notifier).state =
                  newHeight;
            },
          ),
          // Header with tabs
          _PanelHeader(
            sessions: _sessions,
            activeIndex: _activeTabIndex,
            onTabSelected: (index) {
              setState(() {
                _activeTabIndex = index;
              });
            },
            onTabClosed: _closeTab,
            onNewTab: _createNewTab,
            onClose: () {
              ref.read(floatingTerminalVisibleProvider.notifier).state = false;
            },
            onMaximize: () {
              // Navigate to full terminal screen
              // GoRouter.of(context).go('/terminal');
              // ref.read(floatingTerminalVisibleProvider.notifier).state = false;
            },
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
                : const Center(
                    child: Text('No terminal sessions'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Resize handle for dragging panel height
class _ResizeHandle extends StatelessWidget {
  const _ResizeHandle({required this.onDrag});

  final void Function(double delta) onDrag;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        onDrag(details.delta.dy);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeRow,
        child: Container(
          height: 6,
          color: Colors.transparent,
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel header with tabs and controls
class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.sessions,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onTabClosed,
    required this.onNewTab,
    required this.onClose,
    required this.onMaximize,
  });

  final List<TerminalSession> sessions;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<int> onTabClosed;
  final VoidCallback onNewTab;
  final VoidCallback onClose;
  final VoidCallback onMaximize;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          // Title
          Row(
            children: [
              Icon(Icons.terminal_rounded,
                  size: 14, color: AppColors.accentGreen),
              const SizedBox(width: 6),
              Text(
                'TERMINAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 16, color: AppColors.border),
          const SizedBox(width: 8),
          // Tabs
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final isActive = index == activeIndex;
                return _PanelTab(
                  label: 'Terminal ${index + 1}',
                  isActive: isActive,
                  onTap: () => onTabSelected(index),
                  onClose: () => onTabClosed(index),
                );
              },
            ),
          ),
          // Actions
          _PanelButton(
            icon: Icons.add,
            tooltip: 'New terminal (Ctrl+Shift+T)',
            onPressed: onNewTab,
          ),
          _PanelButton(
            icon: Icons.open_in_full,
            tooltip: 'Maximize',
            onPressed: onMaximize,
          ),
          _PanelButton(
            icon: Icons.close,
            tooltip: 'Hide panel (Ctrl+`)',
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _PanelTab extends StatelessWidget {
  const _PanelTab({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.onClose,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.background
              : AppColors.surface.withValues(alpha: 0.5),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onClose,
              child: Icon(
                Icons.close,
                size: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
