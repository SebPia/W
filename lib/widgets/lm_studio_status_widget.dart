import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cli/services/lm_studio_manager.dart';
import '../theme/colors.dart';

/// Provider for LM Studio server status
final lmStudioStatusProvider = StateNotifierProvider<LMStudioStatusNotifier, LMStudioStatus>((ref) {
  return LMStudioStatusNotifier();
});

/// LM Studio connection status
enum LMStudioConnectionStatus {
  unknown,
  checking,
  connected,
  disconnected,
}

/// LM Studio status model
class LMStudioStatus {
  const LMStudioStatus({
    this.connectionStatus = LMStudioConnectionStatus.unknown,
    this.models = const [],
    this.loadedModel,
    this.error,
  });

  final LMStudioConnectionStatus connectionStatus;
  final List<String> models;
  final String? loadedModel;
  final String? error;

  LMStudioStatus copyWith({
    LMStudioConnectionStatus? connectionStatus,
    List<String>? models,
    String? loadedModel,
    String? error,
  }) {
    return LMStudioStatus(
      connectionStatus: connectionStatus ?? this.connectionStatus,
      models: models ?? this.models,
      loadedModel: loadedModel ?? this.loadedModel,
      error: error,
    );
  }
}

/// LM Studio status notifier
class LMStudioStatusNotifier extends StateNotifier<LMStudioStatus> {
  LMStudioStatusNotifier() : super(const LMStudioStatus());

  Timer? _refreshTimer;
  LMStudioManager? _manager;

  void setBaseUrl(String url) {
    _manager = LMStudioManager(baseUrl: url);
    checkConnection();
  }

  Future<void> checkConnection() async {
    if (_manager == null) return;

    state = state.copyWith(connectionStatus: LMStudioConnectionStatus.checking);

    try {
      final isRunning = await _manager!.isServerRunning();

      if (isRunning) {
        final models = await _manager!.getModels();
        state = state.copyWith(
          connectionStatus: LMStudioConnectionStatus.connected,
          models: models.map((m) => m.id).toList(),
          loadedModel: models.isNotEmpty ? models.first.id : null,
          error: null,
        );
      } else {
        state = state.copyWith(
          connectionStatus: LMStudioConnectionStatus.disconnected,
          models: [],
          loadedModel: null,
          error: null,
        );
      }
    } catch (e) {
      state = state.copyWith(
        connectionStatus: LMStudioConnectionStatus.disconnected,
        models: [],
        loadedModel: null,
        error: e.toString(),
      );
    }
  }

  void startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      checkConnection();
    });
  }

  void stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}

/// LM Studio status widget with connection info and controls
class LMStudioStatusWidget extends ConsumerStatefulWidget {
  const LMStudioStatusWidget({
    super.key,
    required this.serverUrl,
    this.onUrlChanged,
    this.onModelChanged,
    this.selectedModel,
  });

  final String serverUrl;
  final ValueChanged<String>? onUrlChanged;
  final ValueChanged<String>? onModelChanged;
  final String? selectedModel;

  @override
  ConsumerState<LMStudioStatusWidget> createState() => _LMStudioStatusWidgetState();
}

class _LMStudioStatusWidgetState extends ConsumerState<LMStudioStatusWidget> {
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.serverUrl);

    // Initialize the manager with current URL
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(lmStudioStatusProvider.notifier).setBaseUrl(widget.serverUrl);
    });
  }

  @override
  void didUpdateWidget(LMStudioStatusWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverUrl != widget.serverUrl) {
      _urlController.text = widget.serverUrl;
      ref.read(lmStudioStatusProvider.notifier).setBaseUrl(widget.serverUrl);
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(lmStudioStatusProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Server URL and status row
        Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                'Server URL',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'http://localhost:1234',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  suffixIcon: _buildStatusIndicator(status),
                ),
                onSubmitted: (value) {
                  widget.onUrlChanged?.call(value);
                  ref.read(lmStudioStatusProvider.notifier).setBaseUrl(value);
                },
              ),
            ),
            const SizedBox(width: 8),
            _buildTestButton(status),
          ],
        ),

        const SizedBox(height: 12),

        // Status message
        _buildStatusMessage(status),

        // Model selector (only when connected)
        if (status.connectionStatus == LMStudioConnectionStatus.connected &&
            status.models.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildModelSelector(status),
        ],
      ],
    );
  }

  Widget _buildStatusIndicator(LMStudioStatus status) {
    Color color;
    IconData icon;
    String tooltip;

    switch (status.connectionStatus) {
      case LMStudioConnectionStatus.connected:
        color = AppColors.success;
        icon = Icons.check_circle;
        tooltip = 'Connected';
        break;
      case LMStudioConnectionStatus.checking:
        return const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      case LMStudioConnectionStatus.disconnected:
        color = AppColors.error;
        icon = Icons.error;
        tooltip = 'Disconnected';
        break;
      case LMStudioConnectionStatus.unknown:
        color = AppColors.textMuted;
        icon = Icons.help_outline;
        tooltip = 'Unknown';
        break;
    }

    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _buildTestButton(LMStudioStatus status) {
    final isChecking = status.connectionStatus == LMStudioConnectionStatus.checking;

    return SizedBox(
      height: 36,
      child: ElevatedButton.icon(
        onPressed: isChecking
            ? null
            : () {
                final url = _urlController.text.trim();
                if (url.isNotEmpty) {
                  widget.onUrlChanged?.call(url);
                  ref.read(lmStudioStatusProvider.notifier).setBaseUrl(url);
                }
              },
        icon: Icon(
          isChecking ? Icons.hourglass_empty : Icons.refresh,
          size: 16,
        ),
        label: Text(isChecking ? 'Checking...' : 'Test'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildStatusMessage(LMStudioStatus status) {
    String message;
    Color color;
    IconData icon;

    switch (status.connectionStatus) {
      case LMStudioConnectionStatus.connected:
        final modelCount = status.models.length;
        message = 'Connected - $modelCount model${modelCount != 1 ? 's' : ''} available';
        color = AppColors.success;
        icon = Icons.check_circle_outline;
        break;
      case LMStudioConnectionStatus.disconnected:
        message = status.error ?? 'Server not running. Start LM Studio and load a model.';
        color = AppColors.warning;
        icon = Icons.warning_amber_rounded;
        break;
      case LMStudioConnectionStatus.checking:
        message = 'Checking connection...';
        color = AppColors.textMuted;
        icon = Icons.sync;
        break;
      case LMStudioConnectionStatus.unknown:
        message = 'Click "Test" to check server status';
        color = AppColors.textMuted;
        icon = Icons.info_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelSelector(LMStudioStatus status) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            'Model',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: widget.selectedModel?.isNotEmpty == true &&
                    status.models.contains(widget.selectedModel)
                ? widget.selectedModel
                : (status.models.isNotEmpty ? status.models.first : null),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: status.models
                .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(
                        m,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) {
                widget.onModelChanged?.call(v);
              }
            },
          ),
        ),
        if (status.loadedModel != null) ...[
          const SizedBox(width: 8),
          Tooltip(
            message: 'Currently loaded: ${status.loadedModel}',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.memory, size: 12, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    'Loaded',
                    style: TextStyle(fontSize: 10, color: AppColors.success),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
