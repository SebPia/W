import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/database_screen.dart';
import 'services/database_service.dart';

/// Database Manager plugin implementation
class DatabasePlugin extends BasePlugin with PluginServiceMixin {
  DatabasePlugin() : super(active: false);

  @override
  String get id => 'database-manager';

  @override
  String get name => 'Database Manager';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
        id: id,
        label: 'Database',
        icon: Icons.storage_rounded,
        route: '/database',
        color: AppColors.accentPurple,
        order: 60,
      );

  @override
  List<String> get routes => ['/database'];

  @override
  Widget buildScreen(BuildContext context) {
    return const DatabaseScreen();
  }

  @override
  Future<bool> isServiceAvailable() async {
    final db = DatabaseService.instance;
    final mysqlAvailable = await db.isMySqlAvailable();
    final psqlAvailable = await db.isPsqlAvailable();
    return mysqlAvailable || psqlAvailable;
  }

  @override
  Future<String?> getServiceVersion() async {
    final db = DatabaseService.instance;
    final mysqlAvailable = await db.isMySqlAvailable();
    final psqlAvailable = await db.isPsqlAvailable();

    final versions = <String>[];
    if (mysqlAvailable) versions.add('MySQL');
    if (psqlAvailable) versions.add('PostgreSQL');

    return versions.isEmpty ? null : versions.join(', ');
  }

  @override
  Future<void> onInstall() async {
    // Database CLI tools are optional - plugin works with whatever is installed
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
