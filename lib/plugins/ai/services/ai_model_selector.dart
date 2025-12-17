/// Auto-select AI model based on task type
///
/// Analyzes the user's prompt and selects the most appropriate model
/// considering: task complexity, required capabilities, and cost efficiency.
library;

/// Type of task detected from user prompt
enum TaskType {
  /// Simple question or chat
  simple,

  /// Code generation or analysis
  code,

  /// Image analysis or generation
  vision,

  /// Long document processing
  longContext,

  /// Complex reasoning or analysis
  reasoning,

  /// Creative writing
  creative,

  /// Translation
  translation,

  /// Math/calculation
  math,

  /// Unknown/general
  general,
}

/// Model capabilities definition
class ModelCapabilities {
  const ModelCapabilities({
    required this.id,
    required this.name,
    required this.provider,
    this.supportsVision = false,
    this.supportsCode = true,
    this.maxContextLength = 8192,
    this.costTier = CostTier.medium,
    this.qualityTier = QualityTier.medium,
    this.speedTier = SpeedTier.medium,
    this.specialties = const [],
  });

  final String id;
  final String name;
  final String provider;
  final bool supportsVision;
  final bool supportsCode;
  final int maxContextLength;
  final CostTier costTier;
  final QualityTier qualityTier;
  final SpeedTier speedTier;
  final List<TaskType> specialties;

  /// Calculate score for a task type (0-100)
  int scoreForTask(TaskType task) {
    int score = 50; // Base score

    // Quality bonus
    score += switch (qualityTier) {
      QualityTier.low => 0,
      QualityTier.medium => 10,
      QualityTier.high => 20,
      QualityTier.premium => 30,
    };

    // Specialty bonus
    if (specialties.contains(task)) {
      score += 25;
    }

    // Capability requirements
    switch (task) {
      case TaskType.vision:
        if (!supportsVision) return 0;
        score += 20;
        break;
      case TaskType.code:
        if (!supportsCode) score -= 20;
        if (specialties.contains(TaskType.code)) score += 15;
        break;
      case TaskType.longContext:
        if (maxContextLength >= 128000) {
          score += 30;
        } else if (maxContextLength >= 32000)
          score += 15;
        else if (maxContextLength < 16000)
          score -= 20;
        break;
      case TaskType.reasoning:
      case TaskType.math:
        if (qualityTier == QualityTier.premium) score += 20;
        break;
      case TaskType.simple:
        // Prefer fast, cheap models for simple tasks
        score += switch (speedTier) {
          SpeedTier.fast => 20,
          SpeedTier.medium => 10,
          SpeedTier.slow => -10,
        };
        score += switch (costTier) {
          CostTier.free => 25,
          CostTier.low => 15,
          CostTier.medium => 0,
          CostTier.high => -10,
        };
        break;
      default:
        break;
    }

    return score.clamp(0, 100);
  }
}

enum CostTier { free, low, medium, high }

enum QualityTier { low, medium, high, premium }

enum SpeedTier { slow, medium, fast }

/// Predefined model capabilities for known models
class KnownModels {
  KnownModels._();

