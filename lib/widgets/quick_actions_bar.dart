import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Quick actions bar for common operations
class QuickActionsBar extends StatelessWidget {
  final VoidCallback? onNewProject;
  final VoidCallback? onOpenTerminal;
  final VoidCallback? onOpenFiles;
  final VoidCallback? onSearchGlobal;

  const QuickActionsBar({
    super.key,
    this.onNewProject,
    this.onOpenTerminal,
    this.onOpenFiles,
    this.onSearchGlobal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _QuickAction(
            icon: Icons.add,
            label: 'New Project',
            tooltip: 'Create new project',
            onTap: onNewProject,
          ),
          const SizedBox(width: 8),
          _QuickAction(
            icon: Icons.terminal,
            label: 'Terminal',
            tooltip: 'Open terminal',
            onTap: onOpenTerminal,
          ),
          const SizedBox(width: 8),
          _QuickAction(
            icon: Icons.folder_open,
            label: 'Files',
            tooltip: 'Open file manager',
            onTap: onOpenFiles,
          ),
          const Spacer(),
          _QuickAction(
            icon: Icons.search,
            label: 'Search',
            tooltip: 'Global search (Ctrl+P)',
            shortcut: 'Ctrl+P',
            onTap: onSearchGlobal,
            isPrimary: true,
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final String? tooltip;
  final String? shortcut;
  final VoidCallback? onTap;
  final bool isPrimary;

  const _QuickAction({
    required this.icon,
    required this.label,
    this.tooltip,
    this.shortcut,
    this.onTap,
    this.isPrimary = false,
  });

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip ?? widget.label,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: widget.isPrimary
                  ? AppColors.accentBlue
                      .withValues(alpha: _isHovered ? 0.15 : 0.1)
                  : _isHovered
                      ? AppColors.border.withValues(alpha: 0.1)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.isPrimary
                    ? AppColors.accentBlue.withValues(alpha: 0.3)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  size: 16,
                  color: widget.isPrimary
                      ? AppColors.accentBlue
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        widget.isPrimary ? FontWeight.w600 : FontWeight.normal,
                    color: widget.isPrimary
                        ? AppColors.accentBlue
                        : AppColors.textPrimary,
                  ),
                ),
                if (widget.shortcut != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.border.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      widget.shortcut!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
