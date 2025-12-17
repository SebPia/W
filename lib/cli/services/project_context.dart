import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;

/// Provides project context for AI to understand the codebase
class ProjectContext {
  ProjectContext({required this.projectRoot});

  final String projectRoot;

  /// Generate full project context for AI
  Future<String> generateContext() async {
    final buffer = StringBuffer();

    buffer.writeln('# Project Context for AI Assistant');
    buffer.writeln('Generated: ${DateTime.now().toIso8601String()}');
    buffer.writeln('Project Root: $projectRoot');
    buffer.writeln();

    // Project type detection
    final projectType = await _detectProjectType();
    buffer.writeln('## Project Type: $projectType');
    buffer.writeln();

    // Project structure
    buffer.writeln('## Project Structure');
    buffer.writeln('```');
    buffer.writeln(await _getProjectStructure());
    buffer.writeln('```');
    buffer.writeln();

    // Key files content
    buffer.writeln('## Key Configuration Files');
    buffer.writeln();

    // pubspec.yaml for Flutter/Dart
    final pubspec = File(path.join(projectRoot, 'pubspec.yaml'));
    if (await pubspec.exists()) {
      buffer.writeln('### pubspec.yaml');
      buffer.writeln('```yaml');
      buffer.writeln(await pubspec.readAsString());
      buffer.writeln('```');
      buffer.writeln();
    }

    // package.json for Node.js
    final packageJson = File(path.join(projectRoot, 'package.json'));
    if (await packageJson.exists()) {
      buffer.writeln('### package.json');
      buffer.writeln('```json');
      buffer.writeln(await packageJson.readAsString());
      buffer.writeln('```');
      buffer.writeln();
    }

    // Analysis options
    final analysisOptions = File(path.join(projectRoot, 'analysis_options.yaml'));
    if (await analysisOptions.exists()) {
      buffer.writeln('### analysis_options.yaml');
      buffer.writeln('```yaml');
      buffer.writeln(await analysisOptions.readAsString());
      buffer.writeln('```');
      buffer.writeln();
    }

    // Available commands
    buffer.writeln('## Available CLI Commands (pmstack-ai)');
    buffer.writeln(_getCliCommands());
    buffer.writeln();

    // Coding patterns
    buffer.writeln('## Coding Patterns Used');
    buffer.writeln(await _detectCodingPatterns());
    buffer.writeln();

    // Important models/services
    buffer.writeln('## Key Classes and Services');
    buffer.writeln(await _listKeyClasses());
    buffer.writeln();

    return buffer.toString();
  }

  /// Generate a compact context (for token limits)
  Future<String> generateCompactContext() async {
    final buffer = StringBuffer();

    buffer.writeln('PROJECT: PM Stack Flutter ($projectRoot)');
    buffer.writeln('TYPE: ${await _detectProjectType()}');
    buffer.writeln();
    buffer.writeln('STRUCTURE:');
    buffer.writeln(await _getCompactStructure());
    buffer.writeln();
    buffer.writeln('KEY COMMANDS:');
    buffer.writeln(_getCliCommandsCompact());
    buffer.writeln();
    buffer.writeln('PATTERNS: Riverpod, Feature-based, Plugin architecture');
    buffer.writeln();
    buffer.writeln('WHEN GENERATING CODE:');
    buffer.writeln('- Use existing patterns from the codebase');
    buffer.writeln('- Follow Dart/Flutter best practices');
    buffer.writeln('- Use Riverpod for state management');
    buffer.writeln('- Place features in lib/features/ or lib/plugins/');

    return buffer.toString();
  }

  Future<String> _detectProjectType() async {
    final pubspec = File(path.join(projectRoot, 'pubspec.yaml'));
    if (await pubspec.exists()) {
      final content = await pubspec.readAsString();
      if (content.contains('flutter:')) {
        return 'Flutter Application';
      }
      return 'Dart Package';
    }

    final packageJson = File(path.join(projectRoot, 'package.json'));
    if (await packageJson.exists()) {
      return 'Node.js/JavaScript';
    }

    final cargoToml = File(path.join(projectRoot, 'Cargo.toml'));
    if (await cargoToml.exists()) {
      return 'Rust';
    }

    return 'Unknown';
  }

