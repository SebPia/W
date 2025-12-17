import 'dart:convert';
import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as path;

/// Configuration commands
class ConfigCommand extends Command<int> {
  @override
  String get name => 'config';

  @override
  String get description => 'Manage AI configuration';

  ConfigCommand() {
    addSubcommand(ConfigShowCommand());
    addSubcommand(ConfigSetCommand());
    addSubcommand(ConfigResetCommand());
  }
}

/// Get config file path
String _getConfigPath() {
  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] ?? '.';
  return path.join(home, '.config', 'pmstack', 'ai_config.json');
}

/// Load config
Future<Map<String, dynamic>> _loadConfig() async {
  final file = File(_getConfigPath());
  if (!await file.exists()) {
    return _defaultConfig();
  }
  try {
    final content = await file.readAsString();
    return jsonDecode(content) as Map<String, dynamic>;
  } catch (e) {
    return _defaultConfig();
  }
}

/// Save config
Future<void> _saveConfig(Map<String, dynamic> config) async {
  final file = File(_getConfigPath());
  await file.parent.create(recursive: true);
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(config));
}

/// Default configuration
Map<String, dynamic> _defaultConfig() {
  return {
    'lmStudio': {
      'url': 'http://localhost:1234',
      'autoStart': false,
      'defaultModel': null,
    },
    'generation': {
      'temperature': 0.7,
      'maxTokens': 4096,
      'streamResponses': true,
    },
    'prompts': {
      'codeGeneration': 'default',
      'codeReview': 'default',
      'chat': 'default',
    },
  };
}

/// Show current configuration
class ConfigShowCommand extends Command<int> {
  @override
  String get name => 'show';

  @override
  String get description => 'Show current configuration';

  ConfigShowCommand() {
    argParser.addFlag('json', help: 'Output as JSON');
  }

  @override
  Future<int> run() async {
    final asJson = argResults!['json'] as bool;
    final config = await _loadConfig();

    if (asJson) {
      print(const JsonEncoder.withIndent('  ').convert(config));
    } else {
      print('PM Stack AI Configuration');
      print('========================\n');
      print('Config file: ${_getConfigPath()}\n');

      final lmStudio = config['lmStudio'] as Map<String, dynamic>?;
      if (lmStudio != null) {
        print('LM Studio:');
        print('  URL: ${lmStudio['url']}');
        print('  Auto-start: ${lmStudio['autoStart']}');
        print('  Default model: ${lmStudio['defaultModel'] ?? 'not set'}');
      }

      final generation = config['generation'] as Map<String, dynamic>?;
      if (generation != null) {
        print('\nGeneration:');
        print('  Temperature: ${generation['temperature']}');
        print('  Max tokens: ${generation['maxTokens']}');
        print('  Stream: ${generation['streamResponses']}');
      }
    }

    return 0;
  }
}

/// Set a configuration value
class ConfigSetCommand extends Command<int> {
  @override
  String get name => 'set';

  @override
  String get description => 'Set a configuration value';

  @override
  String get invocation => '${super.invocation} <key> <value>';

  @override
  Future<int> run() async {
    if (argResults!.rest.length < 2) {
      print('Usage: pmstack-ai config set <key> <value>');
      print('');
      print('Examples:');
      print('  pmstack-ai config set lmStudio.url http://localhost:1234');
      print('  pmstack-ai config set generation.temperature 0.5');
      print('  pmstack-ai config set lmStudio.autoStart true');
      return 1;
    }

    final key = argResults!.rest[0];
    final value = argResults!.rest[1];
    final config = await _loadConfig();

    // Parse dot notation (e.g., "lmStudio.url")
    final parts = key.split('.');
    dynamic current = config;

    for (var i = 0; i < parts.length - 1; i++) {
      if (current is! Map<String, dynamic>) {
        print('Invalid key: $key');
        return 1;
      }
      if (!current.containsKey(parts[i])) {
        current[parts[i]] = <String, dynamic>{};
      }
      current = current[parts[i]];
    }

    if (current is! Map<String, dynamic>) {
      print('Invalid key: $key');
      return 1;
    }

    // Parse value type
    dynamic parsedValue = value;
    if (value == 'true') {
      parsedValue = true;
    } else if (value == 'false') {
      parsedValue = false;
    } else if (value == 'null') {
      parsedValue = null;
    } else if (double.tryParse(value) != null) {
      final num = double.parse(value);
      parsedValue = num == num.toInt() ? num.toInt() : num;
    }

    current[parts.last] = parsedValue;

    await _saveConfig(config);
    print('Set $key = $parsedValue');

    return 0;
  }
}

/// Reset configuration to defaults
class ConfigResetCommand extends Command<int> {
  @override
  String get name => 'reset';

  @override
  String get description => 'Reset configuration to defaults';

  ConfigResetCommand() {
    argParser.addFlag('force', abbr: 'f', help: 'Skip confirmation');
  }

  @override
  Future<int> run() async {
    final force = argResults!['force'] as bool;

    if (!force) {
      stdout.write('Reset configuration to defaults? (y/N): ');
      final input = stdin.readLineSync();
      if (input?.toLowerCase() != 'y') {
        print('Cancelled.');
        return 0;
      }
    }

    await _saveConfig(_defaultConfig());
    print('Configuration reset to defaults.');

    return 0;
  }
}
