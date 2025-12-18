import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../services/terminal_service.dart';
import 'terminal_widget.dart';

/// Provider for bottom terminal visibility
final bottomTerminalVisibleProvider = StateProvider<bool>((ref) => false);

/// Provider for terminal height in pixels
final bottomTerminalHeightProvider = StateProvider<double>((ref) => 350);

/// Bottom terminal overlay that slides up from the bottom of the screen
class BottomTerminalOverlay extends ConsumerStatefulWidget {
  final Widget child;

  const BottomTerminalOverlay({super.key, required this.child});

  @override
  ConsumerState<BottomTerminalOverlay> createState() => _BottomTerminalOverlayState();
}

class _BottomTerminalOverlayState extends ConsumerState<BottomTerminalOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  final List<TerminalSession> _sessions = [];
  int _activeTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _slideAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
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
        ref.read(bottomTerminalVisibleProvider.notifier).state = false;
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
    final isVisible = ref.watch(bottomTerminalVisibleProvider);
    final panelHeight = ref.watch(bottomTerminalHeightProvider);
    final screenSize = MediaQuery.of(context).size;

    // Animate based on visibility
    if (isVisible) {
      _ensureSession();
      _animationController.forward();
    } else {
      _animationController.reverse();
    }

    return CallbackShortcuts(
      bindings: {
        // Ctrl+` to toggle terminal
        const SingleActivator(LogicalKeyboardKey.backquote, control: true): () {
          ref.read(bottomTerminalVisibleProvider.notifier).state = !isVisible;
        },
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            // Main content
            widget.child,

            // Terminal overlay
            AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                if (_slideAnimation.value == 0) {
                  return const SizedBox.shrink();
                }

                final currentHeight = panelHeight * _slideAnimation.value;

                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: currentHeight,
                  child: child!,
                );
              },
              child: _buildTerminalPanel(panelHeight),
            ),

            // Drag handle to show terminal (invisible area at bottom)
            if (!isVisible)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 8,
                child: GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy < -5) {
                      ref.read(bottomTerminalVisibleProvider.notifier).state = true;
                    }
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeRow,
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTerminalPanel(double panelHeight) {
    final settings = ref.watch(settingsProvider);
    final fontSize = settings.valueOrNull?.terminalFontSize ?? 14;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundThemed(context).withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(color: AppColors.accentGreen, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Resize handle
          _ResizeHandle(
            onDrag: (delta) {
              final currentHeight = ref.read(bottomTerminalHeightProvider);
              final newHeight = (currentHeight - delta).clamp(150.0, 600.0);
              ref.read(bottomTerminalHeightProvider.notifier).state = newHeight;
            },
          ),
          // Header with tabs
          _TerminalHeader(
            sessions: _sessions,
            activeIndex: _activeTabIndex,
            onTabSelected: (index) => setState(() => _activeTabIndex = index),
            onTabClosed: _closeTab,
            onNewTab: _createNewTab,
            onClose: () {
              ref.read(bottomTerminalVisibleProvider.notifier).state = false;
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
                : Center(
                    child: Text(
                      'No terminal sessions',
                      style: TextStyle(color: AppColors.textMutedThemed(context)),
                    ),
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
      onVerticalDragUpdate: (details) => onDrag(details.delta.dy),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeRow,
        child: Container(
          height: 8,
          color: Colors.transparent,
          child: Center(
            child: Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMutedThemed(context).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Terminal header with tabs
class _TerminalHeader extends StatelessWidget {
  const _TerminalHeader({
    required this.sessions,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onTabClosed,
    required this.onNewTab,
    required this.onClose,
  });

  final List<TerminalSession> sessions;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<int> onTabClosed;
  final VoidCallback onNewTab;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context).withValues(alpha: 0.8),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          // Title
          Row(
            children: [
              Icon(Icons.terminal_rounded, size: 14, color: AppColors.accentGreen),
              const SizedBox(width: 6),
              Text(
                'TERMINAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryThemed(context),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 16, color: AppColors.borderThemed(context)),
          const SizedBox(width: 8),
          // Tabs
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final isActive = index == activeIndex;
                return _TerminalTab(
                  label: 'Terminal ${index + 1}',
                  isActive: isActive,
                  onTap: () => onTabSelected(index),
                  onClose: () => onTabClosed(index),
                );
              },
            ),
          ),
          // Actions
          _HeaderButton(
            icon: Icons.add,
            tooltip: 'New terminal (Ctrl+Shift+T)',
            onPressed: onNewTab,
          ),
          _HeaderButton(
            icon: Icons.keyboard_arrow_down,
            tooltip: 'Hide terminal (Ctrl+`)',
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _TerminalTab extends StatelessWidget {
  const _TerminalTab({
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
        padding: const EdgeInsets.symmetric(horizontal: 10),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.backgroundThemed(context)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: isActive
              ? Border.all(color: AppColors.accentGreen.withValues(alpha: 0.5))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.terminal,
              size: 12,
              color: isActive ? AppColors.accentGreen : AppColors.textMutedThemed(context),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isActive
                    ? AppColors.textPrimaryThemed(context)
                    : AppColors.textMutedThemed(context),
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onClose,
              child: Icon(
                Icons.close,
                size: 12,
                color: AppColors.textMutedThemed(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 16, color: AppColors.textSecondaryThemed(context)),
        ),
      ),
    );
  }
}
