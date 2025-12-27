import 'package:flutter_test/flutter_test.dart';
import 'package:pmstack_flutter/features/ai_assistant/services/cicd_assistant_service.dart';

void main() {
  group('CICDAssistantService', () {
    late CICDAssistantService service;

    setUp(() {
      service = CICDAssistantService();
    });

    group('generateGitHubActionsWorkflow', () {
      test('generates GitHub Actions workflow', () async {
        final workflow = await service.generateGitHubActionsWorkflow(
          projectType: 'nodejs',
          buildSteps: ['npm install', 'npm test', 'npm run build'],
        );

        expect(workflow, isNotNull);
        expect(workflow['name'], contains('CI/CD'));
        expect(workflow['on'], contains('push'));
      });

      test('includes test and build jobs', () async {
        final workflow = await service.generateGitHubActionsWorkflow(
          projectType: 'python',
          buildSteps: ['pip install', 'pytest'],
        );

        expect(workflow['jobs'], isNotNull);
        expect(workflow['jobs'].keys, contains('build'));
      });

      test('supports matrix builds', () async {
        final workflow = await service.generateGitHubActionsWorkflow(
          projectType: 'nodejs',
          buildSteps: [],
          matrix: {
            'node-version': ['14', '16', '18']
          },
        );

        expect(workflow['jobs']['build']['strategy']['matrix'], isNotNull);
      });
    });

    group('generateJenkinsPipeline', () {
      test('generates Jenkinsfile', () async {
        final pipeline = await service.generateJenkinsPipeline(
          projectType: 'docker',
          stages: ['Build', 'Test', 'Deploy'],
        );

        expect(pipeline, isNotNull);
        expect(pipeline['pipeline']['stages'], isList);
      });

      test('includes all specified stages', () async {
        final pipeline = await service.generateJenkinsPipeline(
          projectType: 'maven',
          stages: ['Checkout', 'Build', 'Test', 'Archive'],
        );

        expect(pipeline['pipeline']['stages'].length, equals(4));
      });
    });

    group('generateGitLabCI', () {
      test('generates .gitlab-ci.yml', () async {
        final gitlab = await service.generateGitLabCI(
          projectType: 'go',
          stages: ['build', 'test', 'deploy'],
        );

        expect(gitlab, isNotNull);
        expect(gitlab['stages'], isList);
      });
    });

    group('generateDeploymentAutomation', () {
      test('generates deployment scripts', () async {
        final deployment = await service.generateDeploymentAutomation(
          target: 'kubernetes',
          environment: 'production',
        );

        expect(deployment, isNotNull);
        expect(deployment['scripts'], isList);
      });

      test('supports multiple deployment targets', () async {
        for (final target in ['docker', 'kubernetes', 'aws', 'heroku']) {
          final deployment = await service.generateDeploymentAutomation(
            target: target,
            environment: 'staging',
          );

          expect(deployment['target'], equals(target));
        }
      });

      test('includes zero-downtime deployment strategy', () async {
        final deployment = await service.generateDeploymentAutomation(
          target: 'kubernetes',
          environment: 'production',
          zeroDowntime: true,
        );

        expect(deployment['zeroDowntimeSteps'], isList);
      });
    });

    group('optimizeBuildPipeline', () {
      test('provides optimization suggestions', () async {
        final suggestions = await service.optimizeBuildPipeline(
          currentBuildTime: 600,
          stages: ['test', 'build', 'deploy'],
        );

        expect(suggestions, isList);
        expect(suggestions, isNotEmpty);
      });

      test('includes caching strategies', () async {
        final suggestions = await service.optimizeBuildPipeline(
          currentBuildTime: 300,
          stages: ['npm_install', 'build'],
        );

        expect(suggestions.any((s) => s['type'] == 'caching'), isTrue);
      });
    });

    group('generateRollbackProcedure', () {
      test('creates rollback automation', () async {
        final rollback = await service.generateRollbackProcedure(
          previousVersion: '1.0.0',
          currentVersion: '1.1.0',
          deploymentTarget: 'kubernetes',
        );

        expect(rollback, isNotNull);
        expect(rollback['commands'], isList);
      });
    });

    group('validatePipeline', () {
      test('validates CI/CD pipeline syntax', () async {
        final validation = await service.validatePipeline(
          pipelineFile: 'Jenkinsfile',
          content: 'pipeline { stages { stage("Build") {} } }',
        );

        expect(validation['isValid'], isBool);
        expect(validation['errors'], isList);
      });
    });
  });
}
