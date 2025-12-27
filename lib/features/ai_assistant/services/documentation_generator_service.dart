import 'package:flutter/foundation.dart';

enum DocumentationType {
  api,
  userGuide,
  technical,
  readme,
  changelog,
  architecture,
}

class DocumentationSection {
  final String title;
  final String content;
  final int level;
  final List<String>? codeExamples;
  final List<String>? images;

  DocumentationSection({
    required this.title,
    required this.content,
    this.level = 1,
    this.codeExamples,
    this.images,
  });
}

class GeneratedDocumentation {
  final String title;
  final DocumentationType type;
  final List<DocumentationSection> sections;
  final String generatedContent;
  final DateTime createdAt;

  GeneratedDocumentation({
    required this.title,
    required this.type,
    required this.sections,
    required this.generatedContent,
    required this.createdAt,
  });
}

class DocumentationGeneratorService extends ChangeNotifier {
  bool _isGenerating = false;
  GeneratedDocumentation? _lastGenerated;
  final List<GeneratedDocumentation> _history = [];

  bool get isGenerating => _isGenerating;
  GeneratedDocumentation? get lastGenerated => _lastGenerated;
  List<GeneratedDocumentation> get history => List.unmodifiable(_history);

  Future<GeneratedDocumentation> generateDocumentation({
    required String projectPath,
    required DocumentationType type,
    Map<String, dynamic>? options,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final sections = await _analyzeSections(projectPath, type);
      final content = await _generateContent(sections, type);

      final documentation = GeneratedDocumentation(
        title: _getTitleForType(type),
        type: type,
        sections: sections,
        generatedContent: content,
        createdAt: DateTime.now(),
      );

      _lastGenerated = documentation;
      _history.add(documentation);
      _isGenerating = false;
      notifyListeners();

      return documentation;
    } catch (e) {
      _isGenerating = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<List<DocumentationSection>> _analyzeSections(
    String projectPath,
    DocumentationType type,
  ) async {
    await Future.delayed(const Duration(seconds: 2));

    switch (type) {
      case DocumentationType.api:
        return _generateApiSections();
      case DocumentationType.userGuide:
        return _generateUserGuideSections();
      case DocumentationType.technical:
        return _generateTechnicalSections();
      case DocumentationType.readme:
        return _generateReadmeSections();
      case DocumentationType.changelog:
        return _generateChangelogSections();
      case DocumentationType.architecture:
        return _generateArchitectureSections();
    }
  }

  List<DocumentationSection> _generateApiSections() {
    return [
      DocumentationSection(
        title: 'Introduction',
        content:
            'This API provides comprehensive access to application features.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Authentication',
        content: 'All API requests require authentication using Bearer tokens.',
        level: 1,
        codeExamples: [
          '''
curl -H "Authorization: Bearer YOUR_TOKEN" \\
  https://api.example.com/v1/users
'''
        ],
      ),
      DocumentationSection(
        title: 'Endpoints',
        content: 'Available API endpoints and their usage.',
        level: 1,
      ),
      DocumentationSection(
        title: 'GET /users',
        content: 'Retrieve a list of users.',
        level: 2,
        codeExamples: [
          '''
// Request
GET /api/v1/users

// Response
{
  "users": [
    {"id": 1, "name": "John Doe"},
    {"id": 2, "name": "Jane Smith"}
  ]
}
'''
        ],
      ),
      DocumentationSection(
        title: 'POST /users',
        content: 'Create a new user.',
        level: 2,
        codeExamples: [
          '''
// Request
POST /api/v1/users
{
  "name": "New User",
  "email": "user@example.com"
}

// Response
{
  "id": 3,
  "name": "New User",
  "email": "user@example.com"
}
'''
        ],
      ),
      DocumentationSection(
        title: 'Error Handling',
        content: 'Standard HTTP status codes are used for errors.',
        level: 1,
        codeExamples: [
          '''
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid email format"
  }
}
'''
        ],
      ),
    ];
  }

  List<DocumentationSection> _generateUserGuideSections() {
    return [
      DocumentationSection(
        title: 'Getting Started',
        content:
            'Welcome to the application! This guide will help you get started.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Installation',
        content:
            'Follow these steps to install the application on your system.',
        level: 2,
      ),
      DocumentationSection(
        title: 'Basic Usage',
        content: 'Learn the fundamental features and how to use them.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Advanced Features',
        content: 'Explore advanced functionality and customization options.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Troubleshooting',
        content: 'Common issues and their solutions.',
        level: 1,
      ),
    ];
  }

  List<DocumentationSection> _generateTechnicalSections() {
    return [
      DocumentationSection(
        title: 'Technical Overview',
        content: 'Detailed technical documentation for developers.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Architecture',
        content: 'System architecture and design patterns used.',
        level: 2,
        codeExamples: [
          '''
// Clean Architecture Layers
- Presentation Layer (UI)
- Domain Layer (Business Logic)
- Data Layer (Repository Pattern)
'''
        ],
      ),
      DocumentationSection(
        title: 'Technologies Used',
        content: 'Stack: Flutter, Dart, Firebase, REST APIs',
        level: 2,
      ),
      DocumentationSection(
        title: 'Development Setup',
        content: 'Instructions for setting up the development environment.',
        level: 2,
        codeExamples: [
          '''
# Clone repository
git clone https://github.com/example/project.git

# Install dependencies
flutter pub get

# Run the app
flutter run
'''
        ],
      ),
      DocumentationSection(
        title: 'Testing',
        content: 'How to run tests and write new test cases.',
        level: 2,
      ),
    ];
  }

  List<DocumentationSection> _generateReadmeSections() {
    return [
      DocumentationSection(
        title: 'Project Name',
        content: 'Brief description of what this project does.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Features',
        content: '- Feature 1\n- Feature 2\n- Feature 3',
        level: 2,
      ),
      DocumentationSection(
        title: 'Installation',
        content: 'Quick installation guide.',
        level: 2,
        codeExamples: ['npm install\nnpm start'],
      ),
      DocumentationSection(
        title: 'Usage',
        content: 'Basic usage examples.',
        level: 2,
      ),
      DocumentationSection(
        title: 'Contributing',
        content: 'Guidelines for contributing to the project.',
        level: 2,
      ),
      DocumentationSection(
        title: 'License',
        content: 'MIT License',
        level: 2,
      ),
    ];
  }

  List<DocumentationSection> _generateChangelogSections() {
    return [
      DocumentationSection(
        title: 'Changelog',
        content: 'All notable changes to this project.',
        level: 1,
      ),
      DocumentationSection(
        title: 'Version 1.2.0 - 2024-12-27',
        content:
            '### Added\n- New AI assistant features\n- Security scanner\n\n### Fixed\n- Bug in user authentication',
        level: 2,
      ),
      DocumentationSection(
        title: 'Version 1.1.0 - 2024-12-15',
        content:
            '### Added\n- Documentation generator\n- Project templates\n\n### Changed\n- Improved UI/UX',
        level: 2,
      ),
    ];
  }

  List<DocumentationSection> _generateArchitectureSections() {
    return [
      DocumentationSection(
        title: 'System Architecture',
        content: 'Overview of the system architecture and design decisions.',
        level: 1,
      ),
      DocumentationSection(
        title: 'High-Level Architecture',
        content: 'The system follows a layered architecture pattern.',
        level: 2,
      ),
      DocumentationSection(
        title: 'Component Diagram',
        content: 'Key components and their interactions.',
        level: 2,
      ),
      DocumentationSection(
        title: 'Data Flow',
        content: 'How data flows through the system.',
        level: 2,
      ),
      DocumentationSection(
        title: 'Security Architecture',
        content: 'Security measures and authentication flow.',
        level: 2,
      ),
    ];
  }

  Future<String> _generateContent(
    List<DocumentationSection> sections,
    DocumentationType type,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final buffer = StringBuffer();

    for (final section in sections) {
      final prefix = '#' * section.level;
      buffer.writeln('$prefix ${section.title}\n');
      buffer.writeln('${section.content}\n');

      if (section.codeExamples != null) {
        for (final example in section.codeExamples!) {
          buffer.writeln('```');
          buffer.writeln(example);
          buffer.writeln('```\n');
        }
      }

      buffer.writeln();
    }

    return buffer.toString();
  }

  String _getTitleForType(DocumentationType type) {
    switch (type) {
      case DocumentationType.api:
        return 'API Documentation';
      case DocumentationType.userGuide:
        return 'User Guide';
      case DocumentationType.technical:
        return 'Technical Documentation';
      case DocumentationType.readme:
        return 'README';
      case DocumentationType.changelog:
        return 'Changelog';
      case DocumentationType.architecture:
        return 'Architecture Documentation';
    }
  }

  Future<void> exportDocumentation(
    GeneratedDocumentation doc,
    String outputPath,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
