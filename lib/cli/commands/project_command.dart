import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as path;
import '../services/project_context.dart';
import '../services/lm_studio_manager.dart';
import '../services/ai_context_loader.dart';

/// Project-aware AI commands
class ProjectCommand extends Command<int> {
  @override
  String get name => 'project';

  @override
  String get description => 'Project-aware AI commands';

  ProjectCommand() {
    addSubcommand(ProjectInitCommand());
    addSubcommand(ProjectAnalyzeCommand());
    addSubcommand(ProjectBuildCommand());
    addSubcommand(ProjectAskCommand());
    addSubcommand(ProjectContextCommand());
  }
}

/// Initialize AI context for a project
class ProjectInitCommand extends Command<int> {
  @override
  String get name => 'init';

  @override
  String get description => 'Initialize AI context for this project';

  ProjectInitCommand() {
    argParser
      ..addOption('path', abbr: 'p', defaultsTo: '.', help: 'Project path')
      ..addFlag('force', abbr: 'f', help: 'Overwrite existing .ai/ folder');
  }

  @override
  Future<int> run() async {
    final projectPath = path.absolute(argResults!['path'] as String);
    final force = argResults!['force'] as bool;

    final loader = AIContextLoader(projectRoot: projectPath);

    // Check if already exists
    if (await loader.hasAIContext() && !force) {
      print('AI context already exists at: $projectPath/.ai/');
      print('Use --force to overwrite.');
      return 0;
    }

    print('Initializing AI context for: $projectPath');

    // Initialize the context
    await loader.initializeContext();

    // Also analyze the project and save to knowledge
    final context = ProjectContext(projectRoot: projectPath);
    final compactContext = await context.generateCompactContext();

    // Save analyzed info to knowledge
    await loader.saveKnowledge('project', 'analyzed_structure', compactContext);

    print('');
    print('Created .ai/ folder with:');
    print('  - SYSTEM_PROMPT.md (customize this for your project)');
    print('  - PROJECT_KNOWLEDGE.json (project metadata)');
    print('  - prompts/ (add custom prompts here)');
    print('');
    print('Next steps:');
    print('  1. Edit .ai/SYSTEM_PROMPT.md to describe your project');
    print('  2. Add custom prompts to .ai/prompts/ (e.g., code_generator.md)');
    print('  3. Run: pmstack-ai chat (will auto-load context)');

    return 0;
  }
}

/// Analyze project structure
class ProjectAnalyzeCommand extends Command<int> {
  @override
  String get name => 'analyze';

  @override
  String get description => 'Analyze project structure and patterns';

  ProjectAnalyzeCommand() {
    argParser
      ..addOption('path', abbr: 'p', defaultsTo: '.', help: 'Project path')
      ..addOption('output', abbr: 'o', help: 'Save analysis to file')
      ..addFlag('compact', help: 'Generate compact context');
  }

  @override
  Future<int> run() async {
    final projectPath = path.absolute(argResults!['path'] as String);
    final output = argResults!['output'] as String?;
    final compact = argResults!['compact'] as bool;

    print('Analyzing project: $projectPath\n');

    final context = ProjectContext(projectRoot: projectPath);

    final analysis = compact
        ? await context.generateCompactContext()
        : await context.generateContext();

    if (output != null) {
      await File(output).writeAsString(analysis);
      print('Analysis saved to: $output');
    } else {
      print(analysis);
    }

    return 0;
  }
}

/// Build/generate project components with AI
class ProjectBuildCommand extends Command<int> {
  @override
  String get name => 'build';

  @override
  String get description => 'Build project components with AI assistance';

  @override
  String get invocation => '${super.invocation} <component-type>';

  ProjectBuildCommand() {
    argParser
      ..addOption('path', abbr: 'p', defaultsTo: '.', help: 'Project path')
      ..addOption('name', abbr: 'n', help: 'Component name')
      ..addOption('output', abbr: 'o', help: 'Output directory');
  }

