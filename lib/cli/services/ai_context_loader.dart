import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;

/// Loads and manages project-specific AI context from .ai/ folder
class AIContextLoader {
  AIContextLoader({required this.projectRoot});

  final String projectRoot;

  String get aiDir => path.join(projectRoot, '.ai');
  String get systemPromptPath => path.join(aiDir, 'SYSTEM_PROMPT.md');
  String get knowledgePath => path.join(aiDir, 'PROJECT_KNOWLEDGE.json');
  String get promptsDir => path.join(aiDir, 'prompts');

  /// Check if project has AI context configured
  Future<bool> hasAIContext() async {
    return Directory(aiDir).exists();
  }

  /// Load complete AI context for this project
  Future<ProjectAIContext> loadContext() async {
    final hasContext = await hasAIContext();
    if (!hasContext) {
      return ProjectAIContext.empty();
    }

    // Load system prompt
    String? systemPrompt;
    final systemPromptFile = File(systemPromptPath);
    if (await systemPromptFile.exists()) {
      systemPrompt = await systemPromptFile.readAsString();
    }

    // Load project knowledge
    Map<String, dynamic>? knowledge;
    final knowledgeFile = File(knowledgePath);
    if (await knowledgeFile.exists()) {
      try {
        knowledge = jsonDecode(await knowledgeFile.readAsString()) as Map<String, dynamic>;
      } catch (e) {
        // Invalid JSON, skip
      }
    }

    // Load custom prompts
    final prompts = <String, String>{};
    final promptsDirObj = Directory(promptsDir);
    if (await promptsDirObj.exists()) {
      await for (final entity in promptsDirObj.list()) {
        if (entity is File && entity.path.endsWith('.md')) {
          final name = path.basenameWithoutExtension(entity.path);
          prompts[name] = await entity.readAsString();
        }
      }
    }

    return ProjectAIContext(
      projectRoot: projectRoot,
      systemPrompt: systemPrompt,
      knowledge: knowledge,
      customPrompts: prompts,
    );
  }

  /// Get a specific custom prompt by name
  Future<String?> getPrompt(String name) async {
    final file = File(path.join(promptsDir, '$name.md'));
    if (await file.exists()) {
      return file.readAsString();
    }
    return null;
  }

  /// Save learned information to knowledge base
  Future<void> saveKnowledge(String category, String key, dynamic value) async {
    final knowledgeFile = File(knowledgePath);
    Map<String, dynamic> knowledge = {};

    if (await knowledgeFile.exists()) {
      try {
        knowledge = jsonDecode(await knowledgeFile.readAsString()) as Map<String, dynamic>;
      } catch (e) {
        // Start fresh
      }
    }

    knowledge[category] ??= {};
    (knowledge[category] as Map<String, dynamic>)[key] = {
      'value': value,
      'updated': DateTime.now().toIso8601String(),
    };

    await knowledgeFile.parent.create(recursive: true);
    await knowledgeFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(knowledge),
    );
  }

  /// Create default AI context for a project
  Future<void> initializeContext() async {
    final dir = Directory(aiDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    // Create system prompt if not exists
    final systemPromptFile = File(systemPromptPath);
    if (!await systemPromptFile.exists()) {
      await systemPromptFile.writeAsString(_defaultSystemPrompt);
    }

    // Create knowledge file if not exists
    final knowledgeFile = File(knowledgePath);
    if (!await knowledgeFile.exists()) {
      await knowledgeFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(_defaultKnowledge()),
      );
    }

    // Create prompts directory
    final promptsDirObj = Directory(promptsDir);
    if (!await promptsDirObj.exists()) {
      await promptsDirObj.create(recursive: true);
    }
  }

  static const _defaultSystemPrompt = '''
# Project AI Assistant

You are an AI assistant for this project. Use the knowledge and patterns from this codebase to help with development tasks.

## Guidelines
- Match existing code patterns and style
- Use the project's conventions for naming, structure, and architecture
- Provide complete, runnable code
- Be concise and practical

## When Generating Code
1. Check existing similar files for patterns
2. Follow the same import style
3. Use consistent naming conventions
4. Include appropriate error handling
5. Add documentation for public APIs
''';

  Map<String, dynamic> _defaultKnowledge() {
    return {
      'project': {
        'root': projectRoot,
        'initialized': DateTime.now().toIso8601String(),
      },
      'patterns': {},
      'conventions': {},
      'learned': {},
    };
  }
}

