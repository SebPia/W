import 'package:flutter/foundation.dart';

enum PipelineProvider {
  github,
  gitlab,
  jenkins,
  circleCI,
  travis,
  azure,
}

enum PipelineStage {
  build,
  test,
  lint,
  security,
  deploy,
  notify,
}

class PipelineConfig {
  final PipelineProvider provider;
  final String name;
  final List<PipelineStage> stages;
  final Map<String, dynamic> configuration;

  PipelineConfig({
    required this.provider,
    required this.name,
    required this.stages,
    required this.configuration,
  });
}

class PipelineRun {
  final String id;
  final String pipelineName;
  final String status;
  final DateTime startTime;
  final DateTime? endTime;
  final Map<PipelineStage, String> stageResults;

  PipelineRun({
    required this.id,
    required this.pipelineName,
    required this.status,
    required this.startTime,
    this.endTime,
    required this.stageResults,
  });
}

class CICDAssistantService extends ChangeNotifier {
  bool _isGenerating = false;
  PipelineConfig? _lastGenerated;
  final List<PipelineRun> _runs = [];

  bool get isGenerating => _isGenerating;
  PipelineConfig? get lastGenerated => _lastGenerated;
  List<PipelineRun> get runs => List.unmodifiable(_runs);

  Future<PipelineConfig> generatePipeline({
    required PipelineProvider provider,
    required String projectType,
    required List<PipelineStage> stages,
    Map<String, dynamic>? customConfig,
  }) async {
    _isGenerating = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final config = _buildPipelineConfig(
      provider: provider,
      projectType: projectType,
      stages: stages,
      customConfig: customConfig,
    );

    _lastGenerated = config;
    _isGenerating = false;
    notifyListeners();

    return config;
  }

  PipelineConfig _buildPipelineConfig({
    required PipelineProvider provider,
    required String projectType,
    required List<PipelineStage> stages,
    Map<String, dynamic>? customConfig,
  }) {
    final configuration = <String, dynamic>{};

    switch (provider) {
      case PipelineProvider.github:
        configuration['workflow'] =
            _generateGitHubWorkflow(projectType, stages);
        break;
      case PipelineProvider.gitlab:
        configuration['pipeline'] =
            _generateGitLabPipeline(projectType, stages);
        break;
      case PipelineProvider.jenkins:
        configuration['jenkinsfile'] =
            _generateJenkinsfile(projectType, stages);
        break;
      case PipelineProvider.circleCI:
        configuration['config'] = _generateCircleCIConfig(projectType, stages);
        break;
      case PipelineProvider.travis:
        configuration['travis'] = _generateTravisConfig(projectType, stages);
        break;
      case PipelineProvider.azure:
        configuration['azure'] = _generateAzurePipeline(projectType, stages);
        break;
    }

    return PipelineConfig(
      provider: provider,
      name: '$projectType-pipeline',
      stages: stages,
      configuration: configuration,
    );
  }

  Map<String, dynamic> _generateGitHubWorkflow(
    String projectType,
    List<PipelineStage> stages,
  ) {
    return {
      'name': 'CI/CD Pipeline',
      'on': ['push', 'pull_request'],
      'jobs': {
        'build': {
          'runs-on': 'ubuntu-latest',
          'steps': [
            {'uses': 'actions/checkout@v3'},
            if (stages.contains(PipelineStage.build))
              {
                'name': 'Build',
                'run': _getBuildCommand(projectType),
              },
            if (stages.contains(PipelineStage.test))
              {
                'name': 'Test',
                'run': _getTestCommand(projectType),
              },
            if (stages.contains(PipelineStage.lint))
              {
                'name': 'Lint',
                'run': _getLintCommand(projectType),
              },
            if (stages.contains(PipelineStage.security))
              {
                'name': 'Security Scan',
                'run': 'npm audit',
              },
            if (stages.contains(PipelineStage.deploy))
              {
                'name': 'Deploy',
                'run': _getDeployCommand(projectType),
              },
          ],
        },
      },
    };
  }

  Map<String, dynamic> _generateGitLabPipeline(
    String projectType,
    List<PipelineStage> stages,
  ) {
    final stagesMap = <String, dynamic>{
      'stages': stages.map((s) => s.name).toList(),
    };

    if (stages.contains(PipelineStage.build)) {
      stagesMap['build'] = {
        'stage': 'build',
        'script': [_getBuildCommand(projectType)],
      };
    }

    if (stages.contains(PipelineStage.test)) {
      stagesMap['test'] = {
        'stage': 'test',
        'script': [_getTestCommand(projectType)],
      };
    }

    if (stages.contains(PipelineStage.deploy)) {
      stagesMap['deploy'] = {
        'stage': 'deploy',
        'script': [_getDeployCommand(projectType)],
        'only': ['main', 'master'],
      };
    }

    return stagesMap;
  }

