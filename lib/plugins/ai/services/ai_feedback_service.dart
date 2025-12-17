import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/ai_feedback.dart';

/// Service for managing AI response feedback and learning
class AIFeedbackService {
  AIFeedbackService._();
  static final instance = AIFeedbackService._();

  static const _feedbackFileName = 'ai_feedback.json';
  static const _learningFileName = 'ai_learning.json';
  static const _maxStoredFeedback = 1000;

  final List<AIFeedback> _feedbackList = [];
  AILearningContext _learningContext = const AILearningContext();
  bool _initialized = false;

  /// Initialize the service
  Future<void> initialize() async {
    if (_initialized) return;
    await _loadFeedback();
    await _loadLearningContext();
    _initialized = true;
  }

  /// Get all feedback
  List<AIFeedback> get allFeedback => List.unmodifiable(_feedbackList);

  /// Get feedback sorted by rating (highest first)
  List<AIFeedback> get topRatedFeedback {
    final rated = _feedbackList.where((f) => f.rating != null).toList();
    rated.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return rated;
  }

  /// Get favorite/perfect examples
  List<AIFeedback> get favorites =>
      _feedbackList.where((f) => f.isFavorite).toList();

  /// Get learning context
  AILearningContext get learningContext => _learningContext;

  /// Record feedback for an AI response
  Future<AIFeedback> recordFeedback({
    required String userPrompt,
    required String aiResponse,
    required String provider,
    required String model,
    int? rating,
    bool isFavorite = false,
    String? notes,
    List<String> tags = const [],
    String? projectContext,
  }) async {
    final feedback = AIFeedback(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      userPrompt: userPrompt,
      aiResponse: aiResponse,
      provider: provider,
      model: model,
      rating: rating,
      isFavorite: isFavorite,
      notes: notes,
      tags: tags,
      projectContext: projectContext,
    );

    _feedbackList.insert(0, feedback);

    // Keep only the most recent feedback
    if (_feedbackList.length > _maxStoredFeedback) {
      // Remove oldest non-favorite feedback
      final toRemove = _feedbackList
          .where((f) => !f.isFavorite)
          .skip(_maxStoredFeedback - 100)
          .toList();
      for (final item in toRemove) {
        _feedbackList.remove(item);
      }
    }

    // If marked as favorite, update learning context
    if (isFavorite) {
      await _updateLearningFromFavorite(feedback);
    }

    await _saveFeedback();
    return feedback;
  }

  /// Update existing feedback (e.g., add rating later)
  Future<AIFeedback?> updateFeedback(
    String id, {
    int? rating,
    bool? isFavorite,
    String? notes,
    List<String>? tags,
  }) async {
    final index = _feedbackList.indexWhere((f) => f.id == id);
    if (index == -1) return null;

    final updated = _feedbackList[index].copyWith(
      rating: rating,
      isFavorite: isFavorite,
      notes: notes,
      tags: tags,
    );

    _feedbackList[index] = updated;

    // If newly marked as favorite, update learning
    if (isFavorite == true && !_feedbackList[index].isFavorite) {
      await _updateLearningFromFavorite(updated);
    }

    await _saveFeedback();
    return updated;
  }

  /// Rate a response by ID
  Future<void> rateResponse(String id, int rating) async {
    await updateFeedback(id, rating: rating);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String id) async {
    final feedback = _feedbackList.firstWhere(
      (f) => f.id == id,
      orElse: () => throw Exception('Feedback not found'),
    );
    await updateFeedback(id, isFavorite: !feedback.isFavorite);
  }

  /// Add a custom guideline
  Future<void> addGuideline(String guideline) async {
    final guidelines = [..._learningContext.guidelines, guideline];
    _learningContext = AILearningContext(
      guidelines: guidelines,
      favoriteExamples: _learningContext.favoriteExamples,
      preferredStyle: _learningContext.preferredStyle,
      avoidPatterns: _learningContext.avoidPatterns,
    );
    await _saveLearningContext();
  }

  /// Remove a guideline
  Future<void> removeGuideline(int index) async {
    final guidelines = [..._learningContext.guidelines];
    if (index >= 0 && index < guidelines.length) {
      guidelines.removeAt(index);
      _learningContext = AILearningContext(
        guidelines: guidelines,
        favoriteExamples: _learningContext.favoriteExamples,
        preferredStyle: _learningContext.preferredStyle,
        avoidPatterns: _learningContext.avoidPatterns,
      );
      await _saveLearningContext();
    }
  }

  /// Update preferred style
  Future<void> setPreferredStyle(String? style) async {
    _learningContext = AILearningContext(
      guidelines: _learningContext.guidelines,
      favoriteExamples: _learningContext.favoriteExamples,
      preferredStyle: style,
      avoidPatterns: _learningContext.avoidPatterns,
    );
    await _saveLearningContext();
  }

