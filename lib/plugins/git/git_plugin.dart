import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/git_screen.dart';
import 'services/git_service.dart';

/// Git Integration plugin implementation
class GitPlugin extends BasePlugin with PluginServiceMixin {
  GitPlugin() : super(active: false);

  @override
  String get id => 'git-integration';

  @override
  String get name => 'Git Integration';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
        id: id,
        label: 'Git',
        icon: Icons.commit_rounded,
        route: '/git',
        color: AppColors.accentOrange,
        order: 40,
      );

  @override
  List<String> get routes => ['/git'];

  @override
  Widget buildScreen(BuildContext context) {
    return const GitScreen();
  }

  @override
  Future<bool> isServiceAvailable() async {
    return await GitService.instance.isAvailable();
  }

  @override
  Future<String?> getServiceVersion() async {
    return await GitService.instance.getVersion();
  }

  @override
  Future<void> onInstall() async {
    // Check if git is available
    final available = await isServiceAvailable();
    if (!available) {
      throw Exception('Git is not installed on this system');
    }
  }

  @override
  Future<void> onActivate() async {
    await super.onActivate();
  }

  @override
  Future<void> onDeactivate() async {
    await super.onDeactivate();
  }
}
