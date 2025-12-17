import 'dart:convert';
import 'package:http/http.dart' as http;

/// LM Studio API service (OpenAI-compatible)
class LMStudioService {
  LMStudioService({
    required this.baseUrl,
    this.model,
  });

  final String baseUrl;
  final String? model;

  /// Test connection to LM Studio server
  Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/models'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get available models from LM Studio
  Future<List<String>> getModels() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/models'),
      );

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final models = data['data'] as List<dynamic>? ?? [];
      return models.map((m) => m['id'] as String).toList();
    } catch (e) {
      return [];
    }
  }

  /// Send a chat completion request
  Future<String> chat({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 2048,
  }) async {
    final allMessages = <Map<String, String>>[];

    // Add system prompt if provided
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      allMessages.add({
        'role': 'system',
        'content': systemPrompt,
      });
    }

    // Add conversation messages
    for (final message in messages) {
      allMessages.add({
        'role': message.role,
        'content': message.content,
      });
    }

    final body = jsonEncode({
      'model': model ?? 'local-model',
      'messages': allMessages,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': false,
    });

    final response = await http.post(
      Uri.parse('$baseUrl/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      throw LMStudioException(
        'Failed to get response: ${response.statusCode}',
        response.body,
      );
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
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 2048,
  }) async* {
    final allMessages = <Map<String, String>>[];

    // Add system prompt if provided
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      allMessages.add({
        'role': 'system',
        'content': systemPrompt,
      });
    }

    // Add conversation messages
    for (final message in messages) {
      allMessages.add({
        'role': message.role,
        'content': message.content,
      });
    }

    final body = jsonEncode({
      'model': model ?? 'local-model',
      'messages': allMessages,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': true,
    });

    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/v1/chat/completions'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.body = body;

    final streamedResponse = await http.Client().send(request);

    // Check for errors before streaming
    if (streamedResponse.statusCode != 200) {
      final errorBody = await streamedResponse.stream.bytesToString();
      throw LMStudioException(
        'Stream request failed: ${streamedResponse.statusCode}',
        errorBody,
      );
    }

    await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
      // Parse SSE format
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6).trim();
          if (jsonStr == '[DONE]') {
            return;
          }
          if (jsonStr.isNotEmpty) {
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
}

/// A chat message
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.timestamp,
  });

  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime? timestamp;

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'timestamp': timestamp?.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        role: json['role'] as String,
        content: json['content'] as String,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : null,
      );

  factory ChatMessage.user(String content) => ChatMessage(
        role: 'user',
        content: content,
        timestamp: DateTime.now(),
      );

  factory ChatMessage.assistant(String content) => ChatMessage(
        role: 'assistant',
        content: content,
        timestamp: DateTime.now(),
      );

  factory ChatMessage.system(String content) => ChatMessage(
        role: 'system',
        content: content,
      );
}

/// LM Studio exception with detailed error parsing
class LMStudioException implements Exception {
  LMStudioException(this.message, [this.body]) {
    _parseErrorDetails();
  }

  final String message;
  final String? body;
  String? _detailedError;

  /// Attempt to parse error details from response body
  void _parseErrorDetails() {
    if (body == null || body!.isEmpty) return;

    try {
      // Try to parse as JSON error response
      final data = jsonDecode(body!) as Map<String, dynamic>;

      // LM Studio error format
      if (data.containsKey('error')) {
        final error = data['error'];
        if (error is String) {
          _detailedError = error;
        } else if (error is Map<String, dynamic>) {
          _detailedError = error['message'] as String? ?? error.toString();
        }
      }
      // OpenAI-compatible error format
      else if (data.containsKey('message')) {
        _detailedError = data['message'] as String?;
      }
    } catch (_) {
      // If not JSON, use body directly if it looks like an error message
      if (body!.length < 500 && !body!.startsWith('{') && !body!.startsWith('<')) {
        _detailedError = body;
      }
    }
  }

  /// Get user-friendly error message
  String get userFriendlyMessage {
    if (_detailedError != null) {
      // Parse common error patterns and provide helpful messages
      final error = _detailedError!.toLowerCase();

      if (error.contains('invalid model') || error.contains('model identifier')) {
        return 'Invalid model selected. Please select a loaded model in LM Studio, or configure the model in Settings > AI.';
      }
      if (error.contains('connection refused') || error.contains('econnrefused')) {
        return 'Cannot connect to LM Studio. Make sure it\'s running and the server is started.';
      }
      if (error.contains('timeout')) {
        return 'Request timed out. The model might be taking too long to respond.';
      }
      if (error.contains('out of memory') || error.contains('oom')) {
        return 'Out of memory. Try using a smaller model or reducing context length.';
      }
      if (error.contains('rate limit')) {
        return 'Rate limit exceeded. Please wait a moment before trying again.';
      }
      if (error.contains('unauthorized') || error.contains('api key')) {
        return 'Authentication failed. Check your API key in Settings > AI.';
      }

      // Return the detailed error if no pattern matched
      return _detailedError!;
    }

    return message;
  }

  @override
  String toString() => userFriendlyMessage;
}
