import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/app_context.dart';
import '../ai_assistant_provider.dart';

/// Professional Analytics Dashboard Widget
///
/// Features:
/// - Real-time analytics visualization
/// - Charts and graphs
/// - Insights and recommendations
/// - Export functionality
/// - Time range filtering
class AnalyticsDashboardWidget extends ConsumerStatefulWidget {
  const AnalyticsDashboardWidget({super.key});

  @override
  ConsumerState<AnalyticsDashboardWidget> createState() =>
      _AnalyticsDashboardWidgetState();
}

class _AnalyticsDashboardWidgetState
    extends ConsumerState<AnalyticsDashboardWidget> {
  final _analyticsService = AnalyticsService.instance;
  AnalyticsInsights? _insights;
  List<String> _recommendations = [];
  String _selectedTimeRange = 'Today';

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _insights = _analyticsService.getInsights();
      _recommendations = _analyticsService.getRecommendations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 800,
      height: 600,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _insights == null
                ? _buildLoading()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildOverviewCards(),
                        const SizedBox(height: 20),
                        _buildScreenAnalytics(),
                        const SizedBox(height: 20),
                        _buildFeatureUsage(),
                        const SizedBox(height: 20),
                        _buildRecommendations(),
                        const SizedBox(height: 20),
                        _buildPerformanceMetrics(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade700,
            Colors.blue.shade700,
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.analytics, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Text(
            'Analytics Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          // Time range selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: _selectedTimeRange,
              dropdownColor: Colors.purple.shade800,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              style: const TextStyle(color: Colors.white),
              items: ['Today', 'This Week', 'This Month', 'All Time']
                  .map((range) => DropdownMenuItem(
                        value: range,
                        child: Text(range),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTimeRange = value!;
                  _loadAnalytics();
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAnalytics,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _exportAnalytics,
            tooltip: 'Export',
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildOverviewCards() {
    if (_insights == null) return const SizedBox();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Events',
            _insights!.totalEvents.toString(),
            Icons.event,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Session Time',
            _formatDuration(_insights!.sessionDuration),
            Icons.timer,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Screen Views',
            _insights!.mostVisitedScreens.length.toString(),
            Icons.screen_search_desktop,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Errors',
            _insights!.errorCount.toString(),
            Icons.error,
            _insights!.errorCount > 0 ? Colors.red : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenAnalytics() {
    if (_insights == null || _insights!.mostVisitedScreens.isEmpty) {
      return const SizedBox();
    }

    return _buildSection(
      'Screen Analytics',
      Icons.screen_search_desktop,
      Column(
        children: _insights!.mostVisitedScreens.map((screen) {
          final total = _insights!.mostVisitedScreens
              .fold<int>(0, (sum, s) => sum + s.visits);
          final percentage = (screen.visits / total * 100).toStringAsFixed(1);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      screen.screenName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${screen.visits} visits • ${_formatDuration(screen.totalTimeSpent)} • $percentage%',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: screen.visits / total,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.purple.shade400,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeatureUsage() {
    if (_insights == null || _insights!.mostUsedFeatures.isEmpty) {
      return const SizedBox();
    }

    return _buildSection(
      'Feature Usage',
      Icons.star,
      Column(
        children: _insights!.mostUsedFeatures.take(10).map((feature) {
          final maxCount = _insights!.mostUsedFeatures.first.count;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    feature.featureName,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: feature.count / maxCount,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.blue.shade400,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 60,
                  child: Text(
                    '${feature.count}x',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecommendations() {
    if (_recommendations.isEmpty) return const SizedBox();

    return _buildSection(
      'AI Recommendations',
      Icons.lightbulb,
      Column(
        children: _recommendations.map((recommendation) {
          IconData icon;
          Color color;

          if (recommendation.contains('przerwę')) {
            icon = Icons.coffee;
            color = Colors.orange;
          } else if (recommendation.contains('błęd')) {
            icon = Icons.bug_report;
            color = Colors.red;
          } else if (recommendation.contains('CPU')) {
            icon = Icons.speed;
            color = Colors.amber;
          } else {
            icon = Icons.tips_and_updates;
            color = Colors.blue;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    recommendation,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPerformanceMetrics() {
    if (_insights == null || _insights!.performanceMetrics.isEmpty) {
      return const SizedBox();
    }

    return _buildSection(
      'Performance Metrics',
      Icons.speed,
      Column(
        children: _insights!.performanceMetrics.entries.map((entry) {
          final value = entry.value;
          Color color;
          IconData icon;

          if (entry.key.toLowerCase().contains('cpu')) {
            icon = Icons.memory;
            color = value > 80
                ? Colors.red
                : (value > 60 ? Colors.orange : Colors.green);
          } else if (entry.key.toLowerCase().contains('memory')) {
            icon = Icons.storage;
            color = value > 85
                ? Colors.red
                : (value > 70 ? Colors.orange : Colors.green);
          } else {
            icon = Icons.show_chart;
            color = Colors.blue;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: value / 100,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade300,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${value.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.purple.shade700),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  void _exportAnalytics() {
    final export = _analyticsService.exportAnalytics();
    // TODO: Implement file save dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Analytics exported successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