  Future<String> _getProjectStructure({int maxDepth = 3}) async {
    final buffer = StringBuffer();
    await _walkDirectory(Directory(projectRoot), buffer, 0, maxDepth);
    return buffer.toString();
  }

  Future<void> _walkDirectory(
    Directory dir,
    StringBuffer buffer,
    int depth,
    int maxDepth,
  ) async {
    if (depth >= maxDepth) return;

    final indent = '  ' * depth;
    final entries = await dir.list().toList();
    entries.sort((a, b) => a.path.compareTo(b.path));

    for (final entry in entries) {
      final name = path.basename(entry.path);

      // Skip hidden and build directories
      if (name.startsWith('.') ||
          name == 'build' ||
          name == 'node_modules' ||
          name == '.dart_tool' ||
          name == 'target') {
        continue;
      }

      if (entry is Directory) {
        buffer.writeln('$indent$name/');
        await _walkDirectory(entry, buffer, depth + 1, maxDepth);
      } else if (entry is File) {
        buffer.writeln('$indent$name');
      }
    }
  }

  Future<String> _getCompactStructure() async {
    final dirs = [
      'lib/',
      'lib/features/',
      'lib/plugins/',
      'lib/screens/',
      'lib/widgets/',
      'lib/services/',
      'lib/cli/',
      'bin/',
      'test/',
    ];

    final buffer = StringBuffer();
    for (final dir in dirs) {
      final directory = Directory(path.join(projectRoot, dir));
      if (await directory.exists()) {
        final count = await directory
            .list()
            .where((e) => !path.basename(e.path).startsWith('.'))
            .length;
        buffer.writeln('  $dir ($count items)');
      }
    }
    return buffer.toString();
  }

  String _getCliCommands() {
    return '''
```bash
# Server Management
pmstack-ai server start [--port 1234]
pmstack-ai server stop
pmstack-ai server status

# Model Management
pmstack-ai model list
pmstack-ai model load <name>
pmstack-ai model unload
pmstack-ai model info

# Interactive Chat
pmstack-ai chat [-s "system prompt"]

# Code Generation
pmstack-ai generate code <prompt> [-l language] [-o output]
pmstack-ai generate test <file> [-o output]
pmstack-ai generate docs <file> [-o output]

# Configuration
pmstack-ai config show
pmstack-ai config set <key> <value>
pmstack-ai config reset
```
''';
  }

  String _getCliCommandsCompact() {
    return '''
  server start/stop/status - Manage LM Studio
  model list/load/unload - Manage models
  chat - Interactive AI chat
  generate code/test/docs - AI code generation
  config show/set/reset - Configuration
''';
  }

  Future<String> _detectCodingPatterns() async {
    final patterns = <String>[];

    // Check for Riverpod
    final files = await _findDartFiles();
    bool hasRiverpod = false;
    bool hasGoRouter = false;

    for (final file in files.take(50)) {
      try {
        final content = await file.readAsString();
        if (content.contains('flutter_riverpod') || content.contains('@riverpod')) {
          hasRiverpod = true;
        }
        if (content.contains('go_router')) {
          hasGoRouter = true;
        }
      } catch (e) {
        // Skip unreadable files
      }
    }

    if (hasRiverpod) patterns.add('- State Management: Riverpod');
    if (hasGoRouter) patterns.add('- Routing: GoRouter');

    // Check directory structure
    if (await Directory(path.join(projectRoot, 'lib', 'features')).exists()) {
      patterns.add('- Architecture: Feature-based');
    }
    if (await Directory(path.join(projectRoot, 'lib', 'plugins')).exists()) {
      patterns.add('- Architecture: Plugin system');
    }

    return patterns.isEmpty ? 'Standard Flutter patterns' : patterns.join('\n');
  }