  @override
  Future<int> run() async {
    if (argResults!.rest.isEmpty) {
      print('Usage: pmstack-ai project build <component-type>');
      print('');
      print('Component types:');
      print('  service     Generate a new service class');
      print('  screen      Generate a new screen/page');
      print('  widget      Generate a new widget');
      print('  model       Generate a new model class');
      print('  plugin      Generate a new plugin structure');
      print('  feature     Generate a feature module');
      print('');
      print('Examples:');
      print('  pmstack-ai project build service -n cache');
      print('  pmstack-ai project build screen -n settings');
      print('  pmstack-ai project build plugin -n git_integration');
      return 1;
    }

    final componentType = argResults!.rest.first;
    final projectPath = path.absolute(argResults!['path'] as String);
    final name = argResults!['name'] as String?;
    final outputDir = argResults!['output'] as String?;

    if (name == null) {
      print('Error: --name is required');
      return 1;
    }

    final manager = LMStudioManager();
    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running. Start it with: pmstack-ai server start');
      return 1;
    }

    // Get project context
    final context = ProjectContext(projectRoot: projectPath);
    final projectContext = await context.generateCompactContext();

    // Get existing examples
    final examples = await _getExamples(projectPath, componentType);

    print('Generating $componentType: $name\n');

    final prompt = _buildPrompt(componentType, name, projectContext, examples);
    final systemPrompt = _getSystemPrompt(componentType);

    // Generate code
    final buffer = StringBuffer();
    await for (final chunk in manager.chatStream(
      messages: [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': prompt},
      ],
    )) {
      stdout.write(chunk);
      buffer.write(chunk);
    }
    print('\n');

    // Save to file if output specified
    if (outputDir != null) {
      final outputPath = _getOutputPath(outputDir, componentType, name);
      await File(outputPath).parent.create(recursive: true);
      await File(outputPath).writeAsString(buffer.toString());
      print('Saved to: $outputPath');
    }

    return 0;
  }

  Future<String> _getExamples(String projectPath, String componentType) async {
    final patterns = <String, List<String>>{
      'service': ['lib/services/', 'lib/plugins/*/services/'],
      'screen': ['lib/screens/', 'lib/plugins/*/screens/'],
      'widget': ['lib/widgets/', 'lib/plugins/*/widgets/'],
      'model': ['lib/models/', 'lib/features/*/models/'],
      'plugin': ['lib/plugins/'],
    };

    final searchPaths = patterns[componentType] ?? ['lib/'];
    final examples = <String>[];

    for (final pattern in searchPaths) {
      final dir = Directory(path.join(projectPath, pattern.replaceAll('*', '')));
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File && entity.path.endsWith('.dart')) {
            try {
              final content = await entity.readAsString();
              if (content.length < 3000) {
                examples.add('// ${path.basename(entity.path)}\n$content');
              }
            } catch (e) {
              // Skip unreadable
            }
          }
          if (examples.length >= 2) break;
        }
      }
      if (examples.length >= 2) break;
    }

    return examples.join('\n\n---\n\n');
  }

  String _buildPrompt(
    String componentType,
    String name,
    String projectContext,
    String examples,
  ) {
    return '''
PROJECT CONTEXT:
$projectContext

EXISTING EXAMPLES FROM THIS PROJECT:
$examples

TASK:
Generate a $componentType named "$name" that follows the patterns above.

Requirements:
- Match the existing code style exactly
- Use appropriate imports
- Include documentation comments
- Handle errors appropriately
- Make it production-ready

Output ONLY the Dart code, ready to save.
''';
  }

  String _getSystemPrompt(String componentType) {
    return '''
You are a Dart/Flutter code generator for PM Stack.
Generate production-ready $componentType code that matches existing project patterns.

Rules:
- Follow existing naming conventions
- Use Riverpod for state management if applicable
- Include proper error handling
- Add documentation comments
- Output ONLY the code, no explanations
''';
  }

  String _getOutputPath(String outputDir, String componentType, String name) {
    final filename = '${name.toLowerCase()}_$componentType.dart';
    return path.join(outputDir, filename);
  }
}

