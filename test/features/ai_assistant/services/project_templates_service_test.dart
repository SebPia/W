import 'package:flutter_test/flutter_test.dart';
import 'package:pmstack_flutter/features/ai_assistant/services/project_templates_service.dart';

void main() {
  group('ProjectTemplatesService', () {
    late ProjectTemplatesService service;

    setUp(() {
      service = ProjectTemplatesService();
    });

    group('getAvailableTemplates', () {
      test('returns list of available templates', () {
        final templates = service.getAvailableTemplates();
        expect(templates, isNotEmpty);
        expect(templates.length, greaterThanOrEqualTo(5));
      });

      test('templates contain required fields', () {
        final templates = service.getAvailableTemplates();
        for (final template in templates) {
          expect(template['name'], isNotNull);
          expect(template['description'], isNotNull);
          expect(template['type'], isNotNull);
        }
      });

      test('includes Web, Mobile, API, Desktop, and ML templates', () {
        final templates = service.getAvailableTemplates();
        final types = templates.map((t) => t['type']).toSet();

        expect(types, contains('web'));
        expect(types, contains('mobile'));
        expect(types, contains('api'));
        expect(types, contains('desktop'));
        expect(types, contains('ml'));
      });
    });

    group('createTemplateProject', () {
      test('creates project with valid template', () async {
        final result = await service.createTemplateProject(
          templateName: 'Web App',
          projectName: 'test_web_app',
          customizations: {},
        );

        expect(result, isNotNull);
        expect(result['success'], isTrue);
        expect(result['projectName'], equals('test_web_app'));
      });

      test('fails gracefully with invalid template', () async {
        final result = await service.createTemplateProject(
          templateName: 'NonExistent',
          projectName: 'test_project',
          customizations: {},
        );

        expect(result['success'], isFalse);
        expect(result['error'], isNotNull);
      });
    });
  });
}