  /// Add pattern to avoid
  Future<void> addAvoidPattern(String pattern) async {
    final patterns = [..._learningContext.avoidPatterns, pattern];
    _learningContext = AILearningContext(
      guidelines: _learningContext.guidelines,
      favoriteExamples: _learningContext.favoriteExamples,
      preferredStyle: _learningContext.preferredStyle,
      avoidPatterns: patterns,
    );
    await _saveLearningContext();
  }

  /// Generate enhanced system prompt with learning context
  String generateEnhancedSystemPrompt(String basePrompt) {
    final contextAddition = _learningContext.generateContextPrompt();
    if (contextAddition.isEmpty) return basePrompt;

    return '''$basePrompt

## Learning from User Feedback
The following guidelines and examples reflect user preferences based on highly-rated interactions:
$contextAddition''';
  }

  /// Get statistics about feedback
  Map<String, dynamic> getStatistics() {
    final rated = _feedbackList.where((f) => f.rating != null);
    final avgRating = rated.isEmpty
        ? 0.0
        : rated.map((f) => f.rating!).reduce((a, b) => a + b) / rated.length;

    final byProvider = <String, int>{};
    final byModel = <String, int>{};
    final byTag = <String, int>{};

    for (final f in _feedbackList) {
      byProvider[f.provider] = (byProvider[f.provider] ?? 0) + 1;
      byModel[f.model] = (byModel[f.model] ?? 0) + 1;
      for (final tag in f.tags) {
        byTag[tag] = (byTag[tag] ?? 0) + 1;
      }
    }

    return {
      'totalFeedback': _feedbackList.length,
      'ratedCount': rated.length,
      'favoriteCount': favorites.length,
      'averageRating': avgRating,
      'byProvider': byProvider,
      'byModel': byModel,
      'byTag': byTag,
      'guidelinesCount': _learningContext.guidelines.length,
    };
  }

  /// Search feedback by query
  List<AIFeedback> searchFeedback(String query) {
    final lowerQuery = query.toLowerCase();
    return _feedbackList.where((f) {
      return f.userPrompt.toLowerCase().contains(lowerQuery) ||
          f.aiResponse.toLowerCase().contains(lowerQuery) ||
          f.tags.any((t) => t.toLowerCase().contains(lowerQuery)) ||
          (f.notes?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Delete feedback by ID
  Future<void> deleteFeedback(String id) async {
    _feedbackList.removeWhere((f) => f.id == id);
    await _saveFeedback();
  }

  /// Clear all feedback (keep learning context)
  Future<void> clearAllFeedback() async {
    _feedbackList.clear();
    await _saveFeedback();
  }

  // ============================================
  // PRIVATE METHODS
  // ============================================

  Future<void> _updateLearningFromFavorite(AIFeedback feedback) async {
    // Add to favorite examples (keep max 10)
    final examples = [..._learningContext.favoriteExamples, feedback];
    if (examples.length > 10) {
      examples.removeAt(0);
    }

    _learningContext = AILearningContext(
      guidelines: _learningContext.guidelines,
      favoriteExamples: examples,
      preferredStyle: _learningContext.preferredStyle,
      avoidPatterns: _learningContext.avoidPatterns,
    );
    await _saveLearningContext();
  }

  Future<File> get _feedbackFile async {
    final dir = await getApplicationSupportDirectory();
    final aiDir = Directory('${dir.path}/ai');
    if (!await aiDir.exists()) {
      await aiDir.create(recursive: true);
    }
    return File('${aiDir.path}/$_feedbackFileName');
  }

  Future<File> get _learningFile async {
    final dir = await getApplicationSupportDirectory();
    final aiDir = Directory('${dir.path}/ai');
    if (!await aiDir.exists()) {
      await aiDir.create(recursive: true);
    }
    return File('${aiDir.path}/$_learningFileName');
  }

  Future<void> _loadFeedback() async {
    try {
      final file = await _feedbackFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        final items = data['feedback'] as List<dynamic>?;
        if (items != null) {
          _feedbackList.clear();
          _feedbackList.addAll(
            items.map((e) => AIFeedback.fromJson(e as Map<String, dynamic>)),
          );
        }
      }
    } catch (e) {
      // Ignore errors, start fresh
    }
  }

  Future<void> _saveFeedback() async {
    try {
      final file = await _feedbackFile;
      final data = {
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'feedback': _feedbackList.map((f) => f.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> _loadLearningContext() async {
    try {
      final file = await _learningFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        _learningContext = AILearningContext.fromJson(data);
      }
    } catch (e) {
      // Ignore errors, use default
    }
  }

  Future<void> _saveLearningContext() async {
    try {
      final file = await _learningFile;
      await file.writeAsString(jsonEncode(_learningContext.toJson()));
    } catch (e) {
      // Ignore errors
    }
  }
}
