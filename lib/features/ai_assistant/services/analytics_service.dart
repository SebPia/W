import 'package:flutter/foundation.dart';

/// Advanced Analytics & Insights Service
class AnalyticsService {
  static final AnalyticsService instance = AnalyticsService._();
  AnalyticsService._();

  final List<AnalyticsEvent> _events = [];
  final Map<String, int> _screenVisits = {};
  final Map<String, Duration> _screenTime = {};
  final Map<String, int> _featureUsage = {};
  final List<UserAction> _userActions = [];

  DateTime? _sessionStart;
  String? _currentScreen;
  DateTime? _screenEnterTime;

  /// Track screen view
  void trackScreenView(String screenName) {
    if (_currentScreen != null && _screenEnterTime != null) {
      final duration = DateTime.now().difference(_screenEnterTime!);
      _screenTime[_currentScreen!] =
          (_screenTime[_currentScreen!] ?? Duration.zero) + duration;
    }

    _currentScreen = screenName;
    _screenEnterTime = DateTime.now();
    _screenVisits[screenName] = (_screenVisits[screenName] ?? 0) + 1;

    _trackEvent(AnalyticsEvent(
      name: 'screen_view',
      category: AnalyticsCategory.navigation,
      properties: {'screen': screenName},
      timestamp: DateTime.now(),
    ));
  }

  /// Track feature usage
  void trackFeatureUsage(String featureName,
      [Map<String, dynamic>? properties]) {
    _featureUsage[featureName] = (_featureUsage[featureName] ?? 0) + 1;

    _trackEvent(AnalyticsEvent(
      name: 'feature_used',
      category: AnalyticsCategory.feature,
      properties: {'feature': featureName, ...?properties},
      timestamp: DateTime.now(),
    ));
  }

  /// Track user action
  void trackAction(String action, String target,
      [Map<String, dynamic>? properties]) {
    final userAction = UserAction(
      action: action,
      target: target,
      screen: _currentScreen ?? 'unknown',
      timestamp: DateTime.now(),
      properties: properties,
    );

    _userActions.add(userAction);

    _trackEvent(AnalyticsEvent(
      name: action,
      category: AnalyticsCategory.action,
      properties: {
        'target': target,
        'screen': _currentScreen,
        ...?properties,
      },
      timestamp: DateTime.now(),
    ));
  }

  /// Track error
  void trackError(String error, {String? stackTrace, String? context}) {
    _trackEvent(AnalyticsEvent(
      name: 'error',
      category: AnalyticsCategory.error,
      properties: {
        'error': error,
        'stack_trace': stackTrace,
        'context': context,
        'screen': _currentScreen,
      },
      timestamp: DateTime.now(),
    ));
  }

  /// Track performance metric
  void trackPerformance(String metric, double value, {String? unit}) {
    _trackEvent(AnalyticsEvent(
      name: 'performance_$metric',
      category: AnalyticsCategory.performance,
      properties: {
        'metric': metric,
        'value': value,
        'unit': unit,
        'screen': _currentScreen,
      },
      timestamp: DateTime.now(),
    ));
  }

  void _trackEvent(AnalyticsEvent event) {
    _events.add(event);

    // Keep only last 1000 events
    if (_events.length > 1000) {
      _events.removeAt(0);
    }

    debugPrint('[Analytics] ${event.category.name}: ${event.name}');
  }

  /// Start session
  void startSession() {
    _sessionStart = DateTime.now();
    _trackEvent(AnalyticsEvent(
      name: 'session_start',
      category: AnalyticsCategory.session,
      properties: {},
      timestamp: DateTime.now(),
    ));
  }

  /// End session
  void endSession() {
    if (_sessionStart != null) {
      final duration = DateTime.now().difference(_sessionStart!);
      _trackEvent(AnalyticsEvent(
        name: 'session_end',
        category: AnalyticsCategory.session,
        properties: {'duration_seconds': duration.inSeconds},
        timestamp: DateTime.now(),
      ));
    }
  }

  /// Get analytics insights
  AnalyticsInsights getInsights() {
    return AnalyticsInsights(
      totalEvents: _events.length,
      mostVisitedScreens: _getMostVisitedScreens(),
      averageScreenTime: _getAverageScreenTime(),
      mostUsedFeatures: _getMostUsedFeatures(),
      recentActions: _userActions.take(20).toList(),
      sessionDuration: _sessionStart != null
          ? DateTime.now().difference(_sessionStart!)
          : Duration.zero,
      errorCount:
          _events.where((e) => e.category == AnalyticsCategory.error).length,
      performanceMetrics: _getPerformanceMetrics(),
    );
  }

  List<ScreenVisit> _getMostVisitedScreens() {
    final visits = _screenVisits.entries.map((e) {
      return ScreenVisit(
        screen: e.key,
        visits: e.value,
        totalTime: _screenTime[e.key] ?? Duration.zero,
      );
    }).toList();

    visits.sort((a, b) => b.visits.compareTo(a.visits));
    return visits.take(10).toList();
  }

  Duration _getAverageScreenTime() {
    if (_screenTime.isEmpty) return Duration.zero;

    final total = _screenTime.values.fold<Duration>(
      Duration.zero,
      (prev, duration) => prev + duration,
    );

    return Duration(milliseconds: total.inMilliseconds ~/ _screenTime.length);
  }

