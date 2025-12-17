import 'dart:io';

import '../models/project_template.dart';
import '../../../plugins/ai/services/ai_service.dart';

/// Project creation configuration
class ProjectConfig {
  const ProjectConfig({
    required this.name,
    required this.path,
    required this.template,
    this.description,
    this.useAi = false,
    this.aiPrompt,
  });

  final String name;
  final String path;
  final ProjectTemplate template;
  final String? description;
  final bool useAi;
  final String? aiPrompt;

  String get fullPath => '$path/$name';
}

/// Project creation result
class ProjectResult {
  const ProjectResult({
    required this.success,
    this.projectPath,
    this.error,
    this.filesCreated = const [],
  });

  final bool success;
  final String? projectPath;
  final String? error;
  final List<String> filesCreated;
}

/// Project service for creating and managing projects
class ProjectService {
  ProjectService._();
  static final instance = ProjectService._();

  /// Create a new project from template
  Future<ProjectResult> createProject(
    ProjectConfig config, {
    AIService? aiService,
    void Function(String)? onProgress,
  }) async {
    final filesCreated = <String>[];

    try {
      final projectDir = Directory(config.fullPath);

      // Check if directory exists
      if (await projectDir.exists()) {
        return ProjectResult(
          success: false,
          error: 'Directory already exists: ${config.fullPath}',
        );
      }

      onProgress?.call('Creating project directory...');

      // Create project directory
      await projectDir.create(recursive: true);
      filesCreated.add(config.fullPath);

      // Variables for template processing
      final variables = {
        'name': config.name,
        'description': config.description ?? '',
        'author': Platform.environment['USER'] ?? 'author',
        'year': DateTime.now().year.toString(),
      };

      // Create template files
      onProgress?.call('Creating template files...');
      for (final templateFile in config.template.files) {
        await _createTemplateFile(
          config.fullPath,
          templateFile,
          variables,
          filesCreated,
        );
      }

      // Generate AI-enhanced files if requested
      if (config.useAi && aiService != null && config.aiPrompt != null) {
        onProgress?.call('Generating files with AI...');
        await _generateAiFiles(
          config,
          aiService,
          filesCreated,
          onProgress,
        );
      }

      // Create default files based on template type
      onProgress?.call('Creating default project structure...');
      await _createDefaultFiles(config, variables, filesCreated);

      // Run post-create commands
      if (config.template.commands.isNotEmpty) {
        onProgress?.call('Running setup commands...');
        for (final command in config.template.commands) {
          onProgress?.call('Running: $command');
          await _runCommand(config.fullPath, command);
        }
      }

      onProgress?.call('Project created successfully!');

      return ProjectResult(
        success: true,
        projectPath: config.fullPath,
        filesCreated: filesCreated,
      );
    } catch (e) {
      return ProjectResult(
        success: false,
        error: e.toString(),
        filesCreated: filesCreated,
      );
    }
  }

  Future<void> _createTemplateFile(
    String projectPath,
    TemplateFile templateFile,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    final fullPath = '$projectPath/${templateFile.path}';

    if (templateFile.isDirectory) {
      final dir = Directory(fullPath);
      await dir.create(recursive: true);
      filesCreated.add(fullPath);
    } else {
      final file = File(fullPath);
      await file.parent.create(recursive: true);

      final content = templateFile.processTemplate(variables);
      await file.writeAsString(content);
      filesCreated.add(fullPath);
    }
  }

  Future<void> _generateAiFiles(
    ProjectConfig config,
    AIService aiService,
    List<String> filesCreated,
    void Function(String)? onProgress,
  ) async {
    try {
      // Use AI to generate project-specific files
      final generatedContent = await aiService.generateFromTemplate(
        templateDescription: config.aiPrompt!,
        fileName: 'main',
        existingFiles: filesCreated,
        projectStructure: _getProjectStructure(config.template),
      );

      // Parse and create generated files
      // For now, save as a generated file
      final generatedFile = File('${config.fullPath}/generated_code.txt');
      await generatedFile.writeAsString(generatedContent);
      filesCreated.add(generatedFile.path);
    } catch (e) {
      onProgress?.call('AI generation failed: $e');
    }
  }

  String _getProjectStructure(ProjectTemplate template) {
    switch (template.category) {
      case TemplateCategory.web:
        return '''
├── src/
│   ├── components/
│   ├── pages/
│   ├── styles/
│   └── utils/
├── public/
├── package.json
└── README.md
''';
      case TemplateCategory.mobile:
        return '''
├── lib/
│   ├── models/
│   ├── screens/
│   ├── widgets/
│   └── services/
├── test/
├── pubspec.yaml
└── README.md
''';
      case TemplateCategory.backend:
        return '''
├── src/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   └── middleware/
├── tests/
├── config/
└── README.md
''';
      case TemplateCategory.fullstack:
        return '''
├── frontend/
│   └── src/
├── backend/
│   └── src/
├── shared/
├── docker-compose.yml
└── README.md
''';
      case TemplateCategory.cli:
        return '''
├── lib/
│   ├── commands/
│   └── utils/
├── bin/
├── test/
└── README.md
''';
      case TemplateCategory.other:
        return '''
├── src/
├── tests/
├── docs/
└── README.md
''';
    }
  }

