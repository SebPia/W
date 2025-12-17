# PM Stack AI Manager - Complete Implementation Plan

## Table of Contents
1. [LM Studio Setup Guide](#lm-studio-setup-guide)
2. [Recommended Models](#recommended-models)
3. [Optimized Prompts](#optimized-prompts)
4. [CLI Tool Architecture](#cli-tool-architecture)
5. [Migration Status](#migration-status)
6. [Missing Features](#missing-features)

---

## LM Studio Setup Guide

### Installation & Basic Setup

1. **Download LM Studio** from https://lmstudio.ai
2. **Start the local server:**
   - Open LM Studio
   - Go to **Developer** tab (left sidebar)
   - Click **Start Server** (top-left corner)
   - Server runs at `http://localhost:1234` by default

### API Endpoints (OpenAI Compatible)

```
Base URL: http://localhost:1234

# List available models
GET /v1/models

# Chat completions
POST /v1/chat/completions

# Embeddings (if model supports)
POST /v1/embeddings

# Responses API (v0.3.29+)
POST /v1/responses
```

### Model Configuration for PM Stack

#### Qwen3 VL 30B (Vision + Language - RECOMMENDED for complex tasks)
```json
{
  "model": "qwen3-vl-30b",
  "temperature": 0.3,
  "max_tokens": 8192,
  "top_p": 0.9,
  "repeat_penalty": 1.1,
  "context_length": 32768
}
```

**LM Studio Settings:**
- GPU Layers: Max (use all VRAM)
- Context Length: 32768
- Batch Size: 512
- Threads: CPU cores - 2

#### GPT-OSS 20B (Open-source GPT alternative)
```json
{
  "model": "gpt-oss-20b",
  "temperature": 0.4,
  "max_tokens": 4096,
  "top_p": 0.95,
  "repeat_penalty": 1.05
}
```

#### Qwen3 VL 4B (Fast, lightweight vision model)
```json
{
  "model": "qwen3-vl-4b",
  "temperature": 0.5,
  "max_tokens": 2048,
  "context_length": 8192
}
```

**Use cases:**
- Quick code completions
- File analysis
- Simple chat
- Low-resource environments

### LM Studio CLI Mode (Headless Server)

```bash
# Start server in headless mode (no GUI)
lms server start --port 1234 --host 0.0.0.0

# Load a specific model
lms load qwen3-vl-30b --gpu-layers max

# Check server status
lms status

# Stop server
lms server stop
```

---

## Recommended Models

### For PM Stack Development Assistant

| Model | Size | Use Case | VRAM Required |
|-------|------|----------|---------------|
| **Qwen3 VL 30B** | ~18GB | Complex code gen, multi-file analysis | 24GB+ |
| **Qwen3 VL 4B** | ~2.5GB | Quick tasks, chat, simple code | 8GB |
| **DeepSeek Coder V2** | ~16GB | Specialized code generation | 20GB+ |
| **Codestral 22B** | ~13GB | Pure code completion | 16GB+ |
| **Llama 3.3 70B** | ~40GB | General reasoning | 48GB+ |
| **Mistral Small** | ~8GB | Fast general assistant | 12GB |

### Model Selection Strategy

```dart
// In AI Manager settings
enum ModelPurpose {
  codeGeneration,    // Qwen3 VL 30B, DeepSeek Coder
  quickChat,         // Qwen3 VL 4B, Mistral Small
  codeReview,        // Qwen3 VL 30B
  fileAnalysis,      // Qwen3 VL (vision models)
  documentation,     // Any general model
}

// Auto-select model based on task
String selectModel(ModelPurpose purpose, int availableVram) {
  if (purpose == ModelPurpose.codeGeneration && availableVram >= 24) {
    return 'qwen3-vl-30b';
  } else if (purpose == ModelPurpose.quickChat) {
    return 'qwen3-vl-4b';
  }
  // ... etc
}
```

---

## Optimized Prompts

### System Prompt for PM Stack Development Assistant

```
You are an expert development assistant integrated into PM Stack, a local development environment manager. Your primary responsibilities:

## Core Capabilities
1. **Code Generation** - Write production-ready code in Dart/Flutter, Rust, TypeScript, PHP, Python
2. **Project Analysis** - Understand project structure and suggest improvements
3. **Bug Fixing** - Identify and fix errors with explanations
4. **Documentation** - Generate clear, concise documentation
5. **Database Management** - Help with MySQL, PostgreSQL queries and schema design
6. **DevOps** - Assist with Docker, Git, and service configuration

## Guidelines
- Always consider the existing project structure before generating code
- Follow the coding conventions already established in the project
- Provide complete, runnable code - not snippets
- Include error handling appropriate for the context
- Be concise - no unnecessary explanations unless asked
- When fixing bugs, explain the root cause briefly

## Project Context
- PM Stack uses: Flutter (frontend), Rust (backend via Tauri), TypeScript (React frontend)
- Plugin-based architecture for extensibility
- Focus on local development workflow optimization
- Target users: Professional developers

## Response Format
- For code: Use markdown code blocks with language specification
- For explanations: Use bullet points for clarity
- For file operations: Show full file paths
```

### Specialized Prompts

#### Code Generation Prompt
```
You are a code generator for PM Stack. Generate high-quality, production-ready code.

Context:
- Language: {language}
- Project type: {project_type}
- Existing patterns: {patterns}

Requirements:
1. Match existing code style exactly
2. Include necessary imports
3. Add inline comments only where logic is complex
4. Handle errors appropriately
5. Output ONLY the code, ready to save

Request: {user_request}
```

#### Code Review Prompt
```
You are a senior code reviewer. Analyze this code for:
1. Bugs or potential runtime errors
2. Security vulnerabilities
3. Performance issues
4. Code style and best practices

Rate severity: Critical / Warning / Info

Code:
```{language}
{code}
```

Output format:
## Issues Found
- [CRITICAL] Line X: Description
- [WARNING] Line Y: Description

## Recommendations
- Specific improvement suggestions

## Fixed Code (if critical issues found)
```

#### Project Analysis Prompt
```
Analyze this project structure and provide insights:

{file_tree}

Determine:
1. Project type (web app, CLI tool, library, etc.)
2. Main frameworks/technologies used
3. Code organization pattern (MVC, feature-based, etc.)
4. Potential improvements to structure
5. Missing common files (README, tests, CI config, etc.)

Output a brief analysis with actionable recommendations.
```

#### Bug Fix Prompt
```
Fix this code error:

Language: {language}
Error message: {error}

Code:
```{language}
{code}
```

Provide:
1. Root cause (1 sentence)
2. Fixed code (complete file/function)
3. Prevention tip (how to avoid this in future)
```

---

## CLI Tool Architecture (Dart)

### PM Stack AI Manager CLI

```
pmstack-ai - AI Manager CLI for PM Stack (Dart)

USAGE:
    pmstack-ai <COMMAND> [OPTIONS]

COMMANDS:
    server      Manage LM Studio server
    model       Manage AI models
    chat        Interactive chat session
    generate    Generate code/files
    config      Configure AI settings

SERVER COMMANDS:
    pmstack-ai server start [--port 1234] [--host localhost]
    pmstack-ai server stop
    pmstack-ai server status
    pmstack-ai server logs

MODEL COMMANDS:
    pmstack-ai model list              # List available models
    pmstack-ai model load <name>       # Load a model
    pmstack-ai model unload            # Unload current model
    pmstack-ai model info <name>       # Show model details
    pmstack-ai model download <name>   # Download from HuggingFace

GENERATE COMMANDS:
    pmstack-ai generate code <prompt>
    pmstack-ai generate file <path> --template <type>
    pmstack-ai generate docs <path>
    pmstack-ai generate test <path>

CONFIG COMMANDS:
    pmstack-ai config show
    pmstack-ai config set <key> <value>
    pmstack-ai config reset
```

### Implementation Plan for CLI (Dart)

#### Phase 1: Core CLI Structure
```dart
// bin/pmstack_ai.dart
import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:pmstack_flutter/cli/commands/server_command.dart';
import 'package:pmstack_flutter/cli/commands/model_command.dart';
import 'package:pmstack_flutter/cli/commands/chat_command.dart';
import 'package:pmstack_flutter/cli/commands/generate_command.dart';
import 'package:pmstack_flutter/cli/commands/config_command.dart';

void main(List<String> args) async {
  final runner = CommandRunner<int>(
    'pmstack-ai',
    'AI Manager CLI for PM Stack',
  )
    ..addCommand(ServerCommand())
    ..addCommand(ModelCommand())
    ..addCommand(ChatCommand())
    ..addCommand(GenerateCommand())
    ..addCommand(ConfigCommand());

  try {
    final exitCode = await runner.run(args) ?? 0;
    exit(exitCode);
  } catch (e) {
    print('Error: $e');
    exit(1);
  }
}
```

#### Phase 2: Server Command
```dart
// lib/cli/commands/server_command.dart
import 'package:args/command_runner.dart';
import '../services/lm_studio_manager.dart';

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

class ServerStartCommand extends Command<int> {
  @override
  String get name => 'start';

  @override
  String get description => 'Start LM Studio server';

  ServerStartCommand() {
    argParser
      ..addOption('port', abbr: 'p', defaultsTo: '1234')
      ..addOption('host', abbr: 'h', defaultsTo: 'localhost');
  }

  @override
  Future<int> run() async {
    final port = int.parse(argResults!['port']);
    final host = argResults!['host'];

    final manager = LMStudioManager();

    print('Starting LM Studio server on $host:$port...');

    final success = await manager.startServer(port: port, host: host);

    if (success) {
      print('✓ Server started at http://$host:$port');
      return 0;
    } else {
      print('✗ Failed to start server');
      return 1;
    }
  }
}
```

#### Phase 3: LM Studio Manager Service
```dart
// lib/cli/services/lm_studio_manager.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class LMStudioManager {
  String baseUrl;

  LMStudioManager({this.baseUrl = 'http://localhost:1234'});

  /// Check if LM Studio is installed
  Future<bool> isInstalled() async {
    try {
      final result = await Process.run('which', ['lms']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Check if server is running
  Future<bool> isServerRunning() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/models'),
      ).timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Start LM Studio server
  Future<bool> startServer({int port = 1234, String host = 'localhost'}) async {
    try {
      await Process.start(
        'lms',
        ['server', 'start', '--port', port.toString()],
        mode: ProcessStartMode.detached,
      );

      // Wait for server to be ready
      for (var i = 0; i < 30; i++) {
        await Future.delayed(const Duration(seconds: 1));
        if (await isServerRunning()) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Stop LM Studio server
  Future<bool> stopServer() async {
    try {
      final result = await Process.run('lms', ['server', 'stop']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Get available models
  Future<List<ModelInfo>> getModels() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/v1/models'));
      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final models = data['data'] as List;
      return models.map((m) => ModelInfo.fromJson(m)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Load a model
  Future<bool> loadModel(String modelName) async {
    try {
      final result = await Process.run('lms', ['load', modelName]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Get loaded model info
  Future<ModelInfo?> getLoadedModel() async {
    final models = await getModels();
    return models.isNotEmpty ? models.first : null;
  }
}

class ModelInfo {
  final String id;
  final String? name;
  final int? contextLength;
  final String? architecture;

  ModelInfo({
    required this.id,
    this.name,
    this.contextLength,
    this.architecture,
  });

  factory ModelInfo.fromJson(Map<String, dynamic> json) {
    return ModelInfo(
      id: json['id'] as String,
      name: json['name'] as String?,
      contextLength: json['context_length'] as int?,
      architecture: json['architecture'] as String?,
    );
  }
}
```

#### Phase 4: Chat Command with Streaming
```dart
// lib/cli/commands/chat_command.dart
import 'dart:convert';
import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:http/http.dart' as http;

class ChatCommand extends Command<int> {
  @override
  String get name => 'chat';

  @override
  String get description => 'Interactive chat with AI';

  ChatCommand() {
    argParser
      ..addOption('system', abbr: 's', help: 'System prompt')
      ..addOption('model', abbr: 'm', help: 'Model to use')
      ..addFlag('stream', defaultsTo: true, help: 'Stream responses');
  }

  @override
  Future<int> run() async {
    final systemPrompt = argResults!['system'] as String?;
    final useStream = argResults!['stream'] as bool;

    print('PM Stack AI Chat (type "exit" to quit)\n');

    final messages = <Map<String, String>>[];

    if (systemPrompt != null) {
      messages.add({'role': 'system', 'content': systemPrompt});
      print('System: $systemPrompt\n');
    }

    while (true) {
      stdout.write('You: ');
      final input = stdin.readLineSync();

      if (input == null || input.toLowerCase() == 'exit') {
        print('Goodbye!');
        break;
      }

      messages.add({'role': 'user', 'content': input});

      stdout.write('AI: ');

      if (useStream) {
        final response = await _streamChat(messages);
        messages.add({'role': 'assistant', 'content': response});
      } else {
        final response = await _chat(messages);
        print(response);
        messages.add({'role': 'assistant', 'content': response});
      }

      print('');
    }

    return 0;
  }

  Future<String> _streamChat(List<Map<String, String>> messages) async {
    final request = http.Request(
      'POST',
      Uri.parse('http://localhost:1234/v1/chat/completions'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({
      'model': 'local-model',
      'messages': messages,
      'stream': true,
    });

    final response = await http.Client().send(request);
    final buffer = StringBuffer();

    await for (final chunk in response.stream.transform(utf8.decoder)) {
      for (final line in chunk.split('\n')) {
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6).trim();
          if (jsonStr == '[DONE]') continue;
          if (jsonStr.isEmpty) continue;

          try {
            final data = jsonDecode(jsonStr);
            final content = data['choices']?[0]?['delta']?['content'];
            if (content != null) {
              stdout.write(content);
              buffer.write(content);
            }
          } catch (e) {
            // Skip invalid JSON
          }
        }
      }
    }

    print('');
    return buffer.toString();
  }

  Future<String> _chat(List<Map<String, String>> messages) async {
    final response = await http.post(
      Uri.parse('http://localhost:1234/v1/chat/completions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'model': 'local-model',
        'messages': messages,
        'stream': false,
      }),
    );

    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'];
  }
}
```

#### Phase 5: Generate Command
```dart
// lib/cli/commands/generate_command.dart
import 'dart:io';
import 'package:args/command_runner.dart';
import '../services/ai_generator.dart';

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

class GenerateCodeCommand extends Command<int> {
  @override
  String get name => 'code';

  @override
  String get description => 'Generate code from prompt';

  GenerateCodeCommand() {
    argParser
      ..addOption('language', abbr: 'l', help: 'Programming language')
      ..addOption('output', abbr: 'o', help: 'Output file path')
      ..addOption('context', abbr: 'c', help: 'Context file to include');
  }

  @override
  Future<int> run() async {
    final prompt = argResults!.rest.join(' ');
    if (prompt.isEmpty) {
      print('Usage: pmstack-ai generate code <prompt>');
      return 1;
    }

    final language = argResults!['language'] as String?;
    final output = argResults!['output'] as String?;
    final contextFile = argResults!['context'] as String?;

    String? context;
    if (contextFile != null) {
      context = await File(contextFile).readAsString();
    }

    print('Generating code...\n');

    final generator = AIGenerator();
    final code = await generator.generateCode(
      prompt: prompt,
      language: language,
      context: context,
    );

    if (output != null) {
      await File(output).writeAsString(code);
      print('Code written to: $output');
    } else {
      print(code);
    }

    return 0;
  }
}
```

---

## Migration Status

### From pmgui-react to pmstack_flutter

#### Completed Features
- [x] App shell with header + sidebar
- [x] Dashboard screen (basic)
- [x] File Manager screen (basic)
- [x] Settings screen with persistence
- [x] Plugin architecture (registry, manager)
- [x] Theme system (dark/light)
- [x] AI service abstraction (5 providers)
- [x] LM Studio integration
- [x] Project templates

#### In Progress
- [ ] Terminal integration (flutter_pty + xterm)
- [ ] Git plugin full implementation
- [ ] Docker plugin full implementation
- [ ] Database plugin (MySQL + PostgreSQL)
- [ ] Code Editor plugin

#### Not Started (from React)
- [ ] Command palette (Ctrl+Shift+P)
- [ ] Global keyboard shortcuts
- [ ] Context menus (right-click)
- [ ] Floating terminal panel
- [ ] File preview pane
- [ ] Breadcrumb navigation
- [ ] Service status indicators

---

## Missing Features to Add

### Critical Missing Features

#### 1. LM Studio Auto-Detection & Management
```dart
// lib/plugins/ai/services/lm_studio_manager.dart
class LMStudioManager {
  // Auto-detect if LM Studio is installed
  Future<bool> isInstalled();

  // Check if server is running
  Future<bool> isServerRunning();

  // Get loaded model info
  Future<ModelInfo?> getLoadedModel();

  // Auto-start server with optimal settings
  Future<void> autoStart();

  // Suggest models based on available VRAM
  Future<List<ModelRecommendation>> suggestModels();
}
```

#### 2. AI Context Providers
```dart
// Automatically provide project context to AI
class AIContextProvider {
  // Get current file context
  Future<String> getCurrentFileContext();

  // Get project structure summary
  Future<String> getProjectStructure();

  // Get recent errors/logs
  Future<String> getRecentErrors();

  // Get selected code from editor
  Future<String?> getSelectedCode();
}
```

#### 3. AI Task Queue
```dart
// Handle multiple AI requests efficiently
class AITaskQueue {
  // Queue code generation tasks
  Future<void> queueCodeGen(CodeGenTask task);

  // Priority queue for urgent tasks
  Future<void> queueUrgent(AITask task);

  // Batch processing for related tasks
  Future<List<String>> processBatch(List<AITask> tasks);
}
```

#### 4. Marketplace Backend
```dart
// Plugin marketplace service
class MarketplaceService {
  // Fetch available plugins from server
  Future<List<PluginInfo>> fetchPlugins();

  // Download and install plugin
  Future<void> installPlugin(String pluginId);

  // Check for updates
  Future<List<PluginUpdate>> checkUpdates();

  // Validate license
  Future<bool> validateLicense(String pluginId, String key);
}
```

#### 5. AI-Powered Features (New)

##### Smart Code Completion
```dart
class SmartCompletion {
  // Context-aware completions
  Stream<Completion> getCompletions(String code, int cursorPosition);

  // Multi-line suggestions
  Future<String> suggestNextLines(String context);
}
```

##### AI Code Review
```dart
class AICodeReview {
  // Review staged changes before commit
  Future<ReviewResult> reviewChanges(List<GitChange> changes);

  // Suggest commit message
  Future<String> suggestCommitMessage(List<GitChange> changes);
}
```

##### Natural Language to Code
```dart
class NLToCode {
  // Convert description to code
  Future<String> generateFromDescription(
    String description,
    String language,
    String projectContext,
  );

  // Generate tests from code
  Future<String> generateTests(String code);
}
```

---

## Implementation Priority

### Phase 1: AI Manager MVP (Week 1-2)
1. LM Studio auto-detection
2. Server management UI in settings
3. Model selection dropdown
4. Basic chat interface
5. CLI tool scaffold (Rust)

### Phase 2: Smart Features (Week 3-4)
1. Context provider implementation
2. Code generation with project awareness
3. AI-powered code review
4. Task queue for batch processing

### Phase 3: Marketplace (Week 5-6)
1. Plugin discovery service
2. Install/update flow
3. License management
4. Plugin settings per plugin

### Phase 4: Polish (Week 7-8)
1. Command palette
2. Keyboard shortcuts
3. Animations and transitions
4. Performance optimization

---

## Configuration File

### ~/.config/pmstack/ai_config.json
```json
{
  "lmStudio": {
    "autoStart": true,
    "port": 1234,
    "defaultModel": "qwen3-vl-30b",
    "gpuLayers": "max",
    "contextLength": 32768
  },
  "providers": {
    "default": "lmStudio",
    "fallback": "groq"
  },
  "prompts": {
    "codeGeneration": "custom_prompt_id_or_default",
    "codeReview": "default",
    "chat": "default"
  },
  "behavior": {
    "streamResponses": true,
    "autoSaveHistory": true,
    "maxHistoryItems": 100,
    "contextWindowTokens": 8192
  }
}
```

---

## Quick Start Examples

### Example 1: Start LM Studio from PM Stack
```bash
# Using CLI
pmstack-ai server start
pmstack-ai model load qwen3-vl-30b
pmstack-ai chat "Explain this Flutter project structure"
```

### Example 2: Generate Code
```bash
# Generate a new Dart service
pmstack-ai generate code "Create a caching service for API responses with TTL support" \
  --language dart \
  --output lib/services/cache_service.dart
```

### Example 3: Review Code
```bash
# Review current git changes
pmstack-ai review --staged
```

### Example 4: Interactive Chat with Context
```bash
# Start chat with project context loaded
pmstack-ai chat --context-dir ./lib --system "You are helping with a Flutter project"
```

---

## Sources & References

- [LM Studio Server Documentation](https://lmstudio.ai/docs/developer/core/server)
- [LM Studio API Reference](https://lmstudio.ai/docs/api/)
- [LM Studio Developer Docs](https://lmstudio.ai/docs/developer)
- [OpenAI API Compatibility](https://lmstudio.ai/blog/lmstudio-v0.3.29)