  List<FeatureUsage> _getMostUsedFeatures() {
    final features = _featureUsage.entries.map((e) {
      return FeatureUsage(
        feature: e.key,
        count: e.value,
      );
    }).toList();

    features.sort((a, b) => b.count.compareTo(a.count));
    return features.take(10).toList();
  }

  Map<String, double> _getPerformanceMetrics() {
    final metrics = <String, double>{};

    final perfEvents = _events.where(
      (e) => e.category == AnalyticsCategory.performance,
    );

    for (final event in perfEvents) {
      final metric = event.properties['metric'] as String?;
      final value = event.properties['value'] as double?;

      if (metric != null && value != null) {
        metrics[metric] = value;
      }
    }

    return metrics;
  }

  /// Generate recommendations based on analytics
  List<String> getRecommendations() {
    final recommendations = <String>[];
    final insights = getInsights();

    // Check session duration
    if (insights.sessionDuration.inMinutes > 30) {
      recommendations.add(
          '💡 Pracujesz już ${insights.sessionDuration.inMinutes} minut. Może czas na przerwę?');
    }

    // Check error rate
    if (insights.errorCount > 5) {
      recommendations.add(
          '⚠️ Zauważyłem ${insights.errorCount} błędów. Mogę pomóc w debugowaniu?');
    }

    // Check feature usage
    final unusedFeatures = [
      'Docker',
      'Terminal',
      'Git',
      'Database',
    ].where((f) => !_featureUsage.containsKey(f)).toList();

    if (unusedFeatures.isNotEmpty) {
      recommendations.add(
          '✨ Nie używałeś jeszcze: ${unusedFeatures.join(", ")}. Chcesz tutorial?');
    }

    // Check performance
    final cpuUsage = insights.performanceMetrics['cpu'];
    if (cpuUsage != null && cpuUsage > 80) {
      recommendations.add(
          '🔥 CPU użycie wysokie (${cpuUsage.toInt()}%). Może zamknąć nieużywane projekty?');
    }

    return recommendations;
  }

  /// Export analytics data
  String exportData() {
    final buffer = StringBuffer();
    buffer.writeln('PM Stack Analytics Export');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln('=' * 80);

    final insights = getInsights();

    buffer.writeln('\n## Session Summary');
    buffer.writeln('Duration: ${insights.sessionDuration.inMinutes} minutes');
    buffer.writeln('Total Events: ${insights.totalEvents}');
    buffer.writeln('Errors: ${insights.errorCount}');

    buffer.writeln('\n## Most Visited Screens');
    for (final visit in insights.mostVisitedScreens) {
      buffer.writeln(
          '${visit.screen}: ${visit.visits} visits, ${visit.totalTime.inMinutes}min');
    }

    buffer.writeln('\n## Most Used Features');
    for (final feature in insights.mostUsedFeatures) {
      buffer.writeln('${feature.feature}: ${feature.count} times');
    }

    buffer.writeln('\n## Recent Actions');
    for (final action in insights.recentActions) {
      buffer.writeln(
          '[${action.timestamp}] ${action.action} -> ${action.target}');
    }

    return buffer.toString();
  }

  /// Clear all analytics data
  void clearData() {
    _events.clear();
    _screenVisits.clear();
    _screenTime.clear();
    _featureUsage.clear();
    _userActions.clear();
    _sessionStart = null;
    _currentScreen = null;
    _screenEnterTime = null;
  }
}

/// Analytics event model
class AnalyticsEvent {
  final String name;
  final AnalyticsCategory category;
  final Map<String, dynamic> properties;
  final DateTime timestamp;

  const AnalyticsEvent({
    required this.name,
    required this.category,
    required this.properties,
    required this.timestamp,
  });
}

enum AnalyticsCategory {
  navigation,
  feature,
  action,
  error,
  performance,
  session,
}

/// User action model
class UserAction {
  final String action;
  final String target;
  final String screen;
  final DateTime timestamp;
  final Map<String, dynamic>? properties;

  const UserAction({
    required this.action,
    required this.target,
    required this.screen,
    required this.timestamp,
    this.properties,
  });
}

/// Analytics insights
class AnalyticsInsights {
  final int totalEvents;
  final List<ScreenVisit> mostVisitedScreens;
  final Duration averageScreenTime;
  final List<FeatureUsage> mostUsedFeatures;
  final List<UserAction> recentActions;
  final Duration sessionDuration;
  final int errorCount;
  final Map<String, double> performanceMetrics;

  const AnalyticsInsights({
    required this.totalEvents,
    required this.mostVisitedScreens,
    required this.averageScreenTime,
    required this.mostUsedFeatures,
    required this.recentActions,
    required this.sessionDuration,
    required this.errorCount,
    required this.performanceMetrics,
  });
}

class ScreenVisit {
  final String screen;
  final int visits;
  final Duration totalTime;

  const ScreenVisit({
    required this.screen,
    required this.visits,
    required this.totalTime,
  });
}

class FeatureUsage {
  final String feature;
  final int count;

  const FeatureUsage({
    required this.feature,
    required this.count,
  });
}
