/// Model inference configuration parameters
class ModelInferenceConfig {
  const ModelInferenceConfig({
    this.contextSize = 4096,
    this.batchSize = 512,
    this.ubatchSize = 512,
    this.flashAttention = true,
    this.kvUnified = false,
    this.freqBase = 5000000.0,
    this.freqScale = 1.0,
    this.nThreads = 8,
    this.maxTokens = 2048,
    this.temperature = 0.7,
    this.topP = 0.95,
    this.topK = 40,
    this.repeatPenalty = 1.1,
  });

  /// Context window size (n_ctx)
  final int contextSize;

  /// Batch size for processing (n_batch)
  final int batchSize;

  /// Micro-batch size (n_ubatch)
  final int ubatchSize;

  /// Enable flash attention for faster inference
  final bool flashAttention;

  /// Use unified KV cache
  final bool kvUnified;

  /// RoPE frequency base (freq_base)
  final double freqBase;

  /// RoPE frequency scale (freq_scale)
  final double freqScale;

  /// Number of CPU threads to use
  final int nThreads;

  /// Maximum tokens to generate per request
  final int maxTokens;

  /// Sampling temperature (0.0 - 2.0)
  final double temperature;

  /// Top-P (nucleus) sampling parameter
  final double topP;

  /// Top-K sampling parameter
  final int topK;

  /// Repeat penalty to avoid repetition
  final double repeatPenalty;

  ModelInferenceConfig copyWith({
    int? contextSize,
    int? batchSize,
    int? ubatchSize,
    bool? flashAttention,
    bool? kvUnified,
    double? freqBase,
    double? freqScale,
    int? nThreads,
    int? maxTokens,
    double? temperature,
    double? topP,
    int? topK,
    double? repeatPenalty,
  }) {
    return ModelInferenceConfig(
      contextSize: contextSize ?? this.contextSize,
      batchSize: batchSize ?? this.batchSize,
      ubatchSize: ubatchSize ?? this.ubatchSize,
      flashAttention: flashAttention ?? this.flashAttention,
      kvUnified: kvUnified ?? this.kvUnified,
      freqBase: freqBase ?? this.freqBase,
      freqScale: freqScale ?? this.freqScale,
      nThreads: nThreads ?? this.nThreads,
      maxTokens: maxTokens ?? this.maxTokens,
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      topK: topK ?? this.topK,
      repeatPenalty: repeatPenalty ?? this.repeatPenalty,
    );
  }

  Map<String, dynamic> toJson() => {
    'contextSize': contextSize,
    'batchSize': batchSize,
    'ubatchSize': ubatchSize,
    'flashAttention': flashAttention,
    'kvUnified': kvUnified,
    'freqBase': freqBase,
    'freqScale': freqScale,
    'nThreads': nThreads,
    'maxTokens': maxTokens,
    'temperature': temperature,
    'topP': topP,
    'topK': topK,
    'repeatPenalty': repeatPenalty,
  };

  static ModelInferenceConfig fromJson(Map<String, dynamic> json) {
    return ModelInferenceConfig(
      contextSize: json['contextSize'] as int? ?? 4096,
      batchSize: json['batchSize'] as int? ?? 512,
      ubatchSize: json['ubatchSize'] as int? ?? 512,
      flashAttention: json['flashAttention'] as bool? ?? true,
      kvUnified: json['kvUnified'] as bool? ?? false,
      freqBase: (json['freqBase'] as num?)?.toDouble() ?? 5000000.0,
      freqScale: (json['freqScale'] as num?)?.toDouble() ?? 1.0,
      nThreads: json['nThreads'] as int? ?? 8,
      maxTokens: json['maxTokens'] as int? ?? 2048,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
      topP: (json['topP'] as num?)?.toDouble() ?? 0.95,
      topK: json['topK'] as int? ?? 40,
      repeatPenalty: (json['repeatPenalty'] as num?)?.toDouble() ?? 1.1,
    );
  }
}

/// Vision model configuration parameters
class ModelVisionConfig {
  const ModelVisionConfig({
    this.imageSize = 768,
    this.patchSize = 16,
    this.hasLlavaProj = false,
    this.minImagePixels = 8192,
    this.maxImagePixels = 4194304,
    this.projectionDim = 2048,
    this.embedDim = 1152,
    this.nLayers = 27,
  });

