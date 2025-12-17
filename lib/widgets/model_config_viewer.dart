import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/colors.dart';
import '../../features/settings/models/model_config.dart';
import '../../features/settings/providers/model_config_providers.dart';

/// Widget to display and edit model configuration
class ModelConfigViewer extends ConsumerStatefulWidget {
  const ModelConfigViewer({
    super.key,
    required this.modelId,
    this.onConfigChanged,
  });

  final String modelId;
  final Function(ModelConfig)? onConfigChanged;

  @override
  ConsumerState<ModelConfigViewer> createState() => _ModelConfigViewerState();
}

class _ModelConfigViewerState extends ConsumerState<ModelConfigViewer> {
  late TextEditingController _contextSizeController;
  late TextEditingController _batchSizeController;
  late TextEditingController _temperatureController;
  late TextEditingController _topPController;

  @override
  void initState() {
    super.initState();
    _contextSizeController = TextEditingController();
    _batchSizeController = TextEditingController();
    _temperatureController = TextEditingController();
    _topPController = TextEditingController();
  }

  @override
  void dispose() {
    _contextSizeController.dispose();
    _batchSizeController.dispose();
    _temperatureController.dispose();
    _topPController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(modelConfigByIdProvider(widget.modelId));

    return configAsync.when(
      data: (config) {
        if (config == null) {
          return Center(
            child: Text(
              'Model configuration not found',
              style: TextStyle(color: AppColors.error),
            ),
          );
        }

        // Update controllers when config changes
        _contextSizeController.text = config.inferenceConfig.contextSize
            .toString();
        _batchSizeController.text = config.inferenceConfig.batchSize.toString();
        _temperatureController.text = config.inferenceConfig.temperature
            .toStringAsFixed(2);
        _topPController.text = config.inferenceConfig.topP.toStringAsFixed(2);

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Model header
                _buildModelHeader(config),
                const SizedBox(height: 24),

                // Inference settings
                _buildInferenceSection(config),
                const SizedBox(height: 24),

                // Vision settings (if applicable)
                if (config.hasVisionEncoder && config.visionConfig != null) ...[
                  _buildVisionSection(config),
                  const SizedBox(height: 24),
                ],

                // Tags
                if (config.tags.isNotEmpty) ...[_buildTagsSection(config)],
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text(
          'Error loading config: $err',
          style: TextStyle(color: AppColors.error),
        ),
      ),
    );
  }

  Widget _buildModelHeader(ModelConfig config) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              config.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                config.parameters,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          config.description,
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        if (config.modelSize != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.storage_rounded, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                'Size: ${config.modelSize!.toStringAsFixed(1)} MiB | KV Cache: ${config.kvCacheSize.toStringAsFixed(1)} MiB',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildInferenceSection(ModelConfig config) {
    final inference = config.inferenceConfig;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inference Settings',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              _buildConfigRow(
                'Context Size',
                inference.contextSize.toString(),
                'tokens',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Batch Size',
                inference.batchSize.toString(),
                'sequences',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Micro-batch Size',
                inference.ubatchSize.toString(),
                'tokens',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Flash Attention',
                inference.flashAttention ? 'Enabled' : 'Disabled',
                '',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'RoPE Freq Base',
                inference.freqBase.toStringAsFixed(0),
                '',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Threads',
                inference.nThreads.toString(),
                'CPU cores',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Max Tokens',
                inference.maxTokens.toString(),
                'per request',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Temperature',
                inference.temperature.toStringAsFixed(2),
                '',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Top-P (Nucleus)',
                inference.topP.toStringAsFixed(2),
                '',
              ),
              const Divider(height: 24),
              _buildConfigRow('Top-K', inference.topK.toString(), ''),
              const Divider(height: 24),
              _buildConfigRow(
                'Repeat Penalty',
                inference.repeatPenalty.toStringAsFixed(2),
                '',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisionSection(ModelConfig config) {
    final vision = config.visionConfig!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vision Encoder Settings',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              _buildConfigRow(
                'Image Size',
                '${vision.imageSize}x${vision.imageSize}',
                'pixels',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Patch Size',
                vision.patchSize.toString(),
                'pixels',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Projection Dim',
                vision.projectionDim.toString(),
                'dimensions',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Embed Dim',
                vision.embedDim.toString(),
                'dimensions',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Vision Layers',
                vision.nLayers.toString(),
                'layers',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Min Image Pixels',
                '${(vision.minImagePixels / 1024).toStringAsFixed(1)}K',
                'pixels',
              ),
              const Divider(height: 24),
              _buildConfigRow(
                'Max Image Pixels',
                '${(vision.maxImagePixels / 1024 / 1024).toStringAsFixed(1)}M',
                'pixels',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection(ModelConfig config) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: config.tags
              .map(
                (tag) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.accentPurple,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildConfigRow(String label, String value, String unit) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              if (unit.isNotEmpty)
                Text(
                  unit,
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.accentBlue,
              fontFamily: 'JetBrains Mono',
            ),
          ),
        ),
      ],
    );
  }
}
