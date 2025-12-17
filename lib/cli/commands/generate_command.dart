import 'dart:io';
import 'package:args/command_runner.dart';
import '../services/lm_studio_manager.dart';
import '../services/ai_context_loader.dart';

/// Code generation commands
class GenerateCommand extends Command<int> {
  @override
  String get name => 'generate';

  @override
  String get description => 'Generate code or files with AI';

  GenerateCommand() {
    addSubcommand(GenerateCodeCommand());
    addSubcommand(GenerateTestCommand());
    addSubcommand(GenerateDocsCommand());
  }
}

/// Generate code from prompt
class GenerateCodeCommand extends Command<int> {
  @override
  String get name => 'code';

  @override
  String get description => 'Generate code from a prompt';

  @override
  String get invocation => '${super.invocation} <prompt>';

  GenerateCodeCommand() {
    argParser
      ..addOption('language', abbr: 'l', help: 'Programming language (dart, python, etc.)')
      ..addOption('output', abbr: 'o', help: 'Output file path')
      ..addOption('context', abbr: 'c', help: 'Context file to include')
      ..addFlag('no-project-context', help: 'Disable auto-loading project context')
      ..addOption('url', abbr: 'u', defaultsTo: 'http://localhost:1234', help: 'Server URL');
  }

  @override
  Future<int> run() async {
    final prompt = argResults!.rest.join(' ');
    if (prompt.isEmpty) {
      print('Usage: pmstack-ai generate code <prompt>');
      print('');
      print('Examples:');
      print('  pmstack-ai generate code "Create a REST API client in Dart"');
      print('  pmstack-ai generate code -l dart -o lib/api.dart "HTTP client class"');
      return 1;
    }

    final language = argResults!['language'] as String?;
    final output = argResults!['output'] as String?;
    final contextFile = argResults!['context'] as String?;
    final noProjectContext = argResults!['no-project-context'] as bool;
    final url = argResults!['url'] as String;

    final manager = LMStudioManager(baseUrl: url);

    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running.');
      print('Start it with: pmstack-ai server start');
      return 1;
    }

    // Try to load project context
    String systemPrompt;
    ProjectAIContext? projectContext;

    if (!noProjectContext) {
      final projectRoot = await findProjectRoot(Directory.current.path);
      if (projectRoot != null) {
        final loader = AIContextLoader(projectRoot: projectRoot);
        if (await loader.hasAIContext()) {
          projectContext = await loader.loadContext();
          if (projectContext.isNotEmpty) {
            // Use project-specific code generator prompt if available
            systemPrompt = projectContext.getEffectiveSystemPrompt(taskType: 'code_generator');
            print('Using project context from: $projectRoot/.ai/');
          } else {
            systemPrompt = _defaultSystemPrompt(language);
          }
        } else {
          systemPrompt = _defaultSystemPrompt(language);
        }
      } else {
        systemPrompt = _defaultSystemPrompt(language);
      }
    } else {
      systemPrompt = _defaultSystemPrompt(language);
    }

    // Build user message
    String userMessage = prompt;
    if (contextFile != null) {
      try {
        final context = await File(contextFile).readAsString();
        userMessage = 'Context:\n```\n$context\n```\n\nRequest: $prompt';
      } catch (e) {
        print('Warning: Could not read context file: $contextFile');
      }
    }

    // Add language hint if provided
    if (language != null) {
      userMessage = 'Language: $language\n\n$userMessage';
    }

    print('Generating code...\n');

    try {
      final buffer = StringBuffer();
      await for (final chunk in manager.chatStream(
        messages: [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
      )) {
        if (output == null) {
          stdout.write(chunk);
        }
        buffer.write(chunk);
      }

      if (output != null) {
        await File(output).writeAsString(buffer.toString());
        print('\nCode written to: $output');
      } else {
        print('');
      }

      return 0;
    } catch (e) {
      print('Error generating code: $e');
      return 1;
    }
  }

  String _defaultSystemPrompt(String? language) => '''
You are an expert code generator. Generate high-quality, production-ready code.
${language != null ? 'Language: $language' : ''}

Guidelines:
- Write clean, well-documented code
- Follow best practices and conventions
- Include necessary imports/dependencies
- Handle errors appropriately
- Output ONLY the code, no explanations unless asked
''';
}