  /// Input image size (height/width in pixels)
  final int imageSize;

  /// Patch size for vision encoder
  final int patchSize;

  /// Whether model has LLaVA projection
  final bool hasLlavaProj;

  /// Minimum image pixels
  final int minImagePixels;

  /// Maximum image pixels
  final int maxImagePixels;

  /// Projection output dimension
  final int projectionDim;

  /// Embedding dimension
  final int embedDim;

  /// Number of layers in vision encoder
  final int nLayers;

  ModelVisionConfig copyWith({
    int? imageSize,
    int? patchSize,
    bool? hasLlavaProj,
    int? minImagePixels,
    int? maxImagePixels,
    int? projectionDim,
    int? embedDim,
    int? nLayers,
  }) {
    return ModelVisionConfig(
      imageSize: imageSize ?? this.imageSize,
      patchSize: patchSize ?? this.patchSize,
      hasLlavaProj: hasLlavaProj ?? this.hasLlavaProj,
      minImagePixels: minImagePixels ?? this.minImagePixels,
      maxImagePixels: maxImagePixels ?? this.maxImagePixels,
      projectionDim: projectionDim ?? this.projectionDim,
      embedDim: embedDim ?? this.embedDim,
      nLayers: nLayers ?? this.nLayers,
    );
  }

  Map<String, dynamic> toJson() => {
    'imageSize': imageSize,
    'patchSize': patchSize,
    'hasLlavaProj': hasLlavaProj,
    'minImagePixels': minImagePixels,
    'maxImagePixels': maxImagePixels,
    'projectionDim': projectionDim,
    'embedDim': embedDim,
    'nLayers': nLayers,
  };

  static ModelVisionConfig fromJson(Map<String, dynamic> json) {
    return ModelVisionConfig(
      imageSize: json['imageSize'] as int? ?? 768,
      patchSize: json['patchSize'] as int? ?? 16,
      hasLlavaProj: json['hasLlavaProj'] as bool? ?? false,
      minImagePixels: json['minImagePixels'] as int? ?? 8192,
      maxImagePixels: json['maxImagePixels'] as int? ?? 4194304,
      projectionDim: json['projectionDim'] as int? ?? 2048,
      embedDim: json['embedDim'] as int? ?? 1152,
      nLayers: json['nLayers'] as int? ?? 27,
    );
  }
}

/// Complete model configuration
class ModelConfig {
  const ModelConfig({
    required this.id,
    required this.name,
    required this.description,
    this.modelSize,
    this.parameters = 'unknown',
    this.inferenceConfig = const ModelInferenceConfig(),
    this.visionConfig,
    this.isVisionModel = false,
    this.hasVisionEncoder = false,
    this.kvCacheSize = 0.0,
    this.tags = const [],
  });

  /// Unique model identifier
  final String id;

  /// Human-readable model name
  final String name;

  /// Model description
  final String description;

  /// Model size in MiB
  final double? modelSize;

  /// Number of parameters (e.g., "30B", "7B")
  final String parameters;

  /// Inference configuration
  final ModelInferenceConfig inferenceConfig;

  /// Vision configuration (if model has vision capabilities)
  final ModelVisionConfig? visionConfig;

  /// Whether this is a vision-language model
  final bool isVisionModel;

  /// Whether model includes vision encoder
  final bool hasVisionEncoder;

  /// KV cache size in MiB
  final double kvCacheSize;

  /// Model tags for categorization
  final List<String> tags;

  ModelConfig copyWith({
    String? id,
    String? name,
    String? description,
    double? modelSize,
    String? parameters,
    ModelInferenceConfig? inferenceConfig,
    ModelVisionConfig? visionConfig,
    bool? isVisionModel,
    bool? hasVisionEncoder,
    double? kvCacheSize,
    List<String>? tags,
  }) {
    return ModelConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      modelSize: modelSize ?? this.modelSize,
      parameters: parameters ?? this.parameters,
      inferenceConfig: inferenceConfig ?? this.inferenceConfig,
      visionConfig: visionConfig ?? this.visionConfig,
      isVisionModel: isVisionModel ?? this.isVisionModel,
      hasVisionEncoder: hasVisionEncoder ?? this.hasVisionEncoder,
      kvCacheSize: kvCacheSize ?? this.kvCacheSize,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'modelSize': modelSize,
    'parameters': parameters,
    'inferenceConfig': inferenceConfig.toJson(),
    'visionConfig': visionConfig?.toJson(),
    'isVisionModel': isVisionModel,
    'hasVisionEncoder': hasVisionEncoder,
    'kvCacheSize': kvCacheSize,
    'tags': tags,
  };

