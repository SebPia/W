import 'package:flutter/foundation.dart';

class ProjectTemplate {
  final String id;
  final String name;
  final String description;
  final String language;
  final List<String> frameworks;
  final Map<String, dynamic> structure;
  final List<String> dependencies;

  ProjectTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.language,
    required this.frameworks,
    required this.structure,
    required this.dependencies,
  });
}

class ProjectTemplatesService extends ChangeNotifier {
  final List<ProjectTemplate> _templates = [];
  bool _isGenerating = false;
  String? _lastError;

  List<ProjectTemplate> get templates => List.unmodifiable(_templates);
  bool get isGenerating => _isGenerating;
  String? get lastError => _lastError;

  ProjectTemplatesService() {
    _initializeTemplates();
  }

  void _initializeTemplates() {
    _templates.addAll([
      ProjectTemplate(
        id: 'flutter_clean_arch',
        name: 'Flutter Clean Architecture',
        description: 'Flutter project with clean architecture pattern',
        language: 'Dart',
        frameworks: ['Flutter', 'Bloc', 'GetIt'],
        structure: {
          'lib': {
            'core': ['network', 'utils', 'constants'],
            'features': ['data', 'domain', 'presentation'],
            'app': ['routes', 'theme', 'config']
          }
        },
        dependencies: ['flutter_bloc', 'get_it', 'dio', 'equatable'],
      ),
      ProjectTemplate(
        id: 'react_typescript',
        name: 'React + TypeScript',
        description: 'Modern React app with TypeScript and Vite',
        language: 'TypeScript',
        frameworks: ['React', 'Vite', 'TailwindCSS'],
        structure: {
          'src': {
            'components': ['common', 'features'],
            'hooks': [],
            'services': [],
            'types': [],
            'utils': []
          }
        },
        dependencies: ['react', 'typescript', 'vite', 'tailwindcss'],
      ),
      ProjectTemplate(
        id: 'node_express_api',
        name: 'Node.js Express API',
        description: 'RESTful API with Express and TypeScript',
        language: 'TypeScript',
        frameworks: ['Node.js', 'Express', 'TypeORM'],
        structure: {
          'src': {
            'controllers': [],
            'models': [],
            'routes': [],
            'middleware': [],
            'services': [],
            'config': []
          }
        },
        dependencies: ['express', 'typeorm', 'typescript', 'joi'],
      ),
      ProjectTemplate(
        id: 'python_fastapi',
        name: 'Python FastAPI',
        description: 'Modern Python API with FastAPI',
        language: 'Python',
        frameworks: ['FastAPI', 'SQLAlchemy', 'Pydantic'],
        structure: {
          'app': {
            'api': ['endpoints', 'dependencies'],
            'core': ['config', 'security'],
            'models': [],
            'schemas': [],
            'services': []
          }
        },
        dependencies: ['fastapi', 'uvicorn', 'sqlalchemy', 'pydantic'],
      ),
      ProjectTemplate(
        id: 'microservices_docker',
        name: 'Microservices with Docker',
        description: 'Microservices architecture with Docker Compose',
        language: 'Multi',
        frameworks: ['Docker', 'Kubernetes', 'gRPC'],
        structure: {
          'services': {
            'api-gateway': [],
            'auth-service': [],
            'user-service': [],
            'notification-service': []
          },
          'shared': ['proto', 'common'],
          'infrastructure': ['docker', 'kubernetes']
        },
        dependencies: ['docker', 'kubernetes', 'grpc', 'consul'],
      ),
    ]);
  }

  Future<Map<String, dynamic>> generateProject({
    required String templateId,
    required String projectName,
    required String outputPath,
    Map<String, dynamic>? customConfig,
  }) async {
    _isGenerating = true;
    _lastError = null;
    notifyListeners();

    try {
      final template = _templates.firstWhere((t) => t.id == templateId);

      final result = await _generateFromTemplate(
        template: template,
        projectName: projectName,
        outputPath: outputPath,
        customConfig: customConfig,
      );

      _isGenerating = false;
      notifyListeners();
      return result;
    } catch (e) {
      _lastError = e.toString();
      _isGenerating = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _generateFromTemplate({
    required ProjectTemplate template,
    required String projectName,
    required String outputPath,
    Map<String, dynamic>? customConfig,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    final generatedFiles = <String>[];
    final structure = _buildStructure(template.structure, projectName);

    generatedFiles.addAll(structure);
    generatedFiles.add('$projectName/README.md');
    generatedFiles.add('$projectName/.gitignore');
    generatedFiles.add('$projectName/package.json');

    return {
      'projectName': projectName,
      'template': template.name,
      'filesGenerated': generatedFiles.length,
      'files': generatedFiles,
      'dependencies': template.dependencies,
      'nextSteps': [
        'cd $projectName',
        'Install dependencies',
        'Configure environment variables',
        'Run the project'
      ]
    };
  }

  List<String> _buildStructure(
      Map<String, dynamic> structure, String basePath) {
    final files = <String>[];

    void traverse(Map<String, dynamic> node, String currentPath) {
      node.forEach((key, value) {
        final path = '$currentPath/$key';
        if (value is Map<String, dynamic>) {
          traverse(value, path);
        } else if (value is List) {
          for (final item in value) {
            files.add('$path/$item');
          }
        }
      });
    }

    traverse(structure, basePath);
    return files;
  }

  Future<String> generateCustomTemplate({
    required String name,
    required String description,
    required String language,
    required List<String> features,
  }) async {
    _isGenerating = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final customTemplate = ProjectTemplate(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      language: language,
      frameworks: features,
      structure: {
        'src': {'core': [], 'features': [], 'utils': []}
      },
      dependencies: [],
    );

    _templates.add(customTemplate);
    _isGenerating = false;
    notifyListeners();

    return customTemplate.id;
  }

  List<ProjectTemplate> searchTemplates(String query) {
    final lowerQuery = query.toLowerCase();
    return _templates.where((template) {
      return template.name.toLowerCase().contains(lowerQuery) ||
          template.description.toLowerCase().contains(lowerQuery) ||
          template.language.toLowerCase().contains(lowerQuery) ||
          template.frameworks.any((f) => f.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  ProjectTemplate? getTemplateById(String id) {
    try {
      return _templates.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }
}
