import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// Service status indicator widget
class ServiceStatusIndicator extends StatefulWidget {
  const ServiceStatusIndicator({
    super.key,
    required this.serviceName,
    required this.statusFuture,
    required this.onRefresh,
    this.onStart,
    this.onStop,
  });

  final String serviceName;
  final Future<ServiceStatusData> Function() statusFuture;
  final Future<void> Function() onRefresh;
  final Future<void> Function()? onStart;
  final Future<void> Function()? onStop;

  @override
  State<ServiceStatusIndicator> createState() => _ServiceStatusIndicatorState();
}

class ServiceStatusData {
  const ServiceStatusData({
    required this.isRunning,
    required this.uptime,
    this.cpu,
    this.memory,
    this.error,
  });

  final bool isRunning;
  final Duration uptime;
  final double? cpu;
  final double? memory;
  final String? error;
}

class _ServiceStatusIndicatorState extends State<ServiceStatusIndicator> {
  late Future<ServiceStatusData> _statusFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _statusFuture = widget.statusFuture();
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _statusFuture = widget.statusFuture();
    });
    await widget.onRefresh();
    setState(() => _isLoading = false);
  }

  Future<void> _start() async {
    if (widget.onStart == null) return;
    setState(() => _isLoading = true);
    try {
      await widget.onStart!();
      await _refresh();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _stop() async {
    if (widget.onStop == null) return;
    setState(() => _isLoading = true);
    try {
      await widget.onStop!();
      await _refresh();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ServiceStatusData>(
      future: _statusFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingState();
        }

        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }

        final data = snapshot.data!;
        return _buildStatusCard(data);
      },
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Error loading status',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
          SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              onPressed: _isLoading ? null : _refresh,
              icon: const Icon(Icons.refresh, size: 16),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(ServiceStatusData data) {
    final statusColor = data.isRunning ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.serviceName,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  data.isRunning ? 'RUNNING' : 'STOPPED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Status details
          if (data.isRunning) ...[
            _buildStatusRow('Uptime', _formatDuration(data.uptime)),
            if (data.cpu != null)
              _buildStatusRow('CPU', '${data.cpu!.toStringAsFixed(1)}%'),
            if (data.memory != null)
              _buildStatusRow('Memory', '${data.memory!.toStringAsFixed(1)}%'),
            const SizedBox(height: 10),
          ],
          // Action buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.onStart != null && !data.isRunning)
                FilledButton.icon(
                  onPressed: _isLoading ? null : _start,
                  icon: const Icon(Icons.play_arrow, size: 14),
                  label: const Text('Start'),
                )
              else if (widget.onStop != null && data.isRunning)
                FilledButton.icon(
                  onPressed: _isLoading ? null : _stop,
                  icon: const Icon(Icons.stop, size: 14),
                  label: const Text('Stop'),
                ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _refresh,
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text('Refresh'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else if (duration.inHours < 24) {
      return '${duration.inHours}h';
    } else {
      return '${duration.inDays}d';
    }
  }
}
