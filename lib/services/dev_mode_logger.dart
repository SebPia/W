import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Logging levels
enum LogLevel { debug, info, warning, error }

/// Log entry for dev mode
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.message,
    this.data,
    this.error,
    this.stackTrace,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String category;
  final String message;
  final Map<String, dynamic>? data;
  final dynamic error;
  final StackTrace? stackTrace;

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'category': category,
      'message': message,
      if (data != null) 'data': data,
      if (error != null) 'error': error.toString(),
      if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    };
  }

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: LogLevel.values.firstWhere((e) => e.name == json['level']),
      category: json['category'] as String,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
      error: json['error'],
      stackTrace: json['stackTrace'] != null
          ? StackTrace.fromString(json['stackTrace'] as String)
          : null,
    );
  }
}

/// Dev mode logger for debugging AI interactions, performance, and errors
class DevModeLogger {
  DevModeLogger._();
  static final instance = DevModeLogger._();

  final List<LogEntry> _logs = [];
  final int _maxLogs = 1000; // Keep last 1000 logs in memory
  bool _enabled = false;
  File? _logFile;

  /// Enable dev mode logging
  Future<void> enable() async {
    _enabled = true;
    await _initLogFile();
    info('DevMode', 'Dev mode logging enabled');
  }

  /// Disable dev mode logging
  void disable() {
    _enabled = false;
    info('DevMode', 'Dev mode logging disabled');
  }

  /// Check if logging is enabled
  bool get isEnabled => _enabled;

  /// Log debug message
  void debug(String category, String message, [Map<String, dynamic>? data]) {
    _log(LogLevel.debug, category, message, data);
  }

  /// Log info message
  void info(String category, String message, [Map<String, dynamic>? data]) {
    _log(LogLevel.info, category, message, data);
  }

  /// Log warning
  void warning(String category, String message, [Map<String, dynamic>? data]) {
    _log(LogLevel.warning, category, message, data);
  }

  /// Log error
  void error(
    String category,
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    _log(
      LogLevel.error,
      category,
      message,
      data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log AI request
  void aiRequest(String provider, String model, Map<String, dynamic> request) {
    debug('AI:Request', 'Sending to $provider ($model)', {
      'provider': provider,
      'model': model,
      'messages': request['messages']?.length ?? 0,
      'temperature': request['temperature'],
      'max_tokens': request['max_tokens'],
    });
  }

  /// Log AI response
  void aiResponse(
    String provider,
    String model,
    int tokens,
    Duration duration,
  ) {
    info('AI:Response', 'Received from $provider ($model)', {
      'provider': provider,
      'model': model,
      'tokens': tokens,
      'duration_ms': duration.inMilliseconds,
      'tokens_per_second': tokens / (duration.inMilliseconds / 1000),
    });
  }

  /// Log AI error
  void aiError(String provider, String model, dynamic error, [StackTrace? st]) {
    this.error(
      'AI:Error',
      'Failed: $provider ($model)',
      error: error,
      stackTrace: st,
      data: {'provider': provider, 'model': model},
    );
  }

  /// Log database query
  void dbQuery(String database, String query, Duration duration) {
    debug('Database', 'Query executed', {
      'database': database,
      'query': query.length > 100 ? '${query.substring(0, 100)}...' : query,
      'duration_ms': duration.inMilliseconds,
    });
  }

  /// Log file operation
  void fileOperation(String operation, String path, {int? bytes}) {
    debug('FileSystem', '$operation: $path', {
      'operation': operation,
      'path': path,
      if (bytes != null) 'bytes': bytes,
    });
  }

  /// Get all logs
  List<LogEntry> getLogs({LogLevel? level, String? category, DateTime? since}) {
    var filtered = _logs;

    if (level != null) {
      filtered = filtered.where((log) => log.level == level).toList();
    }

    if (category != null) {
      filtered = filtered.where((log) => log.category == category).toList();
    }

    if (since != null) {
      filtered = filtered.where((log) => log.timestamp.isAfter(since)).toList();
    }

    return filtered;
  }

  /// Get log statistics
  Map<String, dynamic> getStats() {
    final now = DateTime.now();
    final lastHour = now.subtract(const Duration(hours: 1));
    final recentLogs = _logs.where((log) => log.timestamp.isAfter(lastHour));

    final byLevel = <LogLevel, int>{};
    final byCategory = <String, int>{};

    for (final log in recentLogs) {
      byLevel[log.level] = (byLevel[log.level] ?? 0) + 1;
      byCategory[log.category] = (byCategory[log.category] ?? 0) + 1;
    }

    return {
      'total_logs': _logs.length,
      'recent_logs': recentLogs.length,
      'by_level': byLevel.map((k, v) => MapEntry(k.name, v)),
      'by_category': byCategory,
      'oldest': _logs.isEmpty ? null : _logs.first.timestamp.toIso8601String(),
      'newest': _logs.isEmpty ? null : _logs.last.timestamp.toIso8601String(),
    };
  }

  /// Clear all logs
  void clear() {
    _logs.clear();
    info('DevMode', 'Logs cleared');
  }

  /// Export logs to file
  Future<File> exportLogs([String? outputPath]) async {
    final dir = outputPath != null
        ? Directory(outputPath)
        : await getApplicationDocumentsDirectory();

    final file = File(
      '${dir.path}/pmstack_logs_${DateTime.now().millisecondsSinceEpoch}.json',
    );

    final json = jsonEncode({
      'exported_at': DateTime.now().toIso8601String(),
      'stats': getStats(),
      'logs': _logs.map((log) => log.toJson()).toList(),
    });

    await file.writeAsString(json);
    return file;
  }

  // ============================================
  // PRIVATE METHODS
  // ============================================

  void _log(
    LogLevel level,
    String category,
    String message,
    Map<String, dynamic>? data, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled && level != LogLevel.error) return;

    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      category: category,
      message: message,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );

    // Add to memory
    _logs.add(entry);

    // Trim if too many
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }

    // Write to file if enabled
    if (_enabled && _logFile != null) {
      _writeToFile(entry);
    }

    // Print to console in dev mode
    if (_enabled) {
      _printToConsole(entry);
    }
  }

  Future<void> _initLogFile() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final logsDir = Directory('${dir.path}/logs');
      if (!await logsDir.exists()) {
        await logsDir.create(recursive: true);
      }

      final date = DateTime.now().toIso8601String().split('T')[0];
      _logFile = File('${logsDir.path}/devmode_$date.log');
    } catch (e) {
      print('Failed to initialize log file: $e');
    }
  }

  Future<void> _writeToFile(LogEntry entry) async {
    try {
      final json = jsonEncode(entry.toJson());
      await _logFile?.writeAsString('$json\n', mode: FileMode.append);
    } catch (e) {
      // Fail silently to avoid breaking app
      print('Failed to write to log file: $e');
    }
  }

  void _printToConsole(LogEntry entry) {
    final prefix = '[${entry.level.name.toUpperCase()}]';
    final timestamp = entry.timestamp.toIso8601String().split('T')[1];
    final msg = '$prefix [$timestamp] ${entry.category}: ${entry.message}';

    if (entry.data != null) {
      print('$msg | ${jsonEncode(entry.data)}');
    } else {
      print(msg);
    }

    if (entry.error != null) {
      print('  Error: ${entry.error}');
    }

    if (entry.stackTrace != null) {
      print('  Stack trace:\n${entry.stackTrace}');
    }
  }
}