  String _generateJenkinsfile(
    String projectType,
    List<PipelineStage> stages,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('pipeline {');
    buffer.writeln('  agent any');
    buffer.writeln('  stages {');

    for (final stage in stages) {
      buffer.writeln('    stage(\'${stage.name}\') {');
      buffer.writeln('      steps {');
      buffer
          .writeln('        sh \'${_getCommandForStage(stage, projectType)}\'');
      buffer.writeln('      }');
      buffer.writeln('    }');
    }

    buffer.writeln('  }');
    buffer.writeln('}');
    return buffer.toString();
  }

  Map<String, dynamic> _generateCircleCIConfig(
    String projectType,
    List<PipelineStage> stages,
  ) {
    return {
      'version': 2.1,
      'jobs': {
        'build': {
          'docker': [
            {'image': 'cimg/node:18.0'}
          ],
          'steps': [
            'checkout',
            ...stages.map((s) => {
                  'run': _getCommandForStage(s, projectType),
                }),
          ],
        },
      },
      'workflows': {
        'version': 2,
        'build_and_test': {
          'jobs': ['build']
        },
      },
    };
  }

  Map<String, dynamic> _generateTravisConfig(
    String projectType,
    List<PipelineStage> stages,
  ) {
    return {
      'language': _getLanguageForProjectType(projectType),
      'script': stages.map((s) => _getCommandForStage(s, projectType)).toList(),
    };
  }

  Map<String, dynamic> _generateAzurePipeline(
    String projectType,
    List<PipelineStage> stages,
  ) {
    return {
      'trigger': ['main'],
      'pool': {'vmImage': 'ubuntu-latest'},
      'steps': stages
          .map((s) => {
                'script': _getCommandForStage(s, projectType),
                'displayName': s.name,
              })
          .toList(),
    };
  }

  String _getBuildCommand(String projectType) {
    switch (projectType.toLowerCase()) {
      case 'flutter':
        return 'flutter build apk';
      case 'react':
        return 'npm run build';
      case 'node':
        return 'npm run build';
      case 'python':
        return 'python setup.py build';
      default:
        return 'make build';
    }
  }

  String _getTestCommand(String projectType) {
    switch (projectType.toLowerCase()) {
      case 'flutter':
        return 'flutter test';
      case 'react':
      case 'node':
        return 'npm test';
      case 'python':
        return 'pytest';
      default:
        return 'make test';
    }
  }

  String _getLintCommand(String projectType) {
    switch (projectType.toLowerCase()) {
      case 'flutter':
        return 'flutter analyze';
      case 'react':
      case 'node':
        return 'npm run lint';
      case 'python':
        return 'pylint src';
      default:
        return 'make lint';
    }
  }

  String _getDeployCommand(String projectType) {
    return 'echo "Deploy $projectType application"';
  }

  String _getCommandForStage(PipelineStage stage, String projectType) {
    switch (stage) {
      case PipelineStage.build:
        return _getBuildCommand(projectType);
      case PipelineStage.test:
        return _getTestCommand(projectType);
      case PipelineStage.lint:
        return _getLintCommand(projectType);
      case PipelineStage.security:
        return 'npm audit';
      case PipelineStage.deploy:
        return _getDeployCommand(projectType);
      case PipelineStage.notify:
        return 'echo "Notification sent"';
    }
  }

  String _getLanguageForProjectType(String projectType) {
    switch (projectType.toLowerCase()) {
      case 'node':
      case 'react':
        return 'node_js';
      case 'python':
        return 'python';
      case 'flutter':
        return 'dart';
      default:
        return 'generic';
    }
  }

  Future<String> exportPipelineConfig(PipelineConfig config) async {
    await Future.delayed(const Duration(milliseconds: 500));

    switch (config.provider) {
      case PipelineProvider.github:
        return '.github/workflows/ci.yml';
      case PipelineProvider.gitlab:
        return '.gitlab-ci.yml';
      case PipelineProvider.jenkins:
        return 'Jenkinsfile';
      case PipelineProvider.circleCI:
        return '.circleci/config.yml';
      case PipelineProvider.travis:
        return '.travis.yml';
      case PipelineProvider.azure:
        return 'azure-pipelines.yml';
    }
  }

  Future<PipelineRun> simulateRun(PipelineConfig config) async {
    final run = PipelineRun(
      id: 'run_${DateTime.now().millisecondsSinceEpoch}',
      pipelineName: config.name,
      status: 'running',
      startTime: DateTime.now(),
      stageResults: {},
    );

    _runs.add(run);
    notifyListeners();

    return run;
  }
}
