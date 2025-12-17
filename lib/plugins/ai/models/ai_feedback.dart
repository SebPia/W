/// Rating for an AI response (1-10)
enum AIResponseQuality {
  terrible(1, 'Terrible'),
  veryBad(2, 'Very Bad'),
  bad(3, 'Bad'),
  belowAverage(4, 'Below Average'),
  average(5, 'Average'),
  aboveAverage(6, 'Above Average'),
  good(7, 'Good'),
  veryGood(8, 'Very Good'),
  excellent(9, 'Excellent'),
  perfect(10, 'Perfect');

  const AIResponseQuality(this.score, this.label);
  final int score;
  final String label;

  static AIResponseQuality fromScore(int score) {
    return AIResponseQuality.values.firstWhere(
      (q) => q.score == score,
      orElse: () => AIResponseQuality.average,
    );
  }
}

/// Feedback for a single AI response
class AIFeedback {
  const AIFeedback({
    required this.id,
    required this.timestamp,
    required this.userPrompt,
    required this.aiResponse,
    required this.provider,
    required this.model,
    this.rating,
    this.isFavorite = false,
    this.notes,
    this.tags = const [],
    this.projectContext,
  });

  /// Unique identifier
  final String id;

  /// When the response was generated
  final DateTime timestamp;

  /// The user's original prompt
  final String userPrompt;

  /// The AI's response
  final String aiResponse;

  /// AI provider used (e.g., 'lm-studio', 'claude', 'openai')
  final String provider;

  /// Model used (e.g., 'gpt-4o', 'claude-3-sonnet')
  final String model;

  /// User rating 1-10 (null if not rated)
  final int? rating;

  /// Whether this is marked as a favorite/perfect example
  final bool isFavorite;

  /// Optional notes about why this was good/bad
  final String? notes;

  /// Tags for categorization (e.g., 'code', 'explanation', 'bug-fix')
  final List<String> tags;

  /// Project context (if applicable)
  final String? projectContext;

  /// Get quality enum from rating
  AIResponseQuality? get quality =>
      rating != null ? AIResponseQuality.fromScore(rating!) : null;

  AIFeedback copyWith({
    String? id,
    DateTime? timestamp,
    String? userPrompt,
    String? aiResponse,
    String? provider,
    String? model,
    int? rating,
    bool? isFavorite,
    String? notes,
    List<String>? tags,
    String? projectContext,
  }) {
    return AIFeedback(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      userPrompt: userPrompt ?? this.userPrompt,
      aiResponse: aiResponse ?? this.aiResponse,
      provider: provider ?? this.provider,
      model: model ?? this.model,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      projectContext: projectContext ?? this.projectContext,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'userPrompt': userPrompt,
      'aiResponse': aiResponse,
      'provider': provider,
      'model': model,
      'rating': rating,
      'isFavorite': isFavorite,
      'notes': notes,
      'tags': tags,
      'projectContext': projectContext,
    };
  }

  factory AIFeedback.fromJson(Map<String, dynamic> json) {
    return AIFeedback(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      userPrompt: json['userPrompt'] as String,
      aiResponse: json['aiResponse'] as String,
      provider: json['provider'] as String,
      model: json['model'] as String,
      rating: json['rating'] as int?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      notes: json['notes'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      projectContext: json['projectContext'] as String?,
    );
  }

  @override
  String toString() {
    return 'AIFeedback(id: $id, rating: $rating, isFavorite: $isFavorite)';
  }
}

/// Collection of AI feedback with learning context
class AILearningContext {
  const AILearningContext({
    this.guidelines = const [],
    this.favoriteExamples = const [],
    this.preferredStyle,
    this.avoidPatterns = const [],
  });

  /// Custom guidelines the AI should follow
  final List<String> guidelines;

  /// Favorite/perfect examples for few-shot learning
  final List<AIFeedback> favoriteExamples;

  /// Preferred response style description
  final String? preferredStyle;

  /// Patterns or behaviors to avoid
  final List<String> avoidPatterns;

  /// Generate system prompt addition from learning context
  String generateContextPrompt() {
    final buffer = StringBuffer();

    if (guidelines.isNotEmpty) {
      buffer.writeln('\n## User Guidelines');
      for (final guideline in guidelines) {
        buffer.writeln('- $guideline');
      }
    }

    if (preferredStyle != null && preferredStyle!.isNotEmpty) {
      buffer.writeln('\n## Preferred Style');
      buffer.writeln(preferredStyle);
    }

    if (avoidPatterns.isNotEmpty) {
      buffer.writeln('\n## Avoid');
      for (final pattern in avoidPatterns) {
        buffer.writeln('- $pattern');
      }
    }

    if (favoriteExamples.isNotEmpty) {
      buffer.writeln('\n## Example Interactions (Highly Rated)');
      for (final example in favoriteExamples.take(3)) {
        buffer.writeln('\nUser: ${_truncate(example.userPrompt, 200)}');
        buffer.writeln('Assistant: ${_truncate(example.aiResponse, 500)}');
      }
    }

    return buffer.toString();
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  Map<String, dynamic> toJson() {
    return {
      'guidelines': guidelines,
      'favoriteExamples': favoriteExamples.map((e) => e.toJson()).toList(),
      'preferredStyle': preferredStyle,
      'avoidPatterns': avoidPatterns,
    };
  }

  factory AILearningContext.fromJson(Map<String, dynamic> json) {
    return AILearningContext(
      guidelines: (json['guidelines'] as List<dynamic>?)?.cast<String>() ?? [],
      favoriteExamples: (json['favoriteExamples'] as List<dynamic>?)
              ?.map((e) => AIFeedback.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      preferredStyle: json['preferredStyle'] as String?,
      avoidPatterns:
          (json['avoidPatterns'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
