import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/providers/error_logger_providers.dart';
import '../../services/error_logger.dart';
import '../../theme/colors.dart';
import 'recommendation_engine.dart';

/// Display recent logs and errors in a formatted view
class LogsPanel extends ConsumerWidget {
  const LogsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(allLogsProvider);
    final recentLogs = logs.reversed.take(20).toList();

    if (recentLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: AppColors.success,
            ),
            const SizedBox(height: 12),
            Text(
              'Wszystko działa prawidłowo',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Summary
        _buildSummary(context),
        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 12),

        // Recommendations
        if (RecommendationEngine.instance.generateRecommendations().isNotEmpty)
          _buildRecommendations(context),

        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 12),

        // Recent logs
        Text(
          'Ostatnie zdarzenia',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ...recentLogs.map((log) => _buildLogEntry(context, log)),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            RecommendationEngine.instance.hasUrgentIssues()
                ? Icons.warning_rounded
                : Icons.info_outline,
            color: RecommendationEngine.instance.hasUrgentIssues()
                ? AppColors.error
                : AppColors.info,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              RecommendationEngine.instance.getSummary(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(BuildContext context) {
    final recommendations = RecommendationEngine.instance
        .generateRecommendations();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '💡 Rekomendacje',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: AppColors.warning),
        ),
        const SizedBox(height: 8),
        ...recommendations.map(
          (rec) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: const Border(
                  left: BorderSide(color: AppColors.warning, width: 3),
                ),
              ),
              child: Text(rec, style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogEntry(BuildContext context, LogEntry log) {
    final isError =
        log.level == LogLevel.error || log.level == LogLevel.critical;
    final isWarning = log.level == LogLevel.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isError
            ? AppColors.error.withValues(alpha: 0.1)
            : isWarning
            ? AppColors.warning.withValues(alpha: 0.1)
            : AppColors.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(6),
        border: Border(
          left: BorderSide(
            color: isError
                ? AppColors.error
                : isWarning
                ? AppColors.warning
                : AppColors.info,
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getIconForLevel(log.level),
                size: 16,
                color: _getColorForLevel(log.level),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '[${log.category}] ${log.message}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getColorForLevel(log.level),
                    fontWeight: isError ? FontWeight.bold : FontWeight.normal,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatTime(log.timestamp),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          if (log.context != null) ...[
            const SizedBox(height: 6),
            _buildContextPreview(context, log.context!),
          ],
        ],
      ),
    );
  }

  Widget _buildContextPreview(
    BuildContext context,
    Map<String, dynamic> contextData,
  ) {
    final contextStr = contextData.entries
        .take(2)
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');

    return Text(
      contextStr,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.textSecondary,
        fontSize: 11,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  IconData _getIconForLevel(LogLevel level) {
    return switch (level) {
      LogLevel.debug => Icons.bug_report,
      LogLevel.info => Icons.info_outline,
      LogLevel.warning => Icons.warning_amber_rounded,
      LogLevel.error => Icons.error_outline,
      LogLevel.critical => Icons.emergency_share,
    };
  }

  Color _getColorForLevel(LogLevel level) {
    return switch (level) {
      LogLevel.debug => AppColors.info,
      LogLevel.info => AppColors.info,
      LogLevel.warning => AppColors.warning,
      LogLevel.error => AppColors.error,
      LogLevel.critical => AppColors.error,
    };
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) return 'teraz';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m temu';
    if (diff.inHours < 24) return '${diff.inHours}h temu';
    return '${diff.inDays}d temu';
  }
}
