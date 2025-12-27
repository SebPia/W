class ProjectTemplatesService {
  final Map<String, Map<String, dynamic>> _templates = {
    'web': {
      'name': 'Web App',
      'description': 'Modern web application with React, Vue, or Angular',
      'type': 'web',
      'frameworks': ['react', 'vue', 'angular'],
      'tools': ['webpack', 'vite', 'rollup'],
    },
    'mobile': {
      'name': 'Mobile App',
      'description': 'Cross-platform mobile application',
      'type': 'mobile',
      'frameworks': ['flutter', 'react-native'],
    },
    'api': {
      'name': 'API Server',
      'description': 'RESTful API with Node.js, Python, or Go',
      'type': 'api',
      'frameworks': ['express', 'fastapi', 'gin'],
    },
    'desktop': {
      'name': 'Desktop App',
      'description': 'Desktop application with Electron or Flutter',
      'type': 'desktop',
      'frameworks': ['electron', 'flutter'],
    },
    'ml': {
      'name': 'ML Project',
      'description': 'Machine Learning project with Python',
      'type': 'ml',
      'frameworks': ['tensorflow', 'pytorch', 'scikit-learn'],
    },
  };

  List<Map<String, dynamic>> getAvailableTemplates() {
    return _templates.values.toList();
  }

  Future<Map<String, dynamic>> createTemplateProject({
    required String templateName,
    required String projectName,
    required Map<String, dynamic> customizations,
  }) async {
    final template = _templates.values.firstWhere(
      (t) => t['name'] == templateName,
      orElse: () => {},
    );

    if (template.isEmpty) {
      return {
        'success': false,
        'error': 'Template not found',
      };
    }

    return {
      'success': true,
      'projectName': projectName,
      'templateName': templateName,
      'customizations': customizations,
      'files': _generateFiles(template, projectName),
    };
  }

  Map<String, dynamic>? getTemplateDetails(String templateName) {
    return _templates.values
            .firstWhere(
              (t) => t['name'] == templateName,
              orElse: () => {},
            )
            .isEmpty
        ? null
        : _templates.values.firstWhere(
            (t) => t['name'] == templateName,
          );
  }

  Map<String, dynamic>? customizeTemplate(
    String templateName,
    Map<String, dynamic> customizations,
  ) {
    final template = getTemplateDetails(templateName);
    if (template == null) return null;

    return {
      ...template,
      'customizations': customizations,
    };
  }

  String getTemplateBoilerplate(String templateName) {
    final template = getTemplateDetails(templateName);
    if (template == null) return '';

    return '''
// ${template['name']} - Auto-generated boilerplate
// Type: ${template['type']}

class AppConfig {
  static const String appName = 'MyApp';
  static const String version = '1.0.0';
}

void main() {
  // Initialize app
}
''';
  }

  List<String> _generateFiles(
    Map<String, dynamic> template,
    String projectName,
  ) {
    return [
      'pubspec.yaml',
      'README.md',
      'lib/main.dart',
      'lib/config.dart',
      'test/widget_test.dart',
    ];
  }
}
