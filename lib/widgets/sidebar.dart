import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../features/settings/providers/settings_providers.dart';
import '../features/plugins/providers/plugin_providers.dart';

/// Navigation item definition
class NavItem {
  const NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
    required this.colors,
    this.isPlugin = false,
    this.badge,
  });

  final String id;
  final String label;
  final IconData icon;
  final String route;
  final NavItemColors colors;
  final bool isPlugin;
  final String? badge;
}

/// Core navigation items (always visible)
const List<NavItem> coreNavItems = [
  NavItem(
    id: 'dashboard',
    label: 'Dashboard',
    icon: Icons.dashboard_rounded,
    route: '/',
    colors: NavItemColors.dashboard,
  ),
  NavItem(
    id: 'projects',
    label: 'Projects',
    icon: Icons.folder_special_rounded,
    route: '/projects',
    colors: NavItemColors.projects,
  ),
  NavItem(
    id: 'files',
    label: 'Files',
    icon: Icons.folder_open_rounded,
    route: '/files',
    colors: NavItemColors.files,
  ),
];

/// Bottom navigation items (always visible)
const List<NavItem> bottomNavItems = [
  NavItem(
    id: 'software',
    label: 'Software',
    icon: Icons.extension_rounded,
    route: '/software',
    colors: NavItemColors.software,
  ),
  NavItem(
    id: 'settings',
    label: 'Settings',
    icon: Icons.settings_rounded,
    route: '/settings',
    colors: NavItemColors.settings,
  ),
  NavItem(
    id: 'passwords',
    label: 'Passwords',
    icon: Icons.vpn_key_rounded,
    route: '/passwords',
    colors: NavItemColors.settings,
  ),
  NavItem(
    id: 'app-config',
    label: 'App Config',
    icon: Icons.extension_rounded,
    route: '/app-config',
    colors: NavItemColors.settings,
  ),
];

/// App sidebar widget
class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isCollapsed = settings.valueOrNull?.sidebarCollapsed ?? false;
    final pluginItems = ref.watch(pluginSidebarItemsProvider);

    final width = isCollapsed
        ? AppTheme.sidebarCollapsedWidth
        : AppTheme.sidebarExpandedWidth;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          right: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          // Header
          _SidebarHeader(isCollapsed: isCollapsed, ref: ref),

          const SizedBox(height: 8),

          // Core navigation
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Core items
                  ...coreNavItems.map(
                    (item) =>
                        _NavItemTile(item: item, isCollapsed: isCollapsed),
                  ),

                  // Divider before plugins
                  if (pluginItems.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        color: AppColors.borderThemed(context).withValues(alpha: 0.3),
                        height: 1,
                      ),
                    ),
                    if (!isCollapsed)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 8),
                        child: Text(
                          'PLUGINS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMutedThemed(context),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                  ],

                  // Plugin items
                  ...pluginItems.map(
                    (item) => _PluginNavItemTile(
                      item: item,
                      isCollapsed: isCollapsed,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Divider before bottom items
          Divider(color: AppColors.borderThemed(context).withValues(alpha: 0.3), height: 1),

          // Bottom navigation
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: bottomNavItems
                  .map(
                    (item) =>
                        _NavItemTile(item: item, isCollapsed: isCollapsed),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sidebar header with logo and collapse toggle
class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({required this.isCollapsed, required this.ref});

  final bool isCollapsed;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTheme.headerHeight,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: isCollapsed ? MainAxisSize.min : MainAxisSize.max,
          children: [
            // Logo/Icon
            Container(
              width: isCollapsed ? 40 : 36,
              height: isCollapsed ? 40 : 36,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.rocket_launch_rounded,
                color: AppColors.onGradient(context),
                size: isCollapsed ? 22 : 20,
              ),
            ),

          // Title (hidden when collapsed)
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PM Stack',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryThemed(context),
                    ),
                  ),
                  Text(
                    'v2.0.0',
                    style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context)),
                  ),
                ],
              ),
            ),
          ],

          // Collapse toggle
          if (!isCollapsed)
            IconButton(
              onPressed: () => _toggleSidebar(ref),
              icon: Icon(
                isCollapsed
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                color: AppColors.textSecondaryThemed(context),
              ),
              iconSize: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleSidebar(WidgetRef ref) {
    final notifier = ref.read(settingsProvider.notifier);
    notifier.updateSettings(
      (current) =>
          current.copyWith(sidebarCollapsed: !current.sidebarCollapsed),
    );
  }
}

/// Navigation item tile
class _NavItemTile extends ConsumerWidget {
  const _NavItemTile({required this.item, required this.isCollapsed});

  final NavItem item;
  final bool isCollapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final isActive = _isActiveRoute(currentRoute, item.route);

    return Tooltip(
      message: isCollapsed ? item.label : '',
      waitDuration: const Duration(milliseconds: 500),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(item.route),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 12),
            decoration: sidebarItemDecoration(
              isActive: isActive,
              accentColor: item.colors.primary,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: isActive
                      ? item.colors.primary
                      : AppColors.textSecondaryThemed(context),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isActive
                            ? AppColors.textPrimaryThemed(context)
                            : AppColors.textSecondaryThemed(context),
                      ),
                    ),
                  ),
                  if (item.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: item.colors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.badge!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: item.colors.primary,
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

  bool _isActiveRoute(String current, String route) {
    if (route == '/') {
      return current == '/' || current.isEmpty;
    }
    return current.startsWith(route);
  }
}

/// Plugin navigation item tile
class _PluginNavItemTile extends ConsumerWidget {
  const _PluginNavItemTile({required this.item, required this.isCollapsed});

  final dynamic item; // SidebarItem from plugin
  final bool isCollapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final isActive = currentRoute.startsWith(item.route as String);
    final color = (item.color as Color?) ?? AppColors.accentBlue;

    return Tooltip(
      message: isCollapsed ? item.label as String : '',
      waitDuration: const Duration(milliseconds: 500),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(item.route as String),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 12),
            decoration: sidebarItemDecoration(
              isActive: isActive,
              accentColor: color,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon as IconData,
                  size: 20,
                  color: isActive ? color : AppColors.textSecondaryThemed(context),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isActive
                            ? AppColors.textPrimaryThemed(context)
                            : AppColors.textSecondaryThemed(context),
                      ),
                    ),
                  ),
                  if (item.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.badge as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: color,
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