  Future<void> _createDefaultFiles(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    // Create README.md
    final readme = File('${config.fullPath}/README.md');
    if (!await readme.exists()) {
      await readme.writeAsString('''
# ${config.name}

${config.description ?? 'A new project.'}

## Getting Started

This project was created with PM Stack using the ${config.template.name} template.

## Development

${config.template.commands.isNotEmpty ? config.template.commands.join('\n') : '# Add your development commands here'}
''');
      filesCreated.add(readme.path);
    }

    // Create .gitignore
    final gitignore = File('${config.fullPath}/.gitignore');
    if (!await gitignore.exists()) {
      await gitignore.writeAsString(_getGitignore(config.template));
      filesCreated.add(gitignore.path);
    }

    // Create template-specific files
    await _createTemplateSpecificFiles(config, variables, filesCreated);
  }

  Future<void> _createTemplateSpecificFiles(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    switch (config.template.id) {
      case 'flutter-app':
      case 'flutter-package':
        // Flutter project structure
        await _createFlutterProject(config, variables, filesCreated);
        break;
      case 'nextjs-app':
      case 'vue-app':
      case 'svelte-app':
        await _createWebProject(config, variables, filesCreated);
        break;
      case 'express-api':
      case 'fastapi':
      case 'go-api':
        await _createApiProject(config, variables, filesCreated);
        break;
      case 'dart-cli':
      case 'python-cli':
        await _createCliProject(config, variables, filesCreated);
        break;
    }
  }

  Future<void> _createFlutterProject(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    // Create pubspec.yaml
    final pubspec = File('${config.fullPath}/pubspec.yaml');
    if (!await pubspec.exists()) {
      await pubspec.writeAsString('''
name: ${_toSnakeCase(config.name)}
description: ${config.description ?? 'A new Flutter project.'}
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
''');
      filesCreated.add(pubspec.path);
    }

    // Create lib/main.dart
    final libDir = Directory('${config.fullPath}/lib');
    await libDir.create(recursive: true);
    final mainDart = File('${config.fullPath}/lib/main.dart');
    if (!await mainDart.exists()) {
      await mainDart.writeAsString('''
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${config.name}',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('${config.name}'),
      ),
      body: const Center(
        child: Text('Hello, World!'),
      ),
    );
  }
}
''');
      filesCreated.add(mainDart.path);
    }
  }

  Future<void> _createWebProject(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    // Create package.json
    final packageJson = File('${config.fullPath}/package.json');
    if (!await packageJson.exists()) {
      await packageJson.writeAsString('''
{
  "name": "${_toKebabCase(config.name)}",
  "version": "1.0.0",
  "description": "${config.description ?? ''}",
  "scripts": {
    "dev": "npm run start",
    "build": "npm run build",
    "start": "npm run start"
  },
  "dependencies": {},
  "devDependencies": {}
}
''');
      filesCreated.add(packageJson.path);
    }
  }

  Future<void> _createApiProject(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    final srcDir = Directory('${config.fullPath}/src');
    await srcDir.create(recursive: true);
    filesCreated.add(srcDir.path);
  }

  Future<void> _createCliProject(
    ProjectConfig config,
    Map<String, String> variables,
    List<String> filesCreated,
  ) async {
    final binDir = Directory('${config.fullPath}/bin');
    final libDir = Directory('${config.fullPath}/lib');
    await binDir.create(recursive: true);
    await libDir.create(recursive: true);
    filesCreated.add(binDir.path);
    filesCreated.add(libDir.path);
  }

  String _getGitignore(ProjectTemplate template) {
    final common = '''
# IDE
.idea/
.vscode/
*.swp
*.swo
.DS_Store

# Logs
*.log
logs/
''';

    switch (template.category) {
      case TemplateCategory.mobile:
        return '''
$common
# Flutter/Dart
.dart_tool/
.packages
build/
*.iml
.metadata
.flutter-plugins
.flutter-plugins-dependencies
''';
      case TemplateCategory.web:
        return '''
$common
# Node
node_modules/
dist/
.next/
.nuxt/
.svelte-kit/
''';
      case TemplateCategory.backend:
        return '''
$common
# Python
__pycache__/
*.pyc
.venv/
venv/

# Node
node_modules/

# Go
vendor/
''';
      default:
        return common;
    }
  }

  Future<ProcessResult> _runCommand(String workingDir, String command) async {
    final parts = command.split(' ');
    return Process.run(
      parts.first,
      parts.skip(1).toList(),
      workingDirectory: workingDir,
      runInShell: true,
    );
  }

  String _toSnakeCase(String input) {
    return input
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
        .toLowerCase()
        .replaceAll(RegExp(r'_+'), '_');
  }

  String _toKebabCase(String input) {
    return input
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '-')
        .toLowerCase()
        .replaceAll(RegExp(r'-+'), '-');
  }
}
