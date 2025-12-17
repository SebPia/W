import 'package:flutter/material.dart';
import '../../features/plugins/models/plugin.dart';
import '../../features/plugins/models/plugin_info.dart';
import '../../theme/colors.dart';
import 'screens/editor_screen.dart';

/// Code Editor plugin implementation
class CodeEditorPlugin extends BasePlugin {
  CodeEditorPlugin() : super(active: false);

  @override
  String get id => 'code-editor';

  @override
  String get name => 'Code Editor';

  @override
  PluginInfo get info => AvailablePlugins.getById(id)!;

  @override
  SidebarItem get sidebarItem => SidebarItem(
    id: id,
    label: 'Editor',
    icon: Icons.code_rounded,
    route: '/editor',
    color: AppColors.accentOrange,
    order: 25,
  );

  @override
  List<String> get routes => ['/editor'];

  @override
  Widget buildScreen(BuildContext context) {
    return const EditorScreen();
  }

  @override
  Future<void> onInstall() async {
    // Nothing special needed for installation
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