  Future<String> _listKeyClasses() async {
    final buffer = StringBuffer();
    final files = await _findDartFiles();

    final services = <String>[];
    final models = <String>[];
    final screens = <String>[];

    for (final file in files) {
      final filename = path.basename(file.path);

      if (filename.endsWith('_service.dart')) {
        services.add('  - ${filename.replaceAll('.dart', '')}');
      } else if (filename.endsWith('_screen.dart')) {
        screens.add('  - ${filename.replaceAll('.dart', '')}');
      } else if (file.path.contains('/models/') && !filename.startsWith('_')) {
        models.add('  - ${filename.replaceAll('.dart', '')}');
      }
    }

    if (services.isNotEmpty) {
      buffer.writeln('### Services');
      buffer.writeln(services.take(15).join('\n'));
    }
    if (models.isNotEmpty) {
      buffer.writeln('\n### Models');
      buffer.writeln(models.take(15).join('\n'));
    }
    if (screens.isNotEmpty) {
      buffer.writeln('\n### Screens');
      buffer.writeln(screens.take(15).join('\n'));
    }

    return buffer.toString();
  }

  Future<List<File>> _findDartFiles() async {
    final libDir = Directory(path.join(projectRoot, 'lib'));
    if (!await libDir.exists()) return [];

    final files = <File>[];
    await for (final entity in libDir.list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        files.add(entity);
      }
    }
    return files;
  }

  /// Read a specific file for context
  Future<String?> readFile(String relativePath) async {
    final file = File(path.join(projectRoot, relativePath));
    if (await file.exists()) {
      return file.readAsString();
    }
    return null;
  }

  /// Get recent changes (if git available)
  Future<String> getRecentChanges() async {
    try {
      final result = await Process.run(
        'git',
        ['log', '--oneline', '-10'],
        workingDirectory: projectRoot,
      );
      if (result.exitCode == 0) {
        return result.stdout.toString();
      }
    } catch (e) {
      // Git not available
    }
    return 'Git history not available';
  }

  /// Save context to file for AI to use
  Future<void> saveContextToFile(String outputPath) async {
    final context = await generateContext();
    await File(outputPath).writeAsString(context);
  }
}

/// Knowledge base that persists project information
class ProjectKnowledge {
  ProjectKnowledge({required this.knowledgePath});

  final String knowledgePath;

  /// Load existing knowledge
  Future<Map<String, dynamic>> load() async {
    final file = File(knowledgePath);
    if (await file.exists()) {
      try {
        return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      } catch (e) {
        return {};
      }
    }
    return {};
  }

  /// Save knowledge
  Future<void> save(Map<String, dynamic> knowledge) async {
    final file = File(knowledgePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(knowledge));
  }

  /// Add a learned fact
  Future<void> addFact(String category, String key, dynamic value) async {
    final knowledge = await load();
    knowledge[category] ??= {};
    knowledge[category][key] = {
      'value': value,
      'updated': DateTime.now().toIso8601String(),
    };
    await save(knowledge);
  }

  /// Get facts from a category
  Future<Map<String, dynamic>> getFacts(String category) async {
    final knowledge = await load();
    return knowledge[category] as Map<String, dynamic>? ?? {};
  }

  /// Record a command execution for learning
  Future<void> recordCommand({
    required String command,
    required String result,
    required bool success,
  }) async {
    final knowledge = await load();
    knowledge['commands'] ??= [];
    (knowledge['commands'] as List).add({
      'command': command,
      'result': result,
      'success': success,
      'timestamp': DateTime.now().toIso8601String(),
    });

    // Keep only last 100 commands
    if ((knowledge['commands'] as List).length > 100) {
      knowledge['commands'] = (knowledge['commands'] as List).sublist(
        (knowledge['commands'] as List).length - 100,
      );
    }

    await save(knowledge);
  }

  /// Get command history
  Future<List<Map<String, dynamic>>> getCommandHistory({int limit = 20}) async {
    final knowledge = await load();
    final commands = knowledge['commands'] as List<dynamic>? ?? [];
    return commands
        .take(limit)
        .map((c) => c as Map<String, dynamic>)
        .toList();
  }
}
