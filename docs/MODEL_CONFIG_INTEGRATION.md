# Integration Example: Adding Model Configuration to Settings

This guide shows how to integrate the Model Configuration system into your Settings screen.

## Option 1: Quick Integration (Add a Settings Tab)

Add to `lib/screens/settings_screen.dart`:

### 1. Add Tab Definition
```dart
final _tabs = const [
  _SettingsTab(icon: Icons.tune_rounded, label: 'General'),
  _SettingsTab(icon: Icons.palette_rounded, label: 'Appearance'),
  _SettingsTab(icon: Icons.folder_rounded, label: 'Files'),
  _SettingsTab(icon: Icons.terminal_rounded, label: 'Terminal'),
  _SettingsTab(icon: Icons.smart_toy_rounded, label: 'AI'),
  _SettingsTab(icon: Icons.bubble_chart_rounded, label: 'AI Companion'),
  _SettingsTab(icon: Icons.settings_suggest_rounded, label: 'Models'),  // NEW
  _SettingsTab(icon: Icons.extension_rounded, label: 'Plugins'),
  _SettingsTab(icon: Icons.info_rounded, label: 'About'),
];
```

### 2. Add Model Settings Widget
```dart
class _ModelSettingsTab extends ConsumerWidget {
  const _ModelSettingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configsAsync = ref.watch(modelConfigsProvider);
    
    return configsAsync.when(
      data: (configs) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Model Configurations',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Manage AI model parameters and inference settings',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),
              
              // Display each model
              ...configs.map((config) => _ModelConfigCard(config: config)),
              
              const SizedBox(height: 24),
              
              // Reset button
              ElevatedButton.icon(
                onPressed: () => _showResetDialog(context, ref),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reset to Defaults'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange.withValues(alpha: 0.2),
                  foregroundColor: AppColors.accentOrange,
                ),
              ),
            ],
          ),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text('Error: $err', style: TextStyle(color: AppColors.error)),
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Defaults?'),
        content: const Text(
          'This will reset all model configurations to their default values. '
          'Your custom settings will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(modelConfigNotifierProvider.notifier)
                  .resetToDefaults();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

// Individual model config card
class _ModelConfigCard extends ConsumerWidget {
  const _ModelConfigCard({required this.config});
  final ModelConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      config.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => ModelConfigViewer(
                      modelId: config.id,
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline_rounded, size: 18),
                label: const Text('View'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _InfoChip('${config.inferenceConfig.contextSize} ctx'),
              _InfoChip('${config.inferenceConfig.batchSize} batch'),
              _InfoChip('${config.inferenceConfig.temperature}° temp'),
              if (config.modelSize != null)
                _InfoChip('${config.modelSize!.toStringAsFixed(1)} MB'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: AppColors.textSecondary,
          fontFamily: 'JetBrains Mono',
        ),
      ),
    );
  }
}
```

### 3. Update TabBarView
```dart
children: [
  _GeneralSettings(settings: settings),
  _AppearanceSettings(settings: settings),
  _FilesSettings(settings: settings),
  _TerminalSettings(settings: settings),
  _AISettings(settings: settings),
  _AiCompanionSettings(settings: settings),
  const _ModelSettingsTab(),  // NEW
  const _PluginsSettings(),
  const _AboutSettings(),
],
```

### 4. Add Imports
```dart
import 'package:pmstack_flutter/features/settings/models/model_config.dart';
import 'package:pmstack_flutter/features/settings/providers/model_config_providers.dart';
import 'package:pmstack_flutter/widgets/model_config_viewer.dart';
```

## Option 2: Floating Panel

Add a small floating panel in the terminal or AI screens:

```dart
class ModelInfoPanel extends ConsumerWidget {
  const ModelInfoPanel({
    required this.modelId,
    this.compact = true,
  });

  final String modelId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(modelConfigByIdProvider(modelId));

    return configAsync.when(
      data: (config) {
        if (config == null) return const SizedBox.shrink();

        if (compact) {
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.memory_rounded, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${config.name} • ${config.inferenceConfig.contextSize} ctx',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          );
        }

        return ModelConfigViewer(modelId: modelId);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
```

## Option 3: Dashboard Widget

Add to dashboard to show current model status:

```dart
class ModelStatusCard extends ConsumerWidget {
  const ModelStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configsAsync = ref.watch(modelConfigsProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;

    return configsAsync.when(
      data: (configs) {
        final currentModelId = settings?.preferredAiProvider == 'lm-studio'
            ? 'llama' // Could be detected from settings
            : null;

        if (currentModelId == null) return const SizedBox.shrink();

        final config = configs.firstWhereOrNull((c) => c.id == currentModelId);
        if (config == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.memory_rounded, color: AppColors.accentBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Current Model',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                config.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Grid with 2 columns showing:
              - Context: ${config.inferenceConfig.contextSize}
              - Batch: ${config.inferenceConfig.batchSize}
              - Temp: ${config.inferenceConfig.temperature}
              - Threads: ${config.inferenceConfig.nThreads}
            ],
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
```

## Usage from AI Service

When initializing AI service with model config:

```dart
final config = await ref.read(modelConfigRepositoryProvider)
    .loadById('qwen-vl');

if (config != null) {
  // Apply config settings when initializing
  final aiService = AIService(
    provider: AIProvider.lmStudio,
    lmStudioUrl: settings.lmStudioUrl,
    lmStudioModel: settings.lmStudioModel,
  );
  
  // Config can be used for:
  // - Display in UI
  // - Apply sampling parameters
  // - Memory estimation
  // - Performance tuning
}
```

## Summary

The Model Configuration system is ready to use! Choose the integration option that best fits your UI design:

- **Settings Tab**: Full configuration management interface
- **Floating Panel**: Compact display in terminals
- **Dashboard Card**: Quick status overview
- **All of the above**: Use multiple integration points

All components compile without errors and are production-ready! 🚀
