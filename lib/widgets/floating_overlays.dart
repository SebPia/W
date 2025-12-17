import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/colors.dart';

/// Floating app launcher button positioned in the top-left corner
class FloatingAppLauncher extends StatefulWidget {
  const FloatingAppLauncher({super.key});

  @override
  State<FloatingAppLauncher> createState() => _FloatingAppLauncherState();
}

class _FloatingAppLauncherState extends State<FloatingAppLauncher> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      top: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main launcher button
          _FloatingIconButton(
            icon: Icons.rocket_launch_rounded,
            color: AppColors.accentBlue,
            tooltip: 'PM Stack Menu',
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
            },
          ),
          // Expanded menu
          if (_isExpanded) ...[
            const SizedBox(height: 8),
            _buildQuickMenu(context),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderThemed(context).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuickMenuItem(
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            onTap: () {
              context.go('/');
              setState(() => _isExpanded = false);
            },
          ),
          _QuickMenuItem(
            icon: Icons.folder_rounded,
            label: 'Projects',
            onTap: () {
              context.go('/projects');
              setState(() => _isExpanded = false);
            },
          ),
          _QuickMenuItem(
            icon: Icons.folder_open_rounded,
            label: 'Files',
            onTap: () {
              context.go('/files');
              setState(() => _isExpanded = false);
            },
          ),
          _QuickMenuItem(
            icon: Icons.terminal_rounded,
            label: 'Terminal',
            onTap: () {
              context.go('/terminal');
              setState(() => _isExpanded = false);
            },
          ),
          const Divider(height: 16),
          _QuickMenuItem(
            icon: Icons.settings_rounded,
            label: 'Settings',
            onTap: () {
              context.go('/settings');
              setState(() => _isExpanded = false);
            },
          ),
        ],
      ),
    );
  }
}

/// Floating help button positioned in the bottom-right corner
class FloatingHelpButton extends StatefulWidget {
  const FloatingHelpButton({super.key});

  @override
  State<FloatingHelpButton> createState() => _FloatingHelpButtonState();
}

class _FloatingHelpButtonState extends State<FloatingHelpButton> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Expanded help panel
          if (_isExpanded) ...[
            _buildHelpPanel(context),
            const SizedBox(height: 8),
          ],
          // Main help button
          _FloatingIconButton(
            icon: Icons.help_outline_rounded,
            color: AppColors.accentPink,
            tooltip: 'Help & AI Assistant',
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHelpPanel(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceThemed(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: AppColors.accentPink, size: 20),
                const SizedBox(width: 8),
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryThemed(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Ask me anything about your projects, code, or get suggestions.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryThemed(context),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'Type your question...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedThemed(context),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                suffixIcon: IconButton(
                  icon: Icon(Icons.send_rounded, size: 18, color: AppColors.accentPink),
                  onPressed: () {
                    // TODO: Send to AI
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _QuickMenuItem(
              icon: Icons.lightbulb_outline_rounded,
              label: 'Quick Tips',
              small: true,
              onTap: () {
                // Show tips
              },
            ),
            _QuickMenuItem(
              icon: Icons.keyboard_rounded,
              label: 'Keyboard Shortcuts',
              small: true,
              onTap: () {
                // Show shortcuts
              },
            ),
            _QuickMenuItem(
              icon: Icons.book_outlined,
              label: 'Documentation',
              small: true,
              onTap: () {
                // Open docs
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable floating icon button
class _FloatingIconButton extends StatelessWidget {
  const _FloatingIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}

/// Quick menu item
class _QuickMenuItem extends StatelessWidget {
  const _QuickMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.small = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: small ? 6 : 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: small ? 16 : 18,
                color: AppColors.textSecondaryThemed(context),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: small ? 12 : 13,
                  color: AppColors.textPrimaryThemed(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
