import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/model_config.dart';

/// Repository for managing model configurations
class ModelConfigRepository {
  ModelConfigRepository({this.fileName = 'model_configs.json'});

  final String fileName;

  /// Load all model configurations
  Future<List<ModelConfig>> loadAll() async {
    final file = await _file();
    if (!await file.exists()) {
      return ModelDefaults.getAll();
    }

    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => ModelConfig.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return ModelDefaults.getAll();
    }
  }

  /// Load specific model configuration by ID
  Future<ModelConfig?> loadById(String id) async {
    final configs = await loadAll();
    try {
      return configs.firstWhere((config) => config.id == id);
    } catch (_) {
      return ModelDefaults.getById(id);
    }
  }

  /// Save model configuration
  Future<void> save(ModelConfig config) async {
    final configs = await loadAll();
    final index = configs.indexWhere((c) => c.id == config.id);

    if (index >= 0) {
      configs[index] = config;
    } else {
      configs.add(config);
    }

    await _saveAll(configs);
  }

  /// Save all model configurations
  Future<void> saveAll(List<ModelConfig> configs) async {
    await _saveAll(configs);
  }

  /// Delete model configuration
  Future<void> delete(String id) async {
    final configs = await loadAll();
    configs.removeWhere((config) => config.id == id);
    await _saveAll(configs);
  }

  /// Reset to default configurations
  Future<void> resetToDefaults() async {
    await _saveAll(ModelDefaults.getAll());
  }

  Future<void> _saveAll(List<ModelConfig> configs) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final json = configs.map((c) => c.toJson()).toList();
    final raw = const JsonEncoder.withIndent('  ').convert(json);
    await file.writeAsString(raw);
  }

  Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }
}
