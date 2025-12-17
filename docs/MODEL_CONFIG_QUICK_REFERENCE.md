# Model Configuration Quick Reference

## Quick Setup

### 1. Access Configurations in UI
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'lib/widgets/model_config_viewer.dart';

// Display configuration viewer
ModelConfigViewer(modelId: 'qwen-vl')
```

### 2. Programmatic Access
```dart
import 'lib/features/settings/models/model_config.dart';
import 'lib/features/settings/providers/model_config_providers.dart';

// In a ConsumerWidget
final configAsync = ref.watch(modelConfigByIdProvider('llama'));

configAsync.whenData((config) {
  print('Using model: ${config.name}');
  print('Context: ${config.inferenceConfig.contextSize}');
});
```

## Default Model Profiles

### LLaMA (Fast, Balanced)
- **When to use**: Most general purposes
- **Memory**: ~3.5 GB model + 384 MB KV
- **Speed**: Fast
- **Quality**: Excellent
- **Context**: 4096 tokens

```dart
ModelDefaults.llama
```

### Qwen-VL (Multimodal)
- **When to use**: Image understanding, vision tasks
- **Memory**: ~1 GB model + 384 MB KV
- **Speed**: Moderate
- **Quality**: Excellent for vision
- **Context**: 4096 tokens
- **Special**: Vision encoder (768x768 images)

```dart
ModelDefaults.qwenVl
```

### Mistral (High Quality)
- **When to use**: Long documents, extended context
- **Memory**: ~3.5 GB model + 128 MB KV
- **Speed**: Fast
- **Quality**: Excellent
- **Context**: 32,768 tokens!

```dart
ModelDefaults.mistral
```

## Common Adjustments

### Increase Output Quality
```dart
inferenceConfig: config.inferenceConfig.copyWith(
  temperature: 0.3,        // Lower = more focused
  topP: 0.9,              // More restrictive
  repeatPenalty: 1.2,     // Avoid repetition
)
```

### Faster Inference
```dart
inferenceConfig: config.inferenceConfig.copyWith(
  contextSize: 2048,      // Smaller context
  batchSize: 256,         // Smaller batches
  temperature: 0.8,       // Slightly lower
)
```

### Better for Code
```dart
inferenceConfig: config.inferenceConfig.copyWith(
  temperature: 0.2,       // Very focused
  topP: 0.95,
  maxTokens: 4096,        // Longer responses
)
```

### For Creativity
```dart
inferenceConfig: config.inferenceConfig.copyWith(
  temperature: 1.0,       // Balanced
  topP: 0.95,
  repeatPenalty: 1.0,     // Allow some repetition
)
```

## Memory Estimation

**Total Memory = Model Size + KV Cache**

| Model | Model | KV Cache | Total |
|-------|-------|----------|-------|
| LLaMA 7B | 3.5 GB | 384 MB | ~3.9 GB |
| Qwen-VL 30B | 1 GB | 384 MB | ~1.4 GB |
| Mistral 7B | 3.5 GB | 128 MB | ~3.6 GB |

## Performance Tips

### On GPU (Vulkan/CUDA)
- Increase batch size (512+)
- Keep flash attention enabled
- Use full context window

### On CPU Only
- Keep batch size smaller (128-256)
- Reduce context (2048-4096)
- Monitor temperature usage

### For Chat Applications
- Temperature: 0.7-0.8 (balanced)
- Top-P: 0.95 (mostly deterministic)
- Max tokens: 512-1024 per message

### For Analysis
- Temperature: 0.2-0.5 (consistent)
- Top-P: 0.9
- Max tokens: 2048+

## File Locations

- **Configs**: `~/.local/share/pmstack_flutter/model_configs.json`
- **Docs**: `pmstack_flutter/docs/MODEL_CONFIGURATION.md`
- **Classes**: `lib/features/settings/models/model_config.dart`
- **Providers**: `lib/features/settings/providers/model_config_providers.dart`
- **UI Widget**: `lib/widgets/model_config_viewer.dart`

## Examples

### Display Model Config in Settings
```dart
Consumer(
  builder: (context, ref, child) {
    return ModelConfigViewer(modelId: 'qwen-vl');
  },
)
```

### Switch Model Profiles
```dart
// Update to faster profile
await ref.read(modelConfigNotifierProvider.notifier)
    .updateInferenceConfig(
  'llama',
  ModelDefaults.llama.inferenceConfig.copyWith(
    contextSize: 2048,
    temperature: 0.8,
  ),
);
```

### Get All Available Models
```dart
final allConfigs = await ref.read(modelConfigRepositoryProvider)
    .loadAll();

for (final config in allConfigs) {
  print('${config.id}: ${config.name} (${config.parameters})');
}
```

## Default Values Summary

| Setting | LLaMA | Qwen-VL | Mistral |
|---------|-------|---------|---------|
| Context | 4096 | 4096 | 32768 |
| Batch | 512 | 512 | 512 |
| Temp | 0.7 | 0.7 | 0.7 |
| Top-P | 0.95 | 0.95 | 0.95 |
| Max Tokens | 2048 | 2048 | 2048 |
| Threads | 8 | 8 | 8 |

## Reset to Defaults
```dart
// Reset all model configs to factory defaults
await ref.read(modelConfigNotifierProvider.notifier)
    .resetToDefaults();
```

---

For detailed parameter explanations, see [MODEL_CONFIGURATION.md](MODEL_CONFIGURATION.md)
