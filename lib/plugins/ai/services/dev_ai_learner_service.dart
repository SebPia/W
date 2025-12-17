import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/learning_prompt.dart';

/// Service for managing Dev AI Learner prompts
class DevAILearnerService {
  DevAILearnerService._();
  static final instance = DevAILearnerService._();

  static const _fileName = 'dev_ai_learner.json';

  final List<LearningPrompt> _prompts = [];
  bool _initialized = false;

  /// Get all prompts
  List<LearningPrompt> get allPrompts => List.unmodifiable(_prompts);

  /// Get active prompts (to include in AI context)
  List<LearningPrompt> get activePrompts =>
      _prompts.where((p) => p.isActive).toList()
        ..sort((a, b) => b.priority.compareTo(a.priority));

  /// Get prompts by category
  List<LearningPrompt> getByCategory(LearningCategory category) =>
      _prompts.where((p) => p.category == category).toList();

  /// Initialize the service
  Future<void> initialize() async {
    if (_initialized) return;
    await _load();
    _initialized = true;
  }

  /// Add a new learning prompt
  Future<LearningPrompt> addPrompt(LearningPrompt prompt) async {
    _prompts.insert(0, prompt);
    await _save();
    return prompt;
  }

  /// Add from template
  Future<LearningPrompt> addFromTemplate(LearningPromptTemplate template) async {
    return await addPrompt(template.toPrompt());
  }

  /// Update a prompt
  Future<LearningPrompt?> updatePrompt(String id, LearningPrompt updated) async {
    final index = _prompts.indexWhere((p) => p.id == id);
    if (index == -1) return null;

    _prompts[index] = updated;
    await _save();
    return updated;
  }

  /// Toggle prompt active state
  Future<void> toggleActive(String id) async {
    final index = _prompts.indexWhere((p) => p.id == id);
    if (index == -1) return;

    _prompts[index] = _prompts[index].copyWith(isActive: !_prompts[index].isActive);
    await _save();
  }

  /// Delete a prompt
  Future<void> deletePrompt(String id) async {
    _prompts.removeWhere((p) => p.id == id);
    await _save();
  }

  /// Reorder prompts (change priority)
  Future<void> setPriority(String id, int priority) async {
    final index = _prompts.indexWhere((p) => p.id == id);
    if (index == -1) return;

    _prompts[index] = _prompts[index].copyWith(priority: priority.clamp(1, 10));
    await _save();
  }

  /// Generate system prompt addition from active prompts
  String generateSystemPromptAddition() {
    final active = activePrompts;
    if (active.isEmpty) return '';

    final buffer = StringBuffer();
    buffer.writeln('\n## Developer Guidelines');
    buffer.writeln('The following are custom guidelines from the developer:');

    // Group by category
    final grouped = <LearningCategory, List<LearningPrompt>>{};
    for (final prompt in active) {
      grouped.putIfAbsent(prompt.category, () => []).add(prompt);
    }

    for (final entry in grouped.entries) {
      buffer.writeln('\n### ${entry.key.label}');
      for (final prompt in entry.value) {
        buffer.writeln(prompt.toPromptText());
      }
    }

    return buffer.toString();
  }

  /// Export all prompts to JSON
  Future<String> exportToJson() async {
    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'prompts': _prompts.map((p) => p.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Import prompts from JSON
  Future<int> importFromJson(String json, {bool replace = false}) async {
    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      final items = data['prompts'] as List<dynamic>?;
      if (items == null) return 0;

      final imported = items
          .map((e) => LearningPrompt.fromJson(e as Map<String, dynamic>))
          .toList();

      if (replace) {
        _prompts.clear();
        _prompts.addAll(imported);
      } else {
        // Merge - skip duplicates by title
        final existingTitles = _prompts.map((p) => p.title).toSet();
        for (final prompt in imported) {
          if (!existingTitles.contains(prompt.title)) {
            _prompts.add(prompt);
          }
        }
      }

      await _save();
      return imported.length;
    } catch (e) {
      return 0;
    }
  }

  /// Get statistics
  Map<String, dynamic> getStatistics() {
    final byCategory = <String, int>{};
    for (final prompt in _prompts) {
      byCategory[prompt.category.label] =
          (byCategory[prompt.category.label] ?? 0) + 1;
    }

    return {
      'total': _prompts.length,
      'active': activePrompts.length,
      'inactive': _prompts.length - activePrompts.length,
      'byCategory': byCategory,
    };
  }

  // ============================================
  // PRIVATE METHODS
  // ============================================

  Future<File> get _file async {
    final dir = await getApplicationSupportDirectory();
    final aiDir = Directory('${dir.path}/ai');
    if (!await aiDir.exists()) {
      await aiDir.create(recursive: true);
    }
    return File('${aiDir.path}/$_fileName');
  }

  Future<void> _load() async {
    try {
      final file = await _file;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        final items = data['prompts'] as List<dynamic>?;
        if (items != null) {
          _prompts.clear();
          _prompts.addAll(
            items.map((e) => LearningPrompt.fromJson(e as Map<String, dynamic>)),
          );
        }
      }
    } catch (e) {
      // Start fresh on error
    }
  }

  Future<void> _save() async {
    try {
      final file = await _file;
      final data = {
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'prompts': _prompts.map((p) => p.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (e) {
      // Ignore errors
    }
  }
}
