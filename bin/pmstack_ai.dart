#!/usr/bin/env dart
/// PM Stack AI Manager CLI
///
/// A command-line tool for managing LM Studio and AI operations in PM Stack.
///
/// Usage:
///   pmstack-ai server start    # Start LM Studio server
///   pmstack-ai server status   # Check server status
///   pmstack-ai model list      # List available models
///   pmstack-ai chat            # Interactive chat session
///   pmstack-ai generate code   # Generate code from prompt

import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:pmstack_flutter/cli/commands/server_command.dart';
import 'package:pmstack_flutter/cli/commands/model_command.dart';
import 'package:pmstack_flutter/cli/commands/chat_command.dart';
import 'package:pmstack_flutter/cli/commands/generate_command.dart';
import 'package:pmstack_flutter/cli/commands/config_command.dart';
import 'package:pmstack_flutter/cli/commands/project_command.dart';

void main(List<String> args) async {
  final runner = CommandRunner<int>(
    'pmstack-ai',
    'AI Manager CLI for PM Stack\n\n'
        'Manage LM Studio server, models, and AI-powered code generation.',
  )
    ..addCommand(ServerCommand())
    ..addCommand(ModelCommand())
    ..addCommand(ChatCommand())
    ..addCommand(GenerateCommand())
    ..addCommand(ConfigCommand())
    ..addCommand(ProjectCommand());

  try {
    final exitCode = await runner.run(args) ?? 0;
    exit(exitCode);
  } on UsageException catch (e) {
    print(e);
    exit(64); // Exit code for command line usage error
  } catch (e) {
    print('Error: $e');
    exit(1);
  }
}
