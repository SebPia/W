// Example: Integrating Error Logging into Your Services

import 'package:pmstack_flutter/services/error_logger.dart';
import 'package:pmstack_flutter/widgets/ai_companion/ai_companion_service.dart';
import 'dart:async';
import 'dart:io';

// ============================================================================
// Example 1: Integrating with AIService (LLM API calls)
// ============================================================================

class AIServiceWithErrorTracking {
  Future<String> chat({
    required String message,
    String? systemPrompt,
    int maxTokens = 1024,
  }) async {
    ErrorLogger.instance.info(
      'Chat request started',
      category: 'AI_SERVICE',
      context: {},
      // Removed 'context' parameter as it is not defined for this method
    );

    try {
      // Actual chat logic...
      final response = await _makeRequest(message, systemPrompt, maxTokens);

      ErrorLogger.instance.debug(
        'Chat request completed',
        category: 'AI_SERVICE',
        context: {},
      );

      return response;
    } on TimeoutException catch (e, st) {
      ErrorLogger.instance.error(
        'Chat request timeout - LLM not responding',
        category: 'AI_SERVICE',
        stackTrace: st,
        context: {'timeout': '30s', 'model': 'qwen-vl'},
      );

      // Notify AI companion
      AICompanionService.instance.reportError(
        'LLM API timeout',
        category: 'AI_SERVICE',
        context: {'retry': 'automatically', 'action': 'fallback_to_cached'},
      );

      throw AIServiceException('LLM timeout');
    } catch (e, st) {
      ErrorLogger.instance.error(
        'Chat request failed: ${e.toString()}',
        category: 'AI_SERVICE',
        stackTrace: st,
        context: {'error': e.toString()},
      );

      AICompanionService.instance.reportError(
        'LLM API error: ${e.toString()}',
        category: 'AI_SERVICE',
        stackTrace: st,
      );

      rethrow;
    }
  }

  Future<String> _makeRequest(
    String message,
    String? systemPrompt,
    int maxTokens,
  ) async {
    // Implementation
    throw UnimplementedError();
  }
}

// ============================================================================
// Example 2: Integrating with Model Loading
// ============================================================================

class ModelLoaderWithErrorTracking {
  Future<void> loadModel(String modelPath) async {
    ErrorLogger.instance.info(
      'Loading model from $modelPath',
      category: 'MODEL_LOADER',
      context: {'path': modelPath},
    );

    try {
      // Simulate loading with progress
      final file = await _checkFileExists(modelPath);
      final size = file.lengthSync();

      ErrorLogger.instance.info(
        'Model file found: ${size ~/ 1024}KB',
        category: 'MODEL_LOADER',
        context: {'path': modelPath, 'size': size},
      );

      // Load model
      await _performLoad(modelPath);

      ErrorLogger.instance.info(
        'Model loaded successfully',
        category: 'MODEL_LOADER',
        context: {},
        // Removed 'context' parameter as it is not defined for this method
      );
    } on FileSystemException catch (e, st) {
      ErrorLogger.instance.error(
        'Model file not found: $modelPath',
        category: 'MODEL_LOADER',
        stackTrace: st,
        context: {'path': modelPath, 'error': e.osError?.message},
      );

      AICompanionService.instance.reportError(
        'Model file missing',
        category: 'MODEL_LOADER',
        context: {'path': modelPath},
      );
    } catch (e, st) {
      ErrorLogger.instance.error(
        'Model loading failed: ${e.toString()}',
        category: 'MODEL_LOADER',
        stackTrace: st,
      );

      AICompanionService.instance.reportError(
        'Model load error',
        category: 'MODEL_LOADER',
        stackTrace: st,
      );

      rethrow;
    }
  }

  Future<dynamic> _checkFileExists(String path) async {
    throw UnimplementedError();
  }

  Future<void> _performLoad(String path) async {
    throw UnimplementedError();
  }
}

// ============================================================================
// Example 3: API Request Error Handling
// ============================================================================

