# Model Configuration System

## Overview

The model configuration system provides centralized management of AI model parameters and settings extracted from your LM Studio logs and model specifications.

## Features

- **Default Configurations**: Pre-configured defaults for common models (LLaMA, Qwen-VL, Mistral)
- **Persistence**: Save and load configurations from local storage
- **Customization**: Modify inference and vision parameters per-model
- **Version Control**: Track model configuration changes

## Model Configurations Included

### 1. LLaMA (7B-70B)

**Default Settings:**
```
Context Size: 4096 tokens
Batch Size: 512 sequences
Micro-batch: 512 tokens
Flash Attention: ✓ Enabled
RoPE Freq Base: 5,000,000
Threads: 8 CPU cores
Max Tokens: 2048 per request
Temperature: 0.7
Top-P: 0.95
Top-K: 40
Repeat Penalty: 1.1
KV Cache: 384 MiB
```

**Use Cases:**
- General text generation
- Instruction following
- Code generation (with specialized versions)
- Multi-turn conversations

### 2. Qwen-VL (30B - Vision Language)

**Default Settings:**
```
Context Size: 4096 tokens
Batch Size: 512 sequences
Flash Attention: ✓ Enabled
RoPE Freq Base: 5,000,000
Threads: 8 CPU cores
Temperature: 0.7
Top-P: 0.95
KV Cache: 384 MiB

Vision Encoder:
- Image Size: 768x768 pixels
- Patch Size: 16 pixels
- Vision Layers: 27
- Projection Dim: 2048
- Min Image Pixels: 8192
- Max Image Pixels: 4,194,304
- Embed Dim: 1152
```

**Use Cases:**
- Image understanding
- Visual question answering
- Image captioning
- Multi-modal analysis

### 3. Mistral (7B)

**Default Settings:**
```
Context Size: 32768 tokens (8x longer than LLaMA!)
Batch Size: 512 sequences
Flash Attention: ✓ Enabled
RoPE Freq Base: 1,000,000
Threads: 8 CPU cores
Temperature: 0.7
KV Cache: 128 MiB
```

**Use Cases:**
- Long document processing
- Extended context understanding
- High-performance inference

## Usage Examples

### In Dart Code

#### Load all configurations
```dart
final repo = ModelConfigRepository();
final configs = await repo.loadAll();
```

#### Load specific model
```dart
final config = await repo.loadById('qwen-vl');
print('${config.name}: ${config.parameters}');
print('Context: ${config.inferenceConfig.contextSize}');
```

#### Update inference settings
```dart
final updated = config.copyWith(
  inferenceConfig: config.inferenceConfig.copyWith(
    contextSize: 8192,
    temperature: 0.5,
  ),
);
await repo.save(updated);
```

#### In Riverpod
```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final configsAsync = ref.watch(modelConfigsProvider);
  
  return configsAsync.when(
    data: (configs) => ModelConfigViewer(modelId: 'qwen-vl'),
    loading: () => const CircularProgressIndicator(),
    error: (err, _) => Text('Error: $err'),
  );
}
```

### Updating Model Configurations

```dart
// Update inference config for a model
await ref.read(modelConfigNotifierProvider.notifier)
    .updateInferenceConfig(
  'llama',
  ModelInferenceConfig(
    contextSize: 8192,
    batchSize: 256,
    temperature: 0.9,
  ),
);

// Update vision config for vision models
await ref.read(modelConfigNotifierProvider.notifier)
    .updateVisionConfig(
  'qwen-vl',
  ModelVisionConfig(
    imageSize: 1024,
    patchSize: 16,
  ),
);
```

## Parameter Explanation

### Inference Parameters

| Parameter | Range | Description |
|-----------|-------|-------------|
| `contextSize` | 512-262144 | Maximum tokens the model can process at once |
| `batchSize` | 1-2048 | Number of sequences to process together |
| `ubatchSize` | 1-512 | Micro-batch size for GPU computation |
| `temperature` | 0.0-2.0 | Randomness in output (0=deterministic, 1.0=balanced, 2.0=very random) |
| `topP` | 0.0-1.0 | Nucleus sampling (0.95 = keep 95% of probability mass) |
| `topK` | 1-100+ | Keep top-K most likely tokens |
| `repeatPenalty` | 1.0-2.0 | Penalty to avoid repeating same tokens |
| `maxTokens` | 1-8192 | Maximum tokens to generate per request |

### Vision Parameters

| Parameter | Description |
|-----------|-------------|
| `imageSize` | Input image resolution (768=768x768 pixels) |
| `patchSize` | Size of image patches for vision encoder |
| `projectionDim` | Output dimension of vision projection |
| `minImagePixels` | Minimum acceptable image resolution |
| `maxImagePixels` | Maximum acceptable image resolution |

## Storage

Configurations are stored in:
```
~/.local/share/pmstack_flutter/model_configs.json
```

Example file structure:
```json
[
  {
    "id": "llama",
    "name": "LLaMA",
    "description": "Meta LLaMA models...",
    "parameters": "7B-70B",
    "modelSize": 3500.0,
    "inferenceConfig": {
      "contextSize": 4096,
      "batchSize": 512,
      ...
    },
    "tags": ["llm", "text-generation"]
  },
  ...
]
```

## Performance Tips

### For GPU-Heavy Workloads
- Increase `batchSize` and `ubatchSize` (requires more VRAM)
- Enable `flashAttention` for faster computation
- Reduce `contextSize` if running out of memory

### For Balanced Performance
- Use defaults (LLaMA: 4096 context, 512 batch)
- Temperature: 0.7-0.8
- Top-P: 0.9-0.95

### For Quality Output
- Lower temperature (0.3-0.5)
- Higher repeat penalty (1.2-1.5)
- Increase maxTokens for detailed responses

### For Speed
- Reduce context size
- Decrease batch size
- Lower temperature
- Use smaller models (7B vs 70B)

## Extending with Custom Models

Create your own configuration:

```dart
final customConfig = ModelConfig(
  id: 'custom-model',
  name: 'My Custom Model',
  description: 'Custom GGUF model',
  parameters: '13B',
  inferenceConfig: ModelInferenceConfig(
    contextSize: 2048,
    batchSize: 256,
    temperature: 0.8,
  ),
  tags: ['custom', 'local'],
);

await repo.save(customConfig);
```

## Resetting to Defaults

```dart
final repo = ModelConfigRepository();
await repo.resetToDefaults();
```

This will restore all configurations to their default values.

## Debugging

Enable logging to see loaded configurations:

```dart
final configs = await repo.loadAll();
for (final config in configs) {
  print('${config.id}: ${config.name}');
  print('  Context: ${config.inferenceConfig.contextSize}');
  print('  Batch: ${config.inferenceConfig.batchSize}');
}
```

## References

- [LLaMA Model Parameters](https://github.com/meta-llama/llama)
- [Qwen-VL Documentation](https://github.com/QwenLM/Qwen-VL)
- [Mistral AI Models](https://mistral.ai/)
- [llama.cpp Parameters](https://github.com/ggerganov/llama.cpp)
