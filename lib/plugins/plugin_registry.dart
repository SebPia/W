import '../features/plugins/services/plugin_manager.dart';
import 'terminal/terminal_plugin.dart';
import 'git/git_plugin.dart';
import 'docker/docker_plugin.dart';
import 'database/database_plugin.dart';
import 'ai/ai_plugin.dart';
import 'code_editor/code_editor_plugin.dart';

/// Registers all available plugin implementations
class PluginRegistry {
  PluginRegistry._();

  static bool _initialized = false;

  /// Register all plugins with the PluginManager
  static void registerAll() {
    if (_initialized) return;
    _initialized = true;

    final manager = PluginManager.instance;

    // Register Terminal plugin
    manager.registerPlugin(TerminalPlugin());

    // Register Code Editor plugin
    manager.registerPlugin(CodeEditorPlugin());

    // Register Git plugin
    manager.registerPlugin(GitPlugin());

    // Register Docker plugin
    manager.registerPlugin(DockerPlugin());

    // Register Database plugin
    manager.registerPlugin(DatabasePlugin());

    // Register LM Studio AI plugin
    manager.registerPlugin(LMStudioPlugin());
  }
}
