import 'dart:io';
import 'package:args/command_runner.dart';
import '../services/lm_studio_manager.dart';
import '../services/ai_context_loader.dart';

/// Interactive chat command
class ChatCommand extends Command<int> {
  @override
  String get name => 'chat';

  @override
  String get description => 'Interactive chat with AI';

  ChatCommand() {
    argParser
      ..addOption('system', abbr: 's', help: 'System prompt (overrides project context)')
      ..addOption('model', abbr: 'm', help: 'Model to use')
      ..addOption('url', abbr: 'u', defaultsTo: 'http://localhost:1234', help: 'Server URL')
      ..addFlag('stream', defaultsTo: true, help: 'Stream responses')
      ..addFlag('no-context', help: 'Disable auto-loading project context')
      ..addOption('temperature', abbr: 't', defaultsTo: '0.7', help: 'Temperature (0.0-1.0)')
      ..addOption('max-tokens', defaultsTo: '4096', help: 'Maximum tokens in response');
  }

  @override
  Future<int> run() async {
    var systemPrompt = argResults!['system'] as String?;
    final model = argResults!['model'] as String?;
    final url = argResults!['url'] as String;
    final useStream = argResults!['stream'] as bool;
    final noContext = argResults!['no-context'] as bool;
    final temperature = double.parse(argResults!['temperature'] as String);
    final maxTokens = int.parse(argResults!['max-tokens'] as String);

    final manager = LMStudioManager(baseUrl: url);

    // Check server status
    if (!await manager.isServerRunning()) {
      print('LM Studio server is not running.');
      print('Start it with: pmstack-ai server start');
      return 1;
    }

    // Auto-load project context if available and not disabled
    ProjectAIContext? projectContext;
    if (!noContext && systemPrompt == null) {
      final projectRoot = await findProjectRoot(Directory.current.path);
      if (projectRoot != null) {
        final loader = AIContextLoader(projectRoot: projectRoot);
        if (await loader.hasAIContext()) {
          projectContext = await loader.loadContext();
          if (projectContext.isNotEmpty) {
            systemPrompt = projectContext.getEffectiveSystemPrompt(taskType: 'chat');
            print('Loaded project context from: $projectRoot/.ai/');
          }
        }
      }
    }

    print('PM Stack AI Chat (type "exit" or "quit" to end)\n');

    if (systemPrompt != null && projectContext == null) {
      print('System: $systemPrompt\n');
    } else if (projectContext != null) {
      final projectName = projectContext.projectName ?? 'this project';
      print('Context: AI configured for $projectName\n');
    }

    final messages = <Map<String, String>>[];

    if (systemPrompt != null) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }

    while (true) {
      stdout.write('You: ');
      final input = stdin.readLineSync();

      if (input == null ||
          input.toLowerCase() == 'exit' ||
          input.toLowerCase() == 'quit') {
        print('\nGoodbye!');
        break;
      }

      if (input.trim().isEmpty) {
        continue;
      }

      messages.add({'role': 'user', 'content': input});

      stdout.write('\nAI: ');

      try {
        if (useStream) {
          final buffer = StringBuffer();
          await for (final chunk in manager.chatStream(
            messages: messages,
            model: model,
            temperature: temperature,
            maxTokens: maxTokens,
          )) {
            stdout.write(chunk);
            buffer.write(chunk);
          }
          messages.add({'role': 'assistant', 'content': buffer.toString()});
        } else {
          final response = await manager.chat(
            messages: messages,
            model: model,
            temperature: temperature,
            maxTokens: maxTokens,
          );
          print(response);
          messages.add({'role': 'assistant', 'content': response});
        }
      } catch (e) {
        print('\nError: $e');
      }

      print('\n');
    }

    return 0;
  }
}
