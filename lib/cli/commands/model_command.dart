import 'package:args/command_runner.dart';
import '../services/lm_studio_manager.dart';

/// Model management commands
class ModelCommand extends Command<int> {
  @override
  String get name => 'model';

  @override
  String get description => 'Manage AI models';

  ModelCommand() {
    addSubcommand(ModelListCommand());
    addSubcommand(ModelLoadCommand());
    addSubcommand(ModelUnloadCommand());
    addSubcommand(ModelInfoCommand());
  }
}

/// List available models
class ModelListCommand extends Command<int> {
  @override
  String get name => 'list';

  @override
  String get description => 'List available models';

  ModelListCommand() {
    argParser
      ..addOption(
        'url',
        abbr: 'u',
        defaultsTo: 'http://localhost:1234',
        help: 'Server URL',
      )
      ..addFlag('json', help: 'Output as JSON');
  }

  @override
  Future<int> run() async {
    final url = argResults!['url'] as String;
    final asJson = argResults!['json'] as bool;
    final manager = LMStudioManager(baseUrl: url);

    if (!await manager.isServerRunning()) {
      return 1;
    }

    final models = await manager.getModels();

    if (models.isEmpty) {
      print('No models loaded. Load a model in LM Studio first.');
      return 0;
    }

    if (asJson) {
      print('[');
      for (var i = 0; i < models.length; i++) {
        final model = models[i];
        print(
          '  {"id": "${model.id}", "context_length": ${model.contextLength ?? 'null'}}${i < models.length - 1 ? ',' : ''}',
        );
      }
      print(']');
    } else {
      print('Available models:');
      for (final model in models) {
        print('  ${model.id}');
        if (model.contextLength != null) {
          print('    Context: ${model.contextLength} tokens');
        }
      }
    }

    return 0;
  }
}

/// Load a model
class ModelLoadCommand extends Command<int> {
  @override
  String get name => 'load';

  @override
  String get description => 'Load a model';

  @override
  String get invocation => '${super.invocation} <model-name>';

  @override
  Future<int> run() async {
    if (argResults!.rest.isEmpty) {
      print('Usage: pmstack-ai model load <model-name>');
      print('');
      print('Example: pmstack-ai model load qwen3-vl-30b');
      return 1;
    }

    final modelName = argResults!.rest.first;
    final manager = LMStudioManager();

    print('Loading model: $modelName...');

    final success = await manager.loadModel(modelName);

    if (success) {
      print('Model loaded: $modelName');
      return 0;
    } else {
      print(
        'Failed to load model. Make sure the model is downloaded in LM Studio.',
      );
      return 1;
    }
  }
}

/// Unload current model
class ModelUnloadCommand extends Command<int> {
  @override
  String get name => 'unload';

  @override
  String get description => 'Unload current model';

  @override
  Future<int> run() async {
    final manager = LMStudioManager();

    print('Unloading model...');

    final success = await manager.unloadModel();

    if (success) {
      print('Model unloaded.');
      return 0;
    } else {
      print('Failed to unload model.');
      return 1;
    }
  }
}

/// Get model info
class ModelInfoCommand extends Command<int> {
  @override
  String get name => 'info';

  @override
  String get description => 'Get info about loaded model';

  ModelInfoCommand() {
    argParser.addOption(
      'url',
      abbr: 'u',
      defaultsTo: 'http://localhost:1234',
      help: 'Server URL',
    );
  }

  @override
  Future<int> run() async {
    final url = argResults!['url'] as String;
    final manager = LMStudioManager(baseUrl: url);

    if (!await manager.isServerRunning()) {
      print('Server is not running.');
      return 1;
    }

    final model = await manager.getLoadedModel();

    if (model == null) {
      print('No model loaded.');
      return 0;
    }

    print('Model Information:');
    print('  ID: ${model.id}');
    if (model.name != null) print('  Name: ${model.name}');
    if (model.contextLength != null) {
      print('  Context Length: ${model.contextLength} tokens');
    }
    if (model.architecture != null) {
      print('  Architecture: ${model.architecture}');
    }

    return 0;
  }
}
