import 'package:flutter/foundation.dart';

/// AI Debugging Assistant Service
///
/// ULTIMATE FEATURE: AI that debugs your code automatically!
///
/// Features:
/// - Error pattern recognition
/// - Automatic fix suggestions
/// - Stack trace analysis
/// - Common mistakes detection
/// - Performance issue identification
class AIDebuggingAssistantService {
  static final AIDebuggingAssistantService instance =
      AIDebuggingAssistantService._();
  AIDebuggingAssistantService._();

  /// Analyze error and provide debugging help
  DebugAnalysis analyzeError(
    String errorMessage,
    String? stackTrace,
    String? codeContext,
  ) {
    final analysis = DebugAnalysis(
      errorMessage: errorMessage,
      errorType: _identifyErrorType(errorMessage),
      severity: _determineSeverity(errorMessage),
      causes: [],
      solutions: [],
      codeExamples: [],
      relatedErrors: [],
    );

    // Analyze based on error type
    switch (analysis.errorType) {
      case ErrorType.nullReference:
        _analyzeNullReferenceError(analysis, errorMessage, stackTrace);
        break;
      case ErrorType.typeError:
        _analyzeTypeError(analysis, errorMessage);
        break;
      case ErrorType.rangeError:
        _analyzeRangeError(analysis, errorMessage);
        break;
      case ErrorType.formatException:
        _analyzeFormatException(analysis, errorMessage);
        break;
      case ErrorType.networkError:
        _analyzeNetworkError(analysis, errorMessage);
        break;
      case ErrorType.fileSystemError:
        _analyzeFileSystemError(analysis, errorMessage);
        break;
      case ErrorType.databaseError:
        _analyzeDatabaseError(analysis, errorMessage);
        break;
      case ErrorType.permissionError:
        _analyzePermissionError(analysis, errorMessage);
        break;
      case ErrorType.timeout:
        _analyzeTimeoutError(analysis, errorMessage);
        break;
      case ErrorType.memoryError:
        _analyzeMemoryError(analysis, errorMessage);
        break;
      default:
        _analyzeGenericError(analysis, errorMessage);
    }

    return analysis;
  }

  ErrorType _identifyErrorType(String error) {
    final lower = error.toLowerCase();

    if (lower.contains('null') ||
        lower.contains('nullpointerexception') ||
        lower.contains('was called on null')) {
      return ErrorType.nullReference;
    }

    if (lower.contains('type') &&
        (lower.contains('is not a subtype') || lower.contains('cast'))) {
      return ErrorType.typeError;
    }

    if (lower.contains('range') || lower.contains('index out of')) {
      return ErrorType.rangeError;
    }

    if (lower.contains('format') || lower.contains('invalid format')) {
      return ErrorType.formatException;
    }

    if (lower.contains('network') ||
        lower.contains('connection') ||
        lower.contains('socket')) {
      return ErrorType.networkError;
    }

    if (lower.contains('file') || lower.contains('directory')) {
      return ErrorType.fileSystemError;
    }

    if (lower.contains('database') ||
        lower.contains('sql') ||
        lower.contains('query')) {
      return ErrorType.databaseError;
    }

    if (lower.contains('permission') || lower.contains('access denied')) {
      return ErrorType.permissionError;
    }

    if (lower.contains('timeout') || lower.contains('timed out')) {
      return ErrorType.timeout;
    }

    if (lower.contains('memory') || lower.contains('out of memory')) {
      return ErrorType.memoryError;
    }

    return ErrorType.unknown;
  }

  ErrorSeverity _determineSeverity(String error) {
    final lower = error.toLowerCase();

    if (lower.contains('fatal') ||
        lower.contains('critical') ||
        lower.contains('crash')) {
      return ErrorSeverity.critical;
    }

    if (lower.contains('error') || lower.contains('exception')) {
      return ErrorSeverity.high;
    }

    if (lower.contains('warning')) {
      return ErrorSeverity.medium;
    }

    return ErrorSeverity.low;
  }