class APIClientWithErrorTracking {
  Future<T> request<T>({
    required String endpoint,
    required String method,
    dynamic body,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    ErrorLogger.instance.debug(
      'API $method $endpoint',
      category: 'API_CLIENT',
      context: {'method': method, 'endpoint': endpoint},
    );

    try {
      // Make request
      final response = await _makeHttpRequest(
        endpoint,
        method,
        body,
        timeout,
      ).timeout(timeout);

      if (response.statusCode >= 400) {
        throw APIException(
          statusCode: response.statusCode,
          message: response.body,
        );
      }

      ErrorLogger.instance.debug(
        'API response OK',
        category: 'API_CLIENT',
        context: {'endpoint': endpoint, 'status': response.statusCode},
      );
      return _parse<T>(response.body);
    } on TimeoutException {
      ErrorLogger.instance.warning(
        'API request timeout: $endpoint',
        category: 'API_CLIENT',
        context: {'timeout': timeout.inSeconds, 'endpoint': endpoint},
      );

      AICompanionService.instance.reportWarning(
        'API slow response',
        category: 'API_CLIENT',
        context: {'endpoint': endpoint, 'timeout': '${timeout.inSeconds}s'},
      );

      throw APIException(message: 'Request timeout');
    } on SocketException catch (e, st) {
      ErrorLogger.instance.error(
        'Network error: ${e.message}',
        category: 'API_CLIENT',
        stackTrace: st,
        context: {'endpoint': endpoint},
      );

      AICompanionService.instance.reportError(
        'Network connection lost',
        category: 'API_CLIENT',
        context: {'action': 'check_internet'},
      );

      throw APIException(message: 'Network error');
    } catch (e, st) {
      ErrorLogger.instance.error(
        'API request failed: ${e.toString()}',
        category: 'API_CLIENT',
        stackTrace: st,
        context: {'endpoint': endpoint, 'error': e.toString()},
      );

      rethrow;
    }
  }

  Future<dynamic> _makeHttpRequest(
    String endpoint,
    String method,
    dynamic body,
    Duration timeout,
  ) async {
    throw UnimplementedError();
  }

  T _parse<T>(String body) {
    throw UnimplementedError();
  }
}

// ============================================================================
// Example 4: File Processing with Detailed Error Tracking
// ============================================================================

class FileProcessorWithErrorTracking {
  Future<void> processAudioFile(String filePath) async {
    ErrorLogger.instance.info(
      'Processing audio file',
      category: 'AUDIO_PROCESSOR',
      context: {'file': filePath},
    );

    try {
      // Validate file
      final file = await _validateFile(filePath);
      final fileSize = file.lengthSync();

      if (fileSize > 500 * 1024 * 1024) {
        // 500MB threshold
        ErrorLogger.instance.warning(
          'Audio file is very large',
          category: 'AUDIO_PROCESSOR',
          context: {'size': fileSize, 'sizeGB': fileSize / 1e9, 'maxGB': 0.5},
        );

        AICompanionService.instance.reportWarning(
          'Large audio file detected',
          category: 'AUDIO_PROCESSOR',
          context: {
            'size': '${fileSize / 1e9}GB',
            'recommendation': 'split_file',
          },
        );
      }

      // Process
      await _processAudio(filePath);

      ErrorLogger.instance.info(
        'Audio processing completed',
        category: 'AUDIO_PROCESSOR',
        context: {},
      );
    } on FormatException catch (e, st) {
      ErrorLogger.instance.error(
        'Invalid audio format',
        category: 'AUDIO_PROCESSOR',
        stackTrace: st,
        context: {
          'file': filePath,
          'format': 'unknown',
          'supported': ['mp3', 'wav', 'flac'],
        },
      );

      AICompanionService.instance.reportError(
        'Unsupported audio format',
        category: 'AUDIO_PROCESSOR',
        context: {
          'supportedFormats': ['mp3', 'wav', 'flac'],
        },
      );
    } catch (e, st) {
      ErrorLogger.instance.error(
        'Audio processing failed: ${e.toString()}',
        category: 'AUDIO_PROCESSOR',
        stackTrace: st,
        context: {'file': filePath},
      );

      rethrow;
    }
  }

  Future<dynamic> _validateFile(String path) async {
    throw UnimplementedError();
  }

  Future<void> _processAudio(String path) async {
    throw UnimplementedError();
  }
}

// ============================================================================
// Example 5: Database/Repository Error Handling
// ============================================================================

class RepositoryWithErrorTracking {
  Future<T> withErrorTracking<T>({
    required String operation,
    required Future<T> Function() execute,
  }) async {
    ErrorLogger.instance.debug(
      'Database operation: $operation',
      category: 'DATABASE',
      context: {'operation': operation},
    );

    try {
      final result = await execute();

      ErrorLogger.instance.debug(
        'Database operation succeeded',
        category: 'DATABASE',
        context: {'operation': operation},
      );

      return result;
    } catch (e, st) {
      if (e.toString().contains('locked')) {
        ErrorLogger.instance.warning(
          'Database locked - retry needed',
          category: 'DATABASE',
          context: {'operation': operation},
        );

        // Retry
        return await execute();
      }

      ErrorLogger.instance.error(
        'Database operation failed: $operation',
        category: 'DATABASE',
        stackTrace: st,
        context: {'operation': operation, 'error': e.toString()},
      );

      AICompanionService.instance.reportError(
        'Database error',
        category: 'DATABASE',
        context: {'operation': operation},
      );

      rethrow;
    }
  }
}

// ============================================================================
// Example 6: Custom Exception Classes
// ============================================================================

class AIServiceException implements Exception {
  AIServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class APIException implements Exception {
  APIException({this.statusCode, required this.message});
  final int? statusCode;
  final String message;
  @override
  String toString() => 'API Error ($statusCode): $message';
}

// ============================================================================
// Usage in your main app:
// ============================================================================

/*
void main() {
  // Configure error logging level
  ErrorLogger.instance.minLogLevel = kDebugMode 
    ? LogLevel.debug 
    : LogLevel.warning;

  // Optional: listen to critical errors
  ErrorLogger.instance.onLog.listen((entry) {
    if (entry.level == LogLevel.critical) {
      // Send to crash reporting service
      crashReporter.recordException(entry.message, entry.stackTrace);
    }
  });

  runApp(MyApp());
}

class MyModel {
  final aiService = AIServiceWithErrorTracking();
  final modelLoader = ModelLoaderWithErrorTracking();
  final apiClient = APIClientWithErrorTracking();
  
  Future<void> initialize() async {
    try {
      await modelLoader.loadModel('assets/models/qwen-vl.gguf');
      final response = await aiService.chat(
        message: 'Hello',
        maxTokens: 512,
      );
      print(response);
    } catch (e) {
      // Errors are already logged and reported to AI companion
      print('Initialization failed: $e');
    }
  }
}
*/
