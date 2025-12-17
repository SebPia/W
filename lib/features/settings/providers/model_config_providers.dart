import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/model_config_repository.dart';
import '../models/model_config.dart';

final modelConfigRepositoryProvider = Provider<ModelConfigRepository>((ref) {
  return ModelConfigRepository();
});

/// Provider for all model configurations
final modelConfigsProvider = FutureProvider<List<ModelConfig>>((ref) async {
  final repo = ref.read(modelConfigRepositoryProvider);
  return repo.loadAll();
});

/// Provider for a specific model configuration by ID
final modelConfigByIdProvider = FutureProvider.family<ModelConfig?, String>((
  ref,
  id,
) async {
  final repo = ref.read(modelConfigRepositoryProvider);
  return repo.loadById(id);
});

/// Notifier for managing model configurations
class ModelConfigNotifier extends AsyncNotifier<List<ModelConfig>> {
  @override
  Future<List<ModelConfig>> build() async {
    final repo = ref.read(modelConfigRepositoryProvider);
    return repo.loadAll();
  }

  /// Update a model configuration
  Future<void> updateConfig(ModelConfig config) async {
    final repo = ref.read(modelConfigRepositoryProvider);
    state = AsyncData(
      [...?state.value]
        ..removeWhere((c) => c.id == config.id)
        ..add(config),
    );
    await repo.save(config);
  }

  /// Update inference settings for a model
  Future<void> updateInferenceConfig(
    String modelId,
    ModelInferenceConfig inferenceConfig,
  ) async {
    final repo = ref.read(modelConfigRepositoryProvider);
    final config = await repo.loadById(modelId);
    if (config != null) {
      final updated = config.copyWith(inferenceConfig: inferenceConfig);
      state = AsyncData(
        [...?state.value]
          ..removeWhere((c) => c.id == modelId)
          ..add(updated),
      );
      await repo.save(updated);
    }
  }

  /// Update vision settings for a model
  Future<void> updateVisionConfig(
    String modelId,
    ModelVisionConfig visionConfig,
  ) async {
    final repo = ref.read(modelConfigRepositoryProvider);
    final config = await repo.loadById(modelId);
    if (config != null) {
      final updated = config.copyWith(visionConfig: visionConfig);
      state = AsyncData(
        [...?state.value]
          ..removeWhere((c) => c.id == modelId)
          ..add(updated),
      );
      await repo.save(updated);
    }
  }

  /// Delete a model configuration
  Future<void> deleteConfig(String id) async {
    final repo = ref.read(modelConfigRepositoryProvider);
    state = AsyncData([...?state.value]..removeWhere((c) => c.id == id));
    await repo.delete(id);
  }

  /// Reset all configurations to defaults
  Future<void> resetToDefaults() async {
    final repo = ref.read(modelConfigRepositoryProvider);
    await repo.resetToDefaults();
    final configs = await repo.loadAll();
    state = AsyncData(configs);
  }
}

final modelConfigNotifierProvider =
    AsyncNotifierProvider<ModelConfigNotifier, List<ModelConfig>>(
      ModelConfigNotifier.new,
    );
