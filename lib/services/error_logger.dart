import 'dart:async';
import 'package:flutter/foundation.dart';

/// Log severity levels
enum LogLevel {
  debug(0),
  info(1),
  warning(2),
  error(3),
  critical(4);

  const LogLevel(this.priority);
  final int priority;
}

/// Single log entry
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.message,
    this.stackTrace,
    this.context,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String category;
  final String message;
  final StackTrace? stackTrace;
  final Map<String, dynamic>? context;

  /// Format log entry as string
  String format({bool includeStackTrace = false}) {
    final buffer = StringBuffer();
    buffer.write('[${timestamp.toIso8601String()}] ');
    buffer.write('[${level.name.toUpperCase()}] ');
    buffer.write('[$category] ');
    buffer.write(message);

    if (includeStackTrace && stackTrace != null) {
      buffer.write('\n$stackTrace');
    }

    return buffer.toString();
  }

  /// Convert to JSON-like structure for storage
  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'level': level.name,
    'category': category,
    'message': message,
    'stackTrace': stackTrace?.toString(),
    'context': context,
  };
}

/// Stores and manages application logs
class ErrorLogger {
  ErrorLogger._();
  static final instance = ErrorLogger._();

  final List<LogEntry> _logs = [];
  final _logStream = StreamController<LogEntry>.broadcast();

  LogLevel _minLevel = kDebugMode ? LogLevel.debug : LogLevel.warning;

  /// All current logs
  List<LogEntry> get logs => List.unmodifiable(_logs);

  /// Stream of new log entries
  Stream<LogEntry> get onLog => _logStream.stream;

  /// Set minimum log level
  set minLogLevel(LogLevel level) => _minLevel = level;

  /// Log a message
  void log({
    required String message,
    required String category,
    LogLevel level = LogLevel.info,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    if (level.priority < _minLevel.priority) return;

    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      category: category,
      message: message,
      stackTrace: stackTrace,
      context: context,
    );

    _logs.add(entry);
    _logStream.add(entry);

    // Keep only last 500 logs to avoid memory issues
    if (_logs.length > 500) {
      _logs.removeAt(0);
    }

    // Print in debug mode
    if (kDebugMode) {
      print(
        entry.format(
          includeStackTrace:
              level == LogLevel.error || level == LogLevel.critical,
        ),
      );
    }
  }

  /// Log debug message
  void debug(
    String message, {
    String category = 'DEBUG',
    required Map<String, dynamic> context,
  }) {
    log(message: message, category: category, level: LogLevel.debug);
  }

  /// Log info message
  void info(
    String message, {
    String category = 'INFO',
    required Map<String, dynamic> context,
  }) {
    log(message: message, category: category, level: LogLevel.info);
  }

  /// Log warning
  void warning(
    String message, {
    String category = 'WARNING',
    Map<String, dynamic>? context,
  }) {
    log(
      message: message,
      category: category,
      level: LogLevel.warning,
      context: context,
    );
  }

  /// Log error
  void error(
    String message, {
    String category = 'ERROR',
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    log(
      message: message,
      category: category,
      level: LogLevel.error,
      stackTrace: stackTrace,
      context: context,
    );
  }

  /// Log critical error
  void critical(
    String message, {
    String category = 'CRITICAL',
    StackTrace? stackTrace,
  }) {
    log(
      message: message,
      category: category,
      level: LogLevel.critical,
      stackTrace: stackTrace,
    );
  }

  /// Get recent logs of specific level
  List<LogEntry> getByLevel(LogLevel level) {
    return _logs.where((e) => e.level == level).toList();
  }

  /// Get recent errors and warnings
  List<LogEntry> getIssues({Duration since = const Duration(minutes: 5)}) {
    final cutoff = DateTime.now().subtract(since);
    return _logs
        .where(
          (e) =>
              e.level.priority >= LogLevel.warning.priority &&
              e.timestamp.isAfter(cutoff),
        )
        .toList();
  }

  /// Get recent logs from category
  List<LogEntry> getByCategory(String category) {
    return _logs.where((e) => e.category == category).toList();
  }

  /// Clear all logs
  void clear() {
    _logs.clear();
  }

  /// Export logs as text
  String exportAsText({bool includeStackTraces = false}) {
    return _logs
        .map((e) => e.format(includeStackTrace: includeStackTraces))
        .join('\n');
  }

  /// Export logs as JSON
  List<Map<String, dynamic>> exportAsJson() {
    return _logs.map((e) => e.toJson()).toList();
  }

  /// Dispose resources
  void dispose() {
    _logStream.close();
  }
}
