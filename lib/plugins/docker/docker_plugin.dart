import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/docker_screen.dart';
import 'services/docker_service.dart';

/// Docker Integration plugin implementation
class DockerPlugin extends BasePlugin with PluginServiceMixin {
  DockerPlugin() : super(active: false);

  @override
  String get id => 'docker-integration';

  @override
  String get name => 'Docker Integration';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
        id: id,
        label: 'Docker',
        icon: Icons.view_in_ar_rounded,
        route: '/docker',
        color: AppColors.accentCyan,
        order: 50,
      );

  @override
  List<String> get routes => ['/docker'];

  @override
  Widget buildScreen(BuildContext context) {
    return const DockerScreen();
  }

  @override
  Future<bool> isServiceAvailable() async {
    return await DockerService.instance.isAvailable();
  }

  @override
  Future<String?> getServiceVersion() async {
    return await DockerService.instance.getVersion();
  }

  @override
  Future<void> onInstall() async {
    // Check if docker is available
    final available = await isServiceAvailable();
    if (!available) {
      throw Exception('Docker is not installed on this system');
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