  static const models = <ModelCapabilities>[
    // OpenAI models
    ModelCapabilities(
      id: 'gpt-4o',
      name: 'GPT-4o',
      provider: 'openai',
      supportsVision: true,
      maxContextLength: 128000,
      costTier: CostTier.high,
      qualityTier: QualityTier.premium,
      speedTier: SpeedTier.medium,
      specialties: [TaskType.vision, TaskType.reasoning, TaskType.code],
    ),
    ModelCapabilities(
      id: 'gpt-4o-mini',
      name: 'GPT-4o Mini',
      provider: 'openai',
      supportsVision: true,
      maxContextLength: 128000,
      costTier: CostTier.low,
      qualityTier: QualityTier.high,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple, TaskType.code],
    ),
    ModelCapabilities(
      id: 'gpt-3.5-turbo',
      name: 'GPT-3.5 Turbo',
      provider: 'openai',
      maxContextLength: 16385,
      costTier: CostTier.low,
      qualityTier: QualityTier.medium,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple],
    ),

    // Claude models
    ModelCapabilities(
      id: 'claude-3-5-sonnet-20241022',
      name: 'Claude 3.5 Sonnet',
      provider: 'claude',
      supportsVision: true,
      maxContextLength: 200000,
      costTier: CostTier.medium,
      qualityTier: QualityTier.premium,
      speedTier: SpeedTier.medium,
      specialties: [TaskType.code, TaskType.reasoning, TaskType.longContext],
    ),
    ModelCapabilities(
      id: 'claude-3-haiku-20240307',
      name: 'Claude 3 Haiku',
      provider: 'claude',
      supportsVision: true,
      maxContextLength: 200000,
      costTier: CostTier.low,
      qualityTier: QualityTier.high,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple, TaskType.code],
    ),

    // Gemini models
    ModelCapabilities(
      id: 'gemini-1.5-pro',
      name: 'Gemini 1.5 Pro',
      provider: 'gemini',
      supportsVision: true,
      maxContextLength: 2000000,
      costTier: CostTier.medium,
      qualityTier: QualityTier.premium,
      speedTier: SpeedTier.medium,
      specialties: [TaskType.longContext, TaskType.vision, TaskType.reasoning],
    ),
    ModelCapabilities(
      id: 'gemini-1.5-flash',
      name: 'Gemini 1.5 Flash',
      provider: 'gemini',
      supportsVision: true,
      maxContextLength: 1000000,
      costTier: CostTier.low,
      qualityTier: QualityTier.high,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple, TaskType.longContext],
    ),

    // Groq models (fast inference)
    ModelCapabilities(
      id: 'llama-3.1-70b-versatile',
      name: 'Llama 3.1 70B',
      provider: 'groq',
      maxContextLength: 131072,
      costTier: CostTier.low,
      qualityTier: QualityTier.high,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.code, TaskType.simple],
    ),
    ModelCapabilities(
      id: 'llama-3.1-8b-instant',
      name: 'Llama 3.1 8B',
      provider: 'groq',
      maxContextLength: 131072,
      costTier: CostTier.free,
      qualityTier: QualityTier.medium,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple],
    ),
    ModelCapabilities(
      id: 'mixtral-8x7b-32768',
      name: 'Mixtral 8x7B',
      provider: 'groq',
      maxContextLength: 32768,
      costTier: CostTier.free,
      qualityTier: QualityTier.medium,
      speedTier: SpeedTier.fast,
      specialties: [TaskType.simple, TaskType.code],
    ),

    // Local LM Studio (quality depends on loaded model)
    ModelCapabilities(
      id: 'lm-studio-local',
      name: 'LM Studio (Local)',
      provider: 'lm-studio',
      maxContextLength: 32768,
      costTier: CostTier.free,
      qualityTier: QualityTier.medium,
      speedTier: SpeedTier.medium,
      specialties: [TaskType.simple, TaskType.code],
    ),
  ];

  static ModelCapabilities? getModel(String id) {
    try {
      return models.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<ModelCapabilities> getModelsForProvider(String provider) {
    return models.where((m) => m.provider == provider).toList();
  }
}

/// AI Model Selector - automatically chooses the best model for a task
class AIModelSelector {
  AIModelSelector._();
  static final instance = AIModelSelector._();

  /// Available models (can be customized per user/session)
  List<ModelCapabilities> _availableModels = KnownModels.models;

  /// Enabled providers
  final Set<String> _enabledProviders = {
    'openai',
    'claude',
    'gemini',
    'groq',
    'lm-studio',
  };

  /// User preferences
  bool preferCheap = false;
  bool preferFast = false;
  bool preferQuality = true;

  /// Set available models
  void setAvailableModels(List<ModelCapabilities> models) {
    _availableModels = models;
  }

  /// Enable/disable a provider
  void setProviderEnabled(String provider, bool enabled) {
    if (enabled) {
      _enabledProviders.add(provider);
    } else {
      _enabledProviders.remove(provider);
    }
  }

  /// Analyze prompt and detect task type
  TaskType analyzeTask(String prompt, {bool hasImages = false}) {
    final lowerPrompt = prompt.toLowerCase();

    // Image-related
    if (hasImages ||
        lowerPrompt.contains('image') ||
        lowerPrompt.contains('picture') ||
        lowerPrompt.contains('photo') ||
        lowerPrompt.contains('screenshot') ||
        lowerPrompt.contains('diagram')) {
      return TaskType.vision;
    }

    // Code-related
    if (lowerPrompt.contains('code') ||
        lowerPrompt.contains('function') ||
        lowerPrompt.contains('class ') ||
        lowerPrompt.contains('implement') ||
        lowerPrompt.contains('debug') ||
        lowerPrompt.contains('error') ||
        lowerPrompt.contains('bug') ||
        lowerPrompt.contains('refactor') ||
        _containsCodePatterns(prompt)) {
      return TaskType.code;
    }

    // Math/calculation
    if (lowerPrompt.contains('calculate') ||
        lowerPrompt.contains('solve') ||
        lowerPrompt.contains('equation') ||
        lowerPrompt.contains('math') ||
        RegExp(r'\d+\s*[\+\-\*\/\^]\s*\d+').hasMatch(prompt)) {
      return TaskType.math;
    }

    // Translation
    if (lowerPrompt.contains('translate') ||
        lowerPrompt.contains('przetłumacz') ||
        lowerPrompt.contains('übersetze')) {
      return TaskType.translation;
    }

    // Long context
    if (prompt.length > 5000 ||
        lowerPrompt.contains('document') ||
        lowerPrompt.contains('article') ||
        lowerPrompt.contains('summarize') ||
        lowerPrompt.contains('analyze this')) {
      return TaskType.longContext;
    }

    // Reasoning/complex
    if (lowerPrompt.contains('explain why') ||
        lowerPrompt.contains('analyze') ||
        lowerPrompt.contains('compare') ||
        lowerPrompt.contains('reason') ||
        lowerPrompt.contains('think') ||
        lowerPrompt.contains('step by step')) {
      return TaskType.reasoning;
    }

    // Creative
    if (lowerPrompt.contains('write a story') ||
        lowerPrompt.contains('poem') ||
        lowerPrompt.contains('creative') ||
        lowerPrompt.contains('imagine')) {
      return TaskType.creative;
    }

    // Simple questions
    if (prompt.length < 100 ||
        lowerPrompt.contains('what is') ||
        lowerPrompt.contains('how to') ||
        lowerPrompt.contains('define') ||
        prompt.split(' ').length < 20) {
      return TaskType.simple;
    }

    return TaskType.general;
  }

  bool _containsCodePatterns(String prompt) {
    return RegExp(
      r'```|def |class |function |const |let |var |import |export ',
    ).hasMatch(prompt);
  }

  /// Select the best model for a prompt
  ModelSelection selectModel(
    String prompt, {
    bool hasImages = false,
    int? contextLength,
  }) {
    final taskType = analyzeTask(prompt, hasImages: hasImages);

    // Filter available models by enabled providers
    final candidates = _availableModels
        .where((m) => _enabledProviders.contains(m.provider))
        .toList();

    if (candidates.isEmpty) {
      // Fallback to first available
      return ModelSelection(
        model: _availableModels.first,
        taskType: taskType,
        confidence: 0.5,
        reason: 'No enabled providers, using fallback',
      );
    }

    // Score each model
    final scoredModels = candidates.map((model) {
      var score = model.scoreForTask(taskType).toDouble();

      // Apply user preferences
      if (preferCheap) {
        score += switch (model.costTier) {
          CostTier.free => 20,
          CostTier.low => 10,
          CostTier.medium => 0,
          CostTier.high => -15,
        };
      }

      if (preferFast) {
        score += switch (model.speedTier) {
          SpeedTier.fast => 15,
          SpeedTier.medium => 0,
          SpeedTier.slow => -10,
        };
      }

      if (preferQuality) {
        score += switch (model.qualityTier) {
          QualityTier.premium => 15,
          QualityTier.high => 10,
          QualityTier.medium => 0,
          QualityTier.low => -10,
        };
      }

      // Context length requirement
      if (contextLength != null && model.maxContextLength < contextLength) {
        score -= 50;
      }

      return (model: model, score: score);
    }).toList();

    // Sort by score
    scoredModels.sort((a, b) => b.score.compareTo(a.score));

    final best = scoredModels.first;
    final confidence = (best.score / 100).clamp(0.0, 1.0);

    return ModelSelection(
      model: best.model,
      taskType: taskType,
      confidence: confidence,
      reason: _generateReason(best.model, taskType),
      alternatives: scoredModels.skip(1).take(2).map((e) => e.model).toList(),
    );
  }

  String _generateReason(ModelCapabilities model, TaskType taskType) {
    final reasons = <String>[];

    if (model.specialties.contains(taskType)) {
      reasons.add('specialized for ${taskType.name}');
    }

    if (taskType == TaskType.vision && model.supportsVision) {
      reasons.add('supports image analysis');
    }

    reasons.add(switch (model.qualityTier) {
      QualityTier.premium => 'premium quality',
      QualityTier.high => 'high quality',
      QualityTier.medium => 'balanced',
      QualityTier.low => 'lightweight',
    });

    if (model.speedTier == SpeedTier.fast) {
      reasons.add('fast inference');
    }

    if (model.costTier == CostTier.free) {
      reasons.add('free');
    }

    return reasons.join(', ');
  }
}

/// Result of model selection
class ModelSelection {
  const ModelSelection({
    required this.model,
    required this.taskType,
    required this.confidence,
    required this.reason,
    this.alternatives = const [],
  });

  final ModelCapabilities model;
  final TaskType taskType;
  final double confidence;
  final String reason;
  final List<ModelCapabilities> alternatives;

  @override
  String toString() {
    return 'Selected ${model.name} (${model.provider}) for ${taskType.name} task. '
        'Confidence: ${(confidence * 100).toInt()}%. Reason: $reason';
  }
}
