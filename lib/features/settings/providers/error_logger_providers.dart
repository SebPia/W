import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/error_logger.dart';

/// Provider for ErrorLogger singleton
final errorLoggerProvider = Provider((ref) => ErrorLogger.instance);

/// Stream of recent logs
final logStreamProvider = StreamProvider((ref) {
  return ErrorLogger.instance.onLog;
});

/// Recent errors and warnings (last 5 minutes)
final recentIssuesProvider = FutureProvider((ref) async {
  return ErrorLogger.instance.getIssues(since: Duration(minutes: 5));
});

/// All logs
final allLogsProvider = StateNotifierProvider<LogNotifier, List<LogEntry>>((
  ref,
) {
  return LogNotifier();
});

/// Notification notifier for errors
class LogNotifier extends StateNotifier<List<LogEntry>> {
  LogNotifier() : super([]) {
    _listen();
  }

  void _listen() {
    ErrorLogger.instance.onLog.listen((entry) {
      state = [...state, entry];
      // Keep only recent logs
      if (state.length > 100) {
        state = state.sublist(state.length - 100);
      }
    });
  }

  void clear() {
    state = [];
  }

  List<LogEntry> getErrors() {
    return state
        .where((e) => e.level == LogLevel.error || e.level == LogLevel.critical)
        .toList();
  }

  List<LogEntry> getWarnings() {
    return state.where((e) => e.level == LogLevel.warning).toList();
  }
}
