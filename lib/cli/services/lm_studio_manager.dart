import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Manages LM Studio server and models
class LMStudioManager {
  LMStudioManager({this.baseUrl = 'http://localhost:1234'});

  String baseUrl;

  /// Check if LM Studio CLI is installed
  Future<bool> isInstalled() async {
    try {
      final result = await Process.run('which', ['lms']);
      return result.exitCode == 0;
    } catch (e) {
      // Try Windows
      try {
        final result = await Process.run('where', ['lms']);
        return result.exitCode == 0;
      } catch (e) {
        return false;
      }
    }
  }

  /// Check if server is running
  Future<bool> isServerRunning() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/v1/models'))
          .timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Start LM Studio server
  Future<bool> startServer({int port = 1234, String host = 'localhost'}) async {
    try {
      // Check if already running
      if (await isServerRunning()) {
        return true;
      }

      await Process.start(
        'lms',
        ['server', 'start', '--port', port.toString()],
        mode: ProcessStartMode.detached,
      );

      // Wait for server to be ready (max 30 seconds)
      for (var i = 0; i < 30; i++) {
        await Future.delayed(const Duration(seconds: 1));
        if (await isServerRunning()) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Stop LM Studio server
  Future<bool> stopServer() async {
    try {
      final result = await Process.run('lms', ['server', 'stop']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Get available models from server
  Future<List<ModelInfo>> getModels() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/v1/models'));
      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final models = data['data'] as List<dynamic>? ?? [];
      return models.map((m) => ModelInfo.fromJson(m as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Load a model by name
  Future<bool> loadModel(String modelName) async {
    try {
      final result = await Process.run('lms', ['load', modelName]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Unload current model
  Future<bool> unloadModel() async {
    try {
      final result = await Process.run('lms', ['unload']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Get loaded model info
  Future<ModelInfo?> getLoadedModel() async {
    final models = await getModels();
    return models.isNotEmpty ? models.first : null;
  }

  /// Get server status info
  Future<ServerStatus> getStatus() async {
    final isRunning = await isServerRunning();
    final models = isRunning ? await getModels() : <ModelInfo>[];

    return ServerStatus(
      isRunning: isRunning,
      url: baseUrl,
      loadedModels: models,
    );
  }

  /// Send a chat completion request
  Future<String> chat({
    required List<Map<String, String>> messages,
    String? model,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/chat/completions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'model': model ?? 'local-model',
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
        'stream': false,
      }),
    );

    if (response.statusCode != 200) {
      throw LMStudioException('Chat failed: ${response.statusCode}', response.body);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw LMStudioException('No response from model', response.body);
    }

    final message = choices[0]['message'] as Map<String, dynamic>;
    return message['content'] as String;
  }

  /// Stream a chat completion request
  Stream<String> chatStream({
    required List<Map<String, String>> messages,
    String? model,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async* {
    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/v1/chat/completions'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({
      'model': model ?? 'local-model',
      'messages': messages,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': true,
    });

    final response = await http.Client().send(request);

    await for (final chunk in response.stream.transform(utf8.decoder)) {
      for (final line in chunk.split('\n')) {
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6).trim();
          if (jsonStr == '[DONE]') return;
          if (jsonStr.isEmpty) continue;

          try {
            final data = jsonDecode(jsonStr) as Map<String, dynamic>;
            final choices = data['choices'] as List<dynamic>?;
            if (choices != null && choices.isNotEmpty) {
              final delta = choices[0]['delta'] as Map<String, dynamic>?;
              final content = delta?['content'] as String?;
              if (content != null && content.isNotEmpty) {
                yield content;
              }
            }
          } catch (e) {
            // Skip invalid JSON
          }
        }
      }
    }
  }
}

/// Model information
class ModelInfo {
  ModelInfo({
    required this.id,
    this.name,
    this.contextLength,
    this.architecture,
  });

  final String id;
  final String? name;
  final int? contextLength;
  final String? architecture;

  factory ModelInfo.fromJson(Map<String, dynamic> json) {
    return ModelInfo(
      id: json['id'] as String,
      name: json['name'] as String?,
      contextLength: json['context_length'] as int?,
      architecture: json['architecture'] as String?,
    );
  }

  @override
  String toString() => name ?? id;
}

/// Server status
class ServerStatus {
  ServerStatus({
    required this.isRunning,
    required this.url,
    required this.loadedModels,
  });

  final bool isRunning;
  final String url;
  final List<ModelInfo> loadedModels;
}

/// LM Studio exception
class LMStudioException implements Exception {
  const LMStudioException(this.message, [this.body]);

  final String message;
  final String? body;

  @override
  String toString() => 'LMStudioException: $message';
}