/// Ask AI about the project
class ProjectAskCommand extends Command<int> {
  @override
  String get name => 'ask';

  @override
  String get description => 'Ask AI about the project';

  @override
  String get invocation => '${super.invocation} <question>';

  ProjectAskCommand() {
    argParser
      ..addOption('path', abbr: 'p', defaultsTo: '.', help: 'Project path')
      ..addOption('file', abbr: 'f', help: 'Include specific file as context');
  }

  @override
  Future<int> run() async {
    final question = argResults!.rest.join(' ');
    if (question.isEmpty) {
      print('Usage: pmstack-ai project ask <question>');
      print('');
      print('Examples:');
      print('  pmstack-ai project ask "Where is authentication handled?"');
      print('  pmstack-ai project ask "How do plugins work?"');
      print('  pmstack-ai project ask -f lib/app.dart "Explain this file"');
      return 1;
    }

    final projectPath = path.absolute(argResults!['path'] as String);
    final specificFile = argResults!['file'] as String?;

    final manager = LMStudioManager();
    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running.');
      return 1;
    }

    // Get project context
    final context = ProjectContext(projectRoot: projectPath);
    final projectContext = await context.generateCompactContext();

    String fileContext = '';
    if (specificFile != null) {
      final content = await context.readFile(specificFile);
      if (content != null) {
        fileContext = '\n\nFILE: $specificFile\n```dart\n$content\n```';
      }
    }

    print('Analyzing...\n');

    await for (final chunk in manager.chatStream(
      messages: [
        {
          'role': 'system',
          'content': '''
You are a helpful assistant that answers questions about codebases.
Be concise and accurate. Reference specific files when relevant.
'''
        },
        {
          'role': 'user',
          'content': '''
PROJECT CONTEXT:
$projectContext
$fileContext

QUESTION: $question
'''
        },
      ],
    )) {
      stdout.write(chunk);
    }
    print('\n');

    return 0;
  }
}

/// Export project context for external AI tools
class ProjectContextCommand extends Command<int> {
  @override
  String get name => 'context';

  @override
  String get description => 'Export project context for AI tools';

  ProjectContextCommand() {
    argParser
      ..addOption('path', abbr: 'p', defaultsTo: '.', help: 'Project path')
      ..addOption('output', abbr: 'o', help: 'Output file (default: stdout)')
      ..addFlag('compact', defaultsTo: true, help: 'Compact format')
      ..addFlag('clipboard', abbr: 'c', help: 'Copy to clipboard');
  }

  @override
  Future<int> run() async {
    final projectPath = path.absolute(argResults!['path'] as String);
    final output = argResults!['output'] as String?;
    final compact = argResults!['compact'] as bool;
    final toClipboard = argResults!['clipboard'] as bool;

    final context = ProjectContext(projectRoot: projectPath);
    final content = compact
        ? await context.generateCompactContext()
        : await context.generateContext();

    if (output != null) {
      await File(output).writeAsString(content);
      print('Context saved to: $output');
    } else if (toClipboard) {
      // Try to copy to clipboard (xclip on Linux, pbcopy on macOS)
      try {
        Process? process;
        if (Platform.isMacOS) {
          process = await Process.start('pbcopy', []);
        } else if (Platform.isLinux) {
          process = await Process.start('xclip', ['-selection', 'clipboard']);
        }

        if (process != null) {
          process.stdin.write(content);
          await process.stdin.close();
          await process.exitCode;
          print('Context copied to clipboard!');
        } else {
          print('Clipboard not supported on this platform');
          print(content);
        }
      } catch (e) {
        print('Could not copy to clipboard: $e');
        print(content);
      }
    } else {
      print(content);
    }

    return 0;
  }
}
