import 'package:args/command_runner.dart';
import '../services/lm_studio_manager.dart';

/// Server management commands
class ServerCommand extends Command<int> {
  @override
  String get name => 'server';

  @override
  String get description => 'Manage LM Studio server';

  ServerCommand() {
    addSubcommand(ServerStartCommand());
    addSubcommand(ServerStopCommand());
    addSubcommand(ServerStatusCommand());
  }
}

/// Start LM Studio server
class ServerStartCommand extends Command<int> {
  @override
  String get name => 'start';

  @override
  String get description => 'Start LM Studio server';

  ServerStartCommand() {
    argParser
      ..addOption('port', abbr: 'p', defaultsTo: '1234', help: 'Server port')
      ..addOption('host', defaultsTo: 'localhost', help: 'Server host');
  }

  @override
  Future<int> run() async {
    final port = int.parse(argResults!['port'] as String);
    final host = argResults!['host'] as String;
    final manager = LMStudioManager(baseUrl: 'http://$host:$port');

    // Check if LM Studio is installed
    if (!await manager.isInstalled()) {
      print('LM Studio CLI (lms) not found. Please install LM Studio first.');
      print('Download from: https://lmstudio.ai');
      return 1;
    }

    // Check if already running
    if (await manager.isServerRunning()) {
      print('Server is already running at http://$host:$port');
      return 0;
    }

    print('Starting LM Studio server on $host:$port...');

    final success = await manager.startServer(port: port, host: host);

    if (success) {
      print('Server started at http://$host:$port');
      return 0;
    } else {
      print('Failed to start server. Make sure LM Studio is installed and configured.');
      return 1;
    }
  }
}

/// Stop LM Studio server
class ServerStopCommand extends Command<int> {
  @override
  String get name => 'stop';

  @override
  String get description => 'Stop LM Studio server';

  @override
  Future<int> run() async {
    final manager = LMStudioManager();

    if (!await manager.isServerRunning()) {
      print('Server is not running.');
      return 0;
    }

    print('Stopping LM Studio server...');

    final success = await manager.stopServer();

    if (success) {
      print('Server stopped.');
      return 0;
    } else {
      print('Failed to stop server.');
      return 1;
    }
  }
}

/// Check server status
class ServerStatusCommand extends Command<int> {
  @override
  String get name => 'status';

  @override
  String get description => 'Check LM Studio server status';

  ServerStatusCommand() {
    argParser.addOption('url', abbr: 'u', defaultsTo: 'http://localhost:1234', help: 'Server URL');
  }

  @override
  Future<int> run() async {
    final url = argResults!['url'] as String;
    final manager = LMStudioManager(baseUrl: url);

    final status = await manager.getStatus();

    if (status.isRunning) {
      print('Server: RUNNING');
      print('URL: ${status.url}');
      print('Loaded models: ${status.loadedModels.length}');
      for (final model in status.loadedModels) {
        print('  - ${model.id}');
        if (model.contextLength != null) {
          print('    Context: ${model.contextLength} tokens');
        }
      }
    } else {
      print('Server: STOPPED');
      print('URL: ${status.url}');
    }

    return 0;
  }
}
