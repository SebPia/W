import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/ai_screen.dart';

/// LM Studio AI plugin implementation
class LMStudioPlugin extends BasePlugin {
  LMStudioPlugin() : super(active: false);

  @override
  String get id => 'lm-studio';

  @override
  String get name => 'LM Studio';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
        id: id,
        label: 'AI',
        icon: Icons.auto_awesome_rounded,
        route: '/ai',
        color: AppColors.accentPink,
        order: 80,
      );

  @override
  List<String> get routes => ['/ai'];

  @override
  Widget buildScreen(BuildContext context) {
    return const AIScreen();
  }
}
