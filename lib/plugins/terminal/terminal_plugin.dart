import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/terminal_screen.dart';

/// Terminal plugin implementation
class TerminalPlugin extends BasePlugin {
  TerminalPlugin() : super(active: false);

  @override
  String get id => 'terminal';

  @override
  String get name => 'Terminal';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
        id: id,
        label: name,
        icon: Icons.terminal_rounded,
        route: '/terminal',
        color: AppColors.accentGreen,
        order: 30,
      );

  @override
  List<String> get routes => ['/terminal'];

  @override
  Widget buildScreen(BuildContext context) {
    return const TerminalScreen();
  }

  @override
  Future<void> onInstall() async {
    // Check if shell is available
    // Nothing special to do for installation
  }

  @override
  Future<void> onActivate() async {
    await super.onActivate();
    // Initialize terminal service if needed
  }

  @override
  Future<void> onDeactivate() async {
    await super.onDeactivate();
    // Clean up terminal sessions
  }
}
