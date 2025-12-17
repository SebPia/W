import 'package:flutter/material.dart';

/// Project template category
enum TemplateCategory {
  web('Web', Icons.web_rounded),
  mobile('Mobile', Icons.phone_android_rounded),
  backend('Backend', Icons.dns_rounded),
  fullstack('Full Stack', Icons.layers_rounded),
  cli('CLI/Tools', Icons.terminal_rounded),
  other('Other', Icons.folder_rounded);

  const TemplateCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Project template definition
class ProjectTemplate {
  const ProjectTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    this.tags = const [],
    this.files = const [],
    this.commands = const [],
    this.dependencies = const {},
  });

  final String id;
  final String name;
  final String description;
  final TemplateCategory category;
  final IconData icon;
  final Color color;
  final List<String> tags;
  final List<TemplateFile> files;
  final List<String> commands; // Post-create commands to run
  final Map<String, String> dependencies; // Package manager deps

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category.name,
        'tags': tags,
        'files': files.map((f) => f.toJson()).toList(),
        'commands': commands,
        'dependencies': dependencies,
      };
}

/// Template file definition
class TemplateFile {
  const TemplateFile({
    required this.path,
    this.content,
    this.templateContent,
    this.isDirectory = false,
  });

  final String path;
  final String? content; // Static content
  final String? templateContent; // Template with variables like {{name}}
  final bool isDirectory;

  Map<String, dynamic> toJson() => {
        'path': path,
        'content': content,
        'templateContent': templateContent,
        'isDirectory': isDirectory,
      };

  /// Process template content with variables
  String processTemplate(Map<String, String> variables) {
    var result = templateContent ?? content ?? '';
    for (final entry in variables.entries) {
      result = result.replaceAll('{{${entry.key}}}', entry.value);
    }
    return result;
  }
}

/// Built-in templates
class BuiltInTemplates {
  static const List<ProjectTemplate> all = [
    // Flutter Templates
    ProjectTemplate(
      id: 'flutter-app',
      name: 'Flutter App',
      description: 'Cross-platform mobile/desktop app with Flutter',
      category: TemplateCategory.mobile,
      icon: Icons.flutter_dash,
      color: Color(0xFF02569B),
      tags: ['flutter', 'dart', 'mobile', 'desktop'],
      commands: ['flutter pub get'],
    ),
    ProjectTemplate(
      id: 'flutter-package',
      name: 'Flutter Package',
      description: 'Reusable Flutter/Dart package',
      category: TemplateCategory.other,
      icon: Icons.inventory_2_rounded,
      color: Color(0xFF02569B),
      tags: ['flutter', 'dart', 'package'],
      commands: ['flutter pub get'],
    ),

    // Web Templates
    ProjectTemplate(
      id: 'nextjs-app',
      name: 'Next.js App',
      description: 'React framework with SSR, API routes, and more',
      category: TemplateCategory.web,
      icon: Icons.code_rounded,
      color: Color(0xFF000000),
      tags: ['react', 'nextjs', 'typescript', 'web'],
      commands: ['npm install'],
    ),
    ProjectTemplate(
      id: 'vue-app',
      name: 'Vue.js App',
      description: 'Progressive JavaScript framework',
      category: TemplateCategory.web,
      icon: Icons.code_rounded,
      color: Color(0xFF42B883),
      tags: ['vue', 'typescript', 'web'],
      commands: ['npm install'],
    ),
    ProjectTemplate(
      id: 'svelte-app',
      name: 'SvelteKit App',
      description: 'Cybernetically enhanced web apps',
      category: TemplateCategory.web,
      icon: Icons.code_rounded,
      color: Color(0xFFFF3E00),
      tags: ['svelte', 'typescript', 'web'],
      commands: ['npm install'],
    ),

    // Backend Templates
    ProjectTemplate(
      id: 'express-api',
      name: 'Express.js API',
      description: 'Node.js REST API with Express',
      category: TemplateCategory.backend,
      icon: Icons.api_rounded,
      color: Color(0xFF339933),
      tags: ['nodejs', 'express', 'api', 'typescript'],
      commands: ['npm install'],
    ),
    ProjectTemplate(
      id: 'fastapi',
      name: 'FastAPI',
      description: 'Modern Python web framework for APIs',
      category: TemplateCategory.backend,
      icon: Icons.api_rounded,
      color: Color(0xFF009688),
      tags: ['python', 'fastapi', 'api'],
      commands: ['pip install -r requirements.txt'],
    ),
    ProjectTemplate(
      id: 'go-api',
      name: 'Go API',
      description: 'REST API with Go and Chi/Gin',
      category: TemplateCategory.backend,
      icon: Icons.api_rounded,
      color: Color(0xFF00ADD8),
      tags: ['go', 'api', 'rest'],
      commands: ['go mod tidy'],
    ),

    // Full Stack Templates
    ProjectTemplate(
      id: 't3-stack',
      name: 'T3 Stack',
      description: 'Next.js + tRPC + Prisma + NextAuth',
      category: TemplateCategory.fullstack,
      icon: Icons.layers_rounded,
      color: Color(0xFF9333EA),
      tags: ['nextjs', 'trpc', 'prisma', 'typescript'],
      commands: ['npm install'],
    ),
    ProjectTemplate(
      id: 'laravel-app',
      name: 'Laravel App',
      description: 'PHP framework with Blade/Livewire',
      category: TemplateCategory.fullstack,
      icon: Icons.layers_rounded,
      color: Color(0xFFFF2D20),
      tags: ['php', 'laravel', 'web'],
      commands: ['composer install', 'npm install'],
    ),

    // CLI Templates
    ProjectTemplate(
      id: 'dart-cli',
      name: 'Dart CLI',
      description: 'Command-line tool with Dart',
      category: TemplateCategory.cli,
      icon: Icons.terminal_rounded,
      color: Color(0xFF02569B),
      tags: ['dart', 'cli'],
      commands: ['dart pub get'],
    ),
    ProjectTemplate(
      id: 'python-cli',
      name: 'Python CLI',
      description: 'Command-line tool with Click/Typer',
      category: TemplateCategory.cli,
      icon: Icons.terminal_rounded,
      color: Color(0xFF3776AB),
      tags: ['python', 'cli'],
      commands: ['pip install -r requirements.txt'],
    ),
  ];

  static ProjectTemplate? getById(String id) {
    try {
      return all.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<ProjectTemplate> getByCategory(TemplateCategory category) {
    return all.where((t) => t.category == category).toList();
  }

  static List<ProjectTemplate> search(String query) {
    final lowerQuery = query.toLowerCase();
    return all.where((t) {
      return t.name.toLowerCase().contains(lowerQuery) ||
          t.description.toLowerCase().contains(lowerQuery) ||
          t.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }
}