/// Generate tests for code
class GenerateTestCommand extends Command<int> {
  @override
  String get name => 'test';

  @override
  String get description => 'Generate tests for a file';

  @override
  String get invocation => '${super.invocation} <file>';

  GenerateTestCommand() {
    argParser
      ..addOption('output', abbr: 'o', help: 'Output test file path')
      ..addOption('framework', abbr: 'f', help: 'Test framework (flutter_test, pytest, jest, etc.)')
      ..addOption('url', abbr: 'u', defaultsTo: 'http://localhost:1234', help: 'Server URL');
  }

  @override
  Future<int> run() async {
    if (argResults!.rest.isEmpty) {
      print('Usage: pmstack-ai generate test <file>');
      print('');
      print('Example: pmstack-ai generate test lib/services/api.dart');
      return 1;
    }

    final filePath = argResults!.rest.first;
    final output = argResults!['output'] as String?;
    final framework = argResults!['framework'] as String?;
    final url = argResults!['url'] as String;

    final manager = LMStudioManager(baseUrl: url);

    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running.');
      return 1;
    }

    String fileContent;
    try {
      fileContent = await File(filePath).readAsString();
    } catch (e) {
      print('Error reading file: $filePath');
      return 1;
    }

    final systemPrompt = '''
You are an expert test writer. Generate comprehensive unit tests.
${framework != null ? 'Test framework: $framework' : ''}

Guidelines:
- Cover all public methods and edge cases
- Use descriptive test names
- Include setup and teardown where appropriate
- Mock external dependencies
- Output ONLY the test code, ready to run
''';

    print('Generating tests for: $filePath\n');

    try {
      final buffer = StringBuffer();
      await for (final chunk in manager.chatStream(
        messages: [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': 'Generate tests for this code:\n\n```\n$fileContent\n```'},
        ],
      )) {
        if (output == null) {
          stdout.write(chunk);
        }
        buffer.write(chunk);
      }

      if (output != null) {
        await File(output).writeAsString(buffer.toString());
        print('Tests written to: $output');
      } else {
        print('');
      }

      return 0;
    } catch (e) {
      print('Error generating tests: $e');
      return 1;
    }
  }
}

/// Generate documentation for code
class GenerateDocsCommand extends Command<int> {
  @override
  String get name => 'docs';

  @override
  String get description => 'Generate documentation for a file';

  @override
  String get invocation => '${super.invocation} <file>';

  GenerateDocsCommand() {
    argParser
      ..addOption('output', abbr: 'o', help: 'Output documentation file path')
      ..addOption('format', abbr: 'f', defaultsTo: 'markdown', help: 'Output format (markdown, html)')
      ..addOption('url', abbr: 'u', defaultsTo: 'http://localhost:1234', help: 'Server URL');
  }

  @override
  Future<int> run() async {
    if (argResults!.rest.isEmpty) {
      print('Usage: pmstack-ai generate docs <file>');
      return 1;
    }

    final filePath = argResults!.rest.first;
    final output = argResults!['output'] as String?;
    final format = argResults!['format'] as String;
    final url = argResults!['url'] as String;

    final manager = LMStudioManager(baseUrl: url);

    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running.');
      return 1;
    }

    String fileContent;
    try {
      fileContent = await File(filePath).readAsString();
    } catch (e) {
      print('Error reading file: $filePath');
      return 1;
    }

    final systemPrompt = '''
You are a technical documentation writer. Generate clear, comprehensive documentation.
Format: $format

Guidelines:
- Document all public APIs
- Include usage examples
- Explain parameters and return values
- Add code snippets where helpful
- Use proper $format formatting
''';

    print('Generating documentation for: $filePath\n');

    try {
      final buffer = StringBuffer();
      await for (final chunk in manager.chatStream(
        messages: [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': 'Generate documentation for this code:\n\n```\n$fileContent\n```'},
        ],
      )) {
        if (output == null) {
          stdout.write(chunk);
        }
        buffer.write(chunk);
      }

      if (output != null) {
        await File(output).writeAsString(buffer.toString());
        print('Documentation written to: $output');
      } else {
        print('');
      }

      return 0;
    } catch (e) {
      print('Error generating documentation: $e');
      return 1;
    }
  }
}
