import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'dart:io';

import 'package:pmstack_flutter/features/settings/data/model_config_repository.dart';
import 'package:pmstack_flutter/features/settings/models/model_config.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.baseDir);

  final String baseDir;

  @override
  Future<String?> getApplicationSupportPath() async => baseDir;
}

void main() {
  group('ModelConfigRepository', () {
    late Directory tempDir;
    late PathProviderPlatform oldInstance;
    late ModelConfigRepository repo;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('model_config_test_');
      oldInstance = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
      repo = ModelConfigRepository(fileName: 'test_model_configs.json');
    });

    tearDown(() {
      PathProviderPlatform.instance = oldInstance;
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('loads default configurations when file does not exist', () async {
      final configs = await repo.loadAll();
      expect(configs.length, 3);
      expect(configs[0].id, 'llama');
      expect(configs[1].id, 'qwen-vl');
      expect(configs[2].id, 'mistral');
    });

    test('llama configuration has correct default values', () async {
      final configs = await repo.loadAll();
      final llama = configs.firstWhere((c) => c.id == 'llama');

      expect(llama.name, 'LLaMA');
      expect(llama.parameters, '7B-70B');
      expect(llama.inferenceConfig.contextSize, 4096);
      expect(llama.inferenceConfig.batchSize, 512);
      expect(llama.inferenceConfig.ubatchSize, 512);
      expect(llama.inferenceConfig.flashAttention, true);
      expect(llama.inferenceConfig.temperature, 0.7);
      expect(llama.inferenceConfig.topP, 0.95);
    });

    test('qwen-vl configuration includes vision encoder settings', () async {
      final configs = await repo.loadAll();
      final qwen = configs.firstWhere((c) => c.id == 'qwen-vl');

      expect(qwen.name, 'Qwen-VL');
      expect(qwen.isVisionModel, true);
      expect(qwen.hasVisionEncoder, true);
      expect(qwen.visionConfig, isNotNull);
      expect(qwen.visionConfig!.imageSize, 768);
      expect(qwen.visionConfig!.patchSize, 16);
      expect(qwen.visionConfig!.embedDim, 1152);
      expect(qwen.visionConfig!.projectionDim, 2048);
    });

    test('mistral has extended context window', () async {
      final configs = await repo.loadAll();
      final mistral = configs.firstWhere((c) => c.id == 'mistral');

      expect(mistral.inferenceConfig.contextSize, 32768);
      expect(mistral.inferenceConfig.freqBase, 1000000.0);
    });

    test('saves and loads custom configuration', () async {
      const customConfig = ModelConfig(
        id: 'custom-model',
        name: 'Custom Model',
        description: 'A custom model',
        parameters: '13B',
        inferenceConfig: ModelInferenceConfig(
          contextSize: 2048,
          batchSize: 256,
          temperature: 0.5,
        ),
        tags: ['custom', 'test'],
      );

      await repo.save(customConfig);
      final loaded = await repo.loadById('custom-model');

      expect(loaded, isNotNull);
      expect(loaded!.id, 'custom-model');
      expect(loaded.inferenceConfig.contextSize, 2048);
      expect(loaded.inferenceConfig.temperature, 0.5);
    });

    test('updates existing configuration', () async {
      var configs = await repo.loadAll();
      final original = configs.firstWhere((c) => c.id == 'llama');

      final updated = original.copyWith(
        inferenceConfig: original.inferenceConfig.copyWith(
          temperature: 0.5,
          contextSize: 8192,
        ),
      );

      await repo.save(updated);
      final loaded = await repo.loadById('llama');

      expect(loaded!.inferenceConfig.temperature, 0.5);
      expect(loaded.inferenceConfig.contextSize, 8192);
    });

    test('copies ModelConfig with partial updates', () async {
      final config = ModelDefaults.llama;

      final modified = config.copyWith(
        inferenceConfig: config.inferenceConfig.copyWith(
          temperature: 0.2,
          topP: 0.9,
        ),
      );

      expect(modified.id, config.id); // Unchanged
      expect(modified.name, config.name); // Unchanged
      expect(modified.inferenceConfig.temperature, 0.2); // Changed
      expect(modified.inferenceConfig.topP, 0.9); // Changed
      expect(modified.inferenceConfig.batchSize, 512); // Unchanged
    });

    test('copies ModelInferenceConfig with partial updates', () async {
      final config = ModelDefaults.llama.inferenceConfig;

      final modified = config.copyWith(temperature: 1.0, maxTokens: 4096);

      expect(modified.temperature, 1.0);
      expect(modified.maxTokens, 4096);
      expect(modified.contextSize, 4096); // Default unchanged
      expect(modified.batchSize, 512); // Default unchanged
    });

    test('serializes and deserializes to JSON', () async {
      final config = ModelDefaults.qwenVl;
      final json = config.toJson();

      expect(json['id'], 'qwen-vl');
      expect(json['name'], 'Qwen-VL');
      expect(json['inferenceConfig'], isNotNull);
      expect(json['visionConfig'], isNotNull);

      final deserialized = ModelConfig.fromJson(json);
      expect(deserialized.id, config.id);
      expect(deserialized.name, config.name);
      expect(deserialized.visionConfig!.imageSize, 768);
    });

    test('handles partial JSON gracefully', () async {
      final minimalJson = {
        'id': 'test-model',
        'name': 'Test',
        'description': 'Test description',
      };

      final config = ModelConfig.fromJson(minimalJson);
      expect(config.id, 'test-model');
      expect(config.inferenceConfig.contextSize, 4096); // Default
      expect(config.inferenceConfig.temperature, 0.7); // Default
    });

    test('resets to defaults', () async {
      // Add custom config
      const custom = ModelConfig(
        id: 'custom',
        name: 'Custom',
        description: 'Custom',
        parameters: '5B',
      );
      await repo.save(custom);

      var configs = await repo.loadAll();
      expect(configs.any((c) => c.id == 'custom'), true);

      // Reset
      await repo.resetToDefaults();
      configs = await repo.loadAll();

      expect(configs.length, 3);
      expect(configs.any((c) => c.id == 'custom'), false);
      expect(configs.any((c) => c.id == 'llama'), true);
    });

    test('deletes configuration', () async {
      var configs = await repo.loadAll();
      expect(configs.any((c) => c.id == 'mistral'), true);

      await repo.delete('mistral');
      configs = await repo.loadAll();

      expect(configs.any((c) => c.id == 'mistral'), false);
    });

    test('ModelDefaults.getAll returns all defaults', () async {
      final defaults = ModelDefaults.getAll();
      expect(defaults.length, 3);
      expect(defaults.map((c) => c.id).toList(), [
        'llama',
        'qwen-vl',
        'mistral',
      ]);
    });

    test('ModelDefaults.getById returns correct default', () async {
      final llama = ModelDefaults.getById('llama');
      expect(llama, isNotNull);
      expect(llama!.name, 'LLaMA');

      final notFound = ModelDefaults.getById('non-existent');
      expect(notFound, isNull);
    });

    test('vision config serialization round-trip', () async {
      final original = ModelDefaults.qwenVl.visionConfig!;
      final json = original.toJson();
      final deserialized = ModelVisionConfig.fromJson(json);

      expect(deserialized.imageSize, original.imageSize);
      expect(deserialized.patchSize, original.patchSize);
      expect(deserialized.embedDim, original.embedDim);
      expect(deserialized.nLayers, original.nLayers);
    });

    test('tags are preserved in serialization', () async {
      final config = ModelDefaults.llama;
      expect(config.tags, isNotEmpty);

      final json = config.toJson();
      final deserialized = ModelConfig.fromJson(json);

      expect(deserialized.tags, config.tags);
      expect(deserialized.tags.contains('llm'), true);
    });
  });
}