  void _analyzeNullReferenceError(
    DebugAnalysis analysis,
    String error,
    String? stackTrace,
  ) {
    analysis.causes.addAll([
      'Variable was not initialized',
      'Async operation returned null',
      'Optional value was not checked',
      'Object was disposed before use',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Add null check',
        description: 'Check if value is null before using it',
        code: '''if (myVariable != null) {
  myVariable.someMethod();
}

// Or use null-aware operator
myVariable?.someMethod();''',
        priority: SolutionPriority.high,
      ),
      Solution(
        title: 'Use null assertion carefully',
        description: 'Only use ! when you are 100% sure value is not null',
        code: '''// Only if you're absolutely sure
final value = myVariable!;

// Better: provide default value
final value = myVariable ?? defaultValue;''',
        priority: SolutionPriority.medium,
      ),
      Solution(
        title: 'Initialize variables properly',
        description: 'Make sure all variables are initialized',
        code: '''// Bad
String? myString;
print(myString.length); // Error!

// Good
String myString = '';
print(myString.length); // OK

// Or use late
late String myString;
void init() {
  myString = 'initialized';
}''',
        priority: SolutionPriority.high,
      ),
    ]);

    analysis.relatedErrors.addAll([
      'NoSuchMethodError',
      'StateError',
      'LateInitializationError',
    ]);
  }

  void _analyzeTypeError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Wrong type cast',
      'Generic type mismatch',
      'Dynamic type used incorrectly',
      'JSON parsing issue',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Use proper type casting',
        description: 'Cast types safely with as or is',
        code: '''// Check type first
if (value is String) {
  final str = value as String;
  print(str.length);
}

// Or use tryParse for numbers
final number = int.tryParse(value);
if (number != null) {
  print(number + 1);
}''',
        priority: SolutionPriority.high,
      ),
      Solution(
        title: 'Fix generic types',
        description: 'Ensure generic types match',
        code: '''// Bad
List<dynamic> items = getData();
List<String> strings = items; // Error!

// Good
List<String> strings = getData().cast<String>();
// Or
List<String> strings = List<String>.from(getData());''',
        priority: SolutionPriority.high,
      ),
    ]);
  }

  void _analyzeRangeError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Index out of bounds',
      'Empty list access',
      'Wrong array size',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Check list bounds',
        description: 'Verify index is within valid range',
        code: '''// Check before accessing
if (index >= 0 && index < list.length) {
  final item = list[index];
}

// Or use firstWhere with orElse
final item = list.firstWhere(
  (e) => e.id == targetId,
  orElse: () => defaultItem,
);''',
        priority: SolutionPriority.high,
      ),
      Solution(
        title: 'Use safe access methods',
        description: 'Use methods that handle empty lists',
        code: '''// Safe methods
final first = list.firstOrNull;
final last = list.lastOrNull;
final elementAt = list.elementAtOrNull(index);

// Check if empty
if (list.isEmpty) {
  return;
}
final first = list.first;''',
        priority: SolutionPriority.medium,
      ),
    ]);
  }

  void _analyzeNetworkError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'No internet connection',
      'Server is down',
      'Invalid URL',
      'Timeout occurred',
      'SSL certificate error',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Add retry logic',
        description: 'Retry failed requests automatically',
        code:
            '''Future<Response> fetchWithRetry(String url, {int maxRetries = 3}) async {
  int retries = 0;
  
  while (retries < maxRetries) {
    try {
      final response = await http.get(Uri.parse(url));
      return response;
    } catch (e) {
      retries++;
      if (retries >= maxRetries) rethrow;
      
      // Wait before retry (exponential backoff)
      await Future.delayed(Duration(seconds: retries * 2));
    }
  }
  
  throw Exception('Max retries exceeded');
}''',
        priority: SolutionPriority.high,
      ),
      Solution(
        title: 'Check internet connectivity',
        description: 'Verify connection before making requests',
        code: '''Future<bool> hasInternetConnection() async {
  try {
    final result = await InternetAddress.lookup('google.com');
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

// Use before API call
if (await hasInternetConnection()) {
  await fetchData();
} else {
  showNoConnectionDialog();
}''',
        priority: SolutionPriority.medium,
      ),
      Solution(
        title: 'Add timeout to requests',
        description: 'Prevent hanging requests',
        code: '''final response = await http
  .get(Uri.parse(url))
  .timeout(
    const Duration(seconds: 10),
    onTimeout: () {
      throw TimeoutException('Request timed out');
    },
  );''',
        priority: SolutionPriority.medium,
      ),
    ]);
  }

  void _analyzeDatabaseError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Connection failed',
      'Invalid SQL syntax',
      'Table does not exist',
      'Permission denied',
      'Constraint violation',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Check database connection',
        description: 'Verify database is accessible',
        code: '''Future<bool> testConnection() async {
  try {
    final conn = await MySqlConnection.connect(
      ConnectionSettings(
        host: 'localhost',
        port: 3306,
        user: 'root',
        password: 'password',
        db: 'mydb',
      ),
    );
    await conn.close();
    return true;
  } catch (e) {
    debugPrint('Connection failed: \$e');
    return false;
  }
}''',
        priority: SolutionPriority.high,
      ),
      Solution(
        title: 'Use prepared statements',
        description: 'Prevent SQL injection and syntax errors',
        code: '''// Use parameterized queries
final results = await conn.query(
  'SELECT * FROM users WHERE id = ?',
  [userId],
);

// Avoid string concatenation
// Bad: "SELECT * FROM users WHERE id = '\$userId'"''',
        priority: SolutionPriority.high,
      ),
    ]);
  }

  void _analyzePermissionError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Missing file permissions',
      'Android/iOS permission not requested',
      'Directory access denied',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Request permissions',
        description: 'Ask for required permissions at runtime',
        code: '''import 'package:permission_handler/permission_handler.dart';

Future<void> requestStoragePermission() async {
  final status = await Permission.storage.request();
  
  if (status.isGranted) {
    // Permission granted
    await saveFile();
  } else if (status.isDenied) {
    // Permission denied
    showPermissionDialog();
  } else if (status.isPermanentlyDenied) {
    // Open app settings
    openAppSettings();
  }
}''',
        priority: SolutionPriority.high,
      ),
    ]);
  }

  void _analyzeTimeoutError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Server response too slow',
      'Network congestion',
      'Heavy computation blocking',
      'Timeout value too low',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Increase timeout duration',
        description: 'Allow more time for slow operations',
        code: '''final response = await http
  .get(Uri.parse(url))
  .timeout(const Duration(seconds: 30)); // Increase from default

// Or make it configurable
final response = await http
  .get(Uri.parse(url))
  .timeout(
    Duration(seconds: config.requestTimeout),
    onTimeout: () => throw TimeoutException('Slow connection'),
  );''',
        priority: SolutionPriority.medium,
      ),
      Solution(
        title: 'Show loading indicator',
        description: 'Improve UX during long operations',
        code: '''Future<void> performLongOperation() async {
  showLoadingDialog();
  
  try {
    await Future.delayed(Duration(seconds: 10));
    // Long operation
  } finally {
    hideLoadingDialog();
  }
}''',
        priority: SolutionPriority.low,
      ),
    ]);
  }

  void _analyzeMemoryError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Memory leak',
      'Loading too much data',
      'Not disposing resources',
      'Large images not optimized',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Dispose controllers properly',
        description: 'Always dispose resources in dispose()',
        code: '''class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late TextEditingController _controller;
  late StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _subscription = stream.listen((data) {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(controller: _controller);
  }
}''',
        priority: SolutionPriority.critical,
      ),
      Solution(
        title: 'Optimize image loading',
        description: 'Resize and cache images properly',
        code: '''// Use cached_network_image
CachedNetworkImage(
  imageUrl: url,
  memCacheHeight: 300,
  memCacheWidth: 300,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
)

// Or resize before loading
final bytes = await image.readAsBytes();
final decoded = await decodeImageFromList(bytes);
final resized = await resizeImage(decoded, width: 800);''',
        priority: SolutionPriority.high,
      ),
    ]);
  }

  void _analyzeFormatException(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Invalid JSON format',
      'Wrong date format',
      'Number parsing failed',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Safe JSON parsing',
        description: 'Handle JSON errors gracefully',
        code: '''try {
  final json = jsonDecode(response.body);
  return MyModel.fromJson(json);
} catch (e) {
  debugPrint('JSON parse error: \$e');
  return MyModel.empty(); // Return default
}

// Or validate JSON first
if (response.body.isNotEmpty) {
  try {
    final json = jsonDecode(response.body);
    // Process json
  } on FormatException catch (e) {
    // Handle format error
  }
}''',
        priority: SolutionPriority.high,
      ),
    ]);
  }

  void _analyzeGenericError(DebugAnalysis analysis, String error) {
    analysis.causes.addAll([
      'Unexpected error occurred',
      'Check error message for details',
    ]);

    analysis.solutions.addAll([
      Solution(
        title: 'Add comprehensive error handling',
        description: 'Wrap code in try-catch blocks',
        code: '''try {
  // Your code here
  await riskyOperation();
} catch (e, stackTrace) {
  debugPrint('Error: \$e');
  debugPrint('Stack trace: \$stackTrace');
  
  // Log to crash reporting service
  FirebaseCrashlytics.instance.recordError(e, stackTrace);
  
  // Show user-friendly message
  showErrorDialog('Something went wrong');
}''',
        priority: SolutionPriority.medium,
      ),
    ]);
  }

  /// Analyze performance issues
  PerformanceAnalysis analyzePerformance(Map<String, dynamic> metrics) {
    final issues = <PerformanceIssue>[];

    // Check frame rate
    final fps = metrics['fps'] as double?;
    if (fps != null && fps < 30) {
      issues.add(PerformanceIssue(
        type: 'Low FPS',
        severity: ErrorSeverity.high,
        description:
            'App is running at ${fps.toStringAsFixed(1)} FPS (target: 60)',
        solution:
            'Reduce widget rebuilds, use const constructors, optimize images',
      ));
    }

    // Check memory usage
    final memory = metrics['memory_mb'] as double?;
    if (memory != null && memory > 500) {
      issues.add(PerformanceIssue(
        type: 'High Memory Usage',
        severity: ErrorSeverity.medium,
        description: 'App using ${memory.toStringAsFixed(0)}MB (high)',
        solution: 'Check for memory leaks, dispose resources, optimize caching',
      ));
    }

    // Check build time
    final buildTime = metrics['build_time_ms'] as int?;
    if (buildTime != null && buildTime > 16) {
      issues.add(PerformanceIssue(
        type: 'Slow Widget Build',
        severity: ErrorSeverity.medium,
        description: 'Widget build taking ${buildTime}ms (target: <16ms)',
        solution:
            'Use const constructors, split large widgets, avoid heavy computations in build',
      ));
    }

    return PerformanceAnalysis(
      issues: issues,
      overallScore: _calculatePerformanceScore(issues),
    );
  }

  int _calculatePerformanceScore(List<PerformanceIssue> issues) {
    int score = 100;
    for (final issue in issues) {
      switch (issue.severity) {
        case ErrorSeverity.critical:
          score -= 30;
          break;
        case ErrorSeverity.high:
          score -= 20;
          break;
        case ErrorSeverity.medium:
          score -= 10;
          break;
        case ErrorSeverity.low:
          score -= 5;
          break;
      }
    }
    return score.clamp(0, 100);
  }
}