/// Project-specific AI context
class ProjectAIContext {
  const ProjectAIContext({
    required this.projectRoot,
    this.systemPrompt,
    this.knowledge,
    this.customPrompts = const {},
  });

  factory ProjectAIContext.empty() => const ProjectAIContext(projectRoot: '');

  final String projectRoot;
  final String? systemPrompt;
  final Map<String, dynamic>? knowledge;
  final Map<String, String> customPrompts;

  bool get isEmpty => projectRoot.isEmpty;
  bool get isNotEmpty => !isEmpty;

  /// Get the effective system prompt (project-specific or default)
  String getEffectiveSystemPrompt({String? taskType}) {
    final buffer = StringBuffer();

    // Add project system prompt
    if (systemPrompt != null && systemPrompt!.isNotEmpty) {
      buffer.writeln(systemPrompt);
      buffer.writeln();
    }

    // Add task-specific prompt if available
    if (taskType != null && customPrompts.containsKey(taskType)) {
      buffer.writeln('## Task-Specific Instructions');
      buffer.writeln(customPrompts[taskType]);
      buffer.writeln();
    }

    // Add knowledge context
    if (knowledge != null) {
      buffer.writeln('## Project Knowledge');
      buffer.writeln(_formatKnowledge());
    }

    return buffer.toString();
  }

  String _formatKnowledge() {
    if (knowledge == null) return '';

    final buffer = StringBuffer();

    // Project info
    if (knowledge!['project'] != null) {
      final project = knowledge!['project'] as Map<String, dynamic>;
      if (project['name'] != null) buffer.writeln('Project: ${project['name']}');
      if (project['type'] != null) buffer.writeln('Type: ${project['type']}');
    }

    // Technology
    if (knowledge!['technology'] != null) {
      final tech = knowledge!['technology'] as Map<String, dynamic>;
      buffer.writeln('\nTechnology Stack:');
      tech.forEach((key, value) {
        buffer.writeln('- $key: $value');
      });
    }

    // Architecture
    if (knowledge!['architecture'] != null) {
      final arch = knowledge!['architecture'] as Map<String, dynamic>;
      if (arch['pattern'] != null) {
        buffer.writeln('\nArchitecture: ${arch['pattern']}');
      }
      if (arch['directories'] != null) {
        buffer.writeln('Key directories:');
        (arch['directories'] as Map<String, dynamic>).forEach((dir, desc) {
          buffer.writeln('  $dir - $desc');
        });
      }
    }

    // Conventions
    if (knowledge!['conventions'] != null) {
      final conv = knowledge!['conventions'] as Map<String, dynamic>;
      if (conv['naming'] != null) {
        buffer.writeln('\nNaming conventions:');
        (conv['naming'] as Map<String, dynamic>).forEach((type, pattern) {
          buffer.writeln('  $type: $pattern');
        });
      }
    }

    // CLI commands
    if (knowledge!['commands_for_building'] != null) {
      buffer.writeln('\nAvailable CLI commands:');
      (knowledge!['commands_for_building'] as Map<String, dynamic>).forEach((name, cmd) {
        buffer.writeln('  $name: $cmd');
      });
    }

    return buffer.toString();
  }

  /// Get a specific prompt by name
  String? getPrompt(String name) => customPrompts[name];

  /// Get project name from knowledge
  String? get projectName {
    if (knowledge == null) return null;
    final project = knowledge!['project'] as Map<String, dynamic>?;
    return project?['name'] as String?;
  }

  /// Get technology stack
  Map<String, dynamic>? get technology {
    if (knowledge == null) return null;
    return knowledge!['technology'] as Map<String, dynamic>?;
  }

  /// Get available CLI commands
  Map<String, dynamic>? get cliCommands {
    if (knowledge == null) return null;
    return knowledge!['commands_for_building'] as Map<String, dynamic>?;
  }
}

/// Helper to find project root by looking for common markers
Future<String?> findProjectRoot(String startPath) async {
  var current = Directory(startPath).absolute.path;

  while (current != path.dirname(current)) {
    // Check for .ai folder first (project-specific AI config)
    if (await Directory(path.join(current, '.ai')).exists()) {
      return current;
    }

    // Check for common project markers
    final markers = [
      'pubspec.yaml', // Dart/Flutter
      'package.json', // Node.js
      'Cargo.toml', // Rust
      'pyproject.toml', // Python
      '.git', // Git root
    ];

    for (final marker in markers) {
      if (await File(path.join(current, marker)).exists() ||
          await Directory(path.join(current, marker)).exists()) {
        return current;
      }
    }

    current = path.dirname(current);
  }

  return null;
}
