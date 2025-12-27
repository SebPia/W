import 'package:flutter_test/flutter_test.dart';
import 'package:pmstack_flutter/features/ai_assistant/services/documentation_generator_service.dart';

void main() {
  group('DocumentationGeneratorService', () {
    late DocumentationGeneratorService service;

    setUp(() {
      service = DocumentationGeneratorService();
    });

    group('generateProjectDocs', () {
      test('generates complete project documentation', () async {
        final docs = await service.generateProjectDocs('/test/project');

        expect(docs, isNotNull);
        expect(docs['readme'], isNotNull);
        expect(docs['files'], isList);
      });

      test('includes all required sections', () async {
        final docs = await service.generateProjectDocs('/test/project');

        expect(docs['readme'], contains('Installation'));
        expect(docs['readme'], contains('Usage'));
        expect(docs['readme'], contains('Contributing'));
      });
    });

    group('generateAPIDocumentation', () {
      test('generates API docs from source code', () async {
        final apiDocs =
            await service.generateAPIDocumentation('/test/project/api');

        expect(apiDocs, isNotNull);
        expect(apiDocs['endpoints'], isList);
      });

      test('documents all endpoints with examples', () async {
        final apiDocs =
            await service.generateAPIDocumentation('/test/project/api');

        for (final endpoint in apiDocs['endpoints']) {
          expect(endpoint['method'], isNotNull);
          expect(endpoint['path'], isNotNull);
          expect(endpoint['description'], isNotNull);
        }
      });
    });

    group('generateSetupGuide', () {
      test('creates step-by-step setup guide', () async {
        final guide = await service.generateSetupGuide('/test/project');

        expect(guide, isNotNull);
        expect(guide['steps'], isList);
        expect(guide['steps'], isNotEmpty);
      });

      test('includes prerequisites and dependencies', () async {
        final guide = await service.generateSetupGuide('/test/project');

        expect(guide['prerequisites'], isList);
        expect(guide['dependencies'], isList);
      });
    });

    group('extractCodeExamples', () {
      test('extracts and documents code examples', () async {
        final examples = await service.extractCodeExamples('/test/project');

        expect(examples, isList);
        expect(examples, isNotEmpty);
      });

      test('includes example descriptions and usage', () async {
        final examples = await service.extractCodeExamples('/test/project');

        for (final example in examples) {
          expect(example['name'], isNotNull);
          expect(example['code'], isNotNull);
          expect(example['language'], isNotNull);
        }
      });
    });

    group('generateMarkdown', () {
      test('exports documentation as markdown', () async {
        final markdown = await service.generateMarkdown(
          title: 'My Project',
          content: {'overview': 'Test project'},
          outputPath: '/test/output.md',
        );

        expect(markdown, isNotNull);
        expect(markdown, contains('# My Project'));
      });
    });

    group('analyzeCodeStructure', () {
      test('analyzes project structure', () async {
        final structure = await service.analyzeCodeStructure('/test/project');

        expect(structure, isNotNull);
        expect(structure['modules'], isList);
        expect(structure['classes'], isList);
        expect(structure['functions'], isList);
      });
    });

    group('generateTypeScriptDefinitions', () {
      test('generates TypeScript .d.ts files', () async {
        final dts =
            await service.generateTypeScriptDefinitions('/test/project');

        expect(dts, isNotNull);
        expect(dts['interfaces'], isList);
        expect(dts['types'], isList);
      });
    });
  });
}