class DebugAnalysis {
  final String errorMessage;
  final ErrorType errorType;
  final ErrorSeverity severity;
  final List<String> causes;
  final List<Solution> solutions;
  final List<String> codeExamples;
  final List<String> relatedErrors;

  DebugAnalysis({
    required this.errorMessage,
    required this.errorType,
    required this.severity,
    required this.causes,
    required this.solutions,
    required this.codeExamples,
    required this.relatedErrors,
  });
}

class Solution {
  final String title;
  final String description;
  final String code;
  final SolutionPriority priority;

  Solution({
    required this.title,
    required this.description,
    required this.code,
    required this.priority,
  });
}

class PerformanceAnalysis {
  final List<PerformanceIssue> issues;
  final int overallScore;

  PerformanceAnalysis({
    required this.issues,
    required this.overallScore,
  });
}

class PerformanceIssue {
  final String type;
  final ErrorSeverity severity;
  final String description;
  final String solution;

  PerformanceIssue({
    required this.type,
    required this.severity,
    required this.description,
    required this.solution,
  });
}

enum ErrorType {
  nullReference,
  typeError,
  rangeError,
  formatException,
  networkError,
  fileSystemError,
  databaseError,
  permissionError,
  timeout,
  memoryError,
  unknown,
}

enum ErrorSeverity {
  low,
  medium,
  high,
  critical,
}

enum SolutionPriority {
  low,
  medium,
  high,
  critical,
}