  static ModelConfig fromJson(Map<String, dynamic> json) {
    return ModelConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      modelSize: (json['modelSize'] as num?)?.toDouble(),
      parameters: json['parameters'] as String? ?? 'unknown',
      inferenceConfig: ModelInferenceConfig.fromJson(
        (json['inferenceConfig'] as Map<String, dynamic>?) ?? {},
      ),
      visionConfig: json['visionConfig'] != null
          ? ModelVisionConfig.fromJson(
              json['visionConfig'] as Map<String, dynamic>,
            )
          : null,
      isVisionModel: json['isVisionModel'] as bool? ?? false,
      hasVisionEncoder: json['hasVisionEncoder'] as bool? ?? false,
      kvCacheSize: (json['kvCacheSize'] as num?)?.toDouble() ?? 0.0,
      tags: List<String>.from(json['tags'] as List? ?? []),
    );
  }
}

/// Default model configurations
class ModelDefaults {
  /// LLaMA-based model defaults (7B-70B range)
  static const llama = ModelConfig(
    id: 'llama',
    name: 'LLaMA',
    description: 'Meta LLaMA models - open source language models',
    parameters: '7B-70B',
    modelSize: 3500.0,
    inferenceConfig: ModelInferenceConfig(
      contextSize: 4096,
      batchSize: 512,
      ubatchSize: 512,
      flashAttention: true,
      kvUnified: false,
      freqBase: 5000000.0,
      freqScale: 1.0,
      nThreads: 8,
      maxTokens: 2048,
      temperature: 0.7,
      topP: 0.95,
      topK: 40,
      repeatPenalty: 1.1,
    ),
    kvCacheSize: 384.0,
    tags: ['llm', 'text-generation', 'open-source'],
  );

  /// Qwen-VL (Vision Language) model defaults
  static const qwenVl = ModelConfig(
    id: 'qwen-vl',
    name: 'Qwen-VL',
    description: 'Qwen Vision Language model - multimodal understanding',
    parameters: '30B',
    modelSize: 1033.29,
    isVisionModel: true,
    hasVisionEncoder: true,
    inferenceConfig: ModelInferenceConfig(
      contextSize: 4096,
      batchSize: 512,
      ubatchSize: 512,
      flashAttention: true,
      kvUnified: false,
      freqBase: 5000000.0,
      freqScale: 1.0,
      nThreads: 8,
      maxTokens: 2048,
      temperature: 0.7,
      topP: 0.95,
      topK: 40,
      repeatPenalty: 1.1,
    ),
    visionConfig: ModelVisionConfig(
      imageSize: 768,
      patchSize: 16,
      hasLlavaProj: false,
      minImagePixels: 8192,
      maxImagePixels: 4194304,
      projectionDim: 2048,
      embedDim: 1152,
      nLayers: 27,
    ),
    kvCacheSize: 384.0,
    tags: ['vision-language', 'multimodal', 'image-understanding'],
  );

  /// Mistral 7B defaults
  static const mistral = ModelConfig(
    id: 'mistral',
    name: 'Mistral 7B',
    description: 'Mistral AI high-performance language model',
    parameters: '7B',
    modelSize: 3500.0,
    inferenceConfig: ModelInferenceConfig(
      contextSize: 32768,
      batchSize: 512,
      ubatchSize: 512,
      flashAttention: true,
      kvUnified: false,
      freqBase: 1000000.0,
      freqScale: 1.0,
      nThreads: 8,
      maxTokens: 2048,
      temperature: 0.7,
      topP: 0.95,
      topK: 40,
      repeatPenalty: 1.1,
    ),
    kvCacheSize: 128.0,
    tags: ['llm', 'text-generation', 'high-performance'],
  );

  /// Get all default configurations
  static List<ModelConfig> getAll() => [llama, qwenVl, mistral];

  /// Get configuration by ID
  static ModelConfig? getById(String id) {
    return getAll().cast<ModelConfig?>().firstWhere(
      (config) => config?.id == id,
      orElse: () => null,
    );
  }
}
