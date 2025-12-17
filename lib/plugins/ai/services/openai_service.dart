import 'dart:convert';
import 'package:http/http.dart' as http;

/// OpenAI API service
class OpenAIService {
  OpenAIService({
    required this.apiKey,
    this.model = 'gpt-4o',
  });

  final String apiKey;
  final String model;

  static const String baseUrl = 'https://api.openai.com/v1';

  /// Available OpenAI models
  static const List<String> availableModels = [
    'gpt-4o',
    'gpt-4o-mini',
    'gpt-4-turbo',
    'gpt-4',
    'gpt-3.5-turbo',
    'o1-preview',
    'o1-mini',
  ];

  /// Test connection to OpenAI API
  Future<bool> testConnection() async {
    if (apiKey.isEmpty) return false;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/models'),
        headers: {
          'Authorization': 'Bearer $apiKey',
        },
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get available models
  Future<List<String>> getModels() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/models'),
        headers: {
          'Authorization': 'Bearer $apiKey',
        },
      );

      if (response.statusCode != 200) {
        return availableModels;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final models = data['data'] as List<dynamic>? ?? [];
      return models
          .map((m) => m['id'] as String)
          .where((id) => id.startsWith('gpt') || id.startsWith('o1'))
          .toList();
    } catch (e) {
      return availableModels;
    }
  }

  /// Send a chat completion request
  Future<String> chat({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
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
      'model': model,
      'messages': allMessages,
      'temperature': temperature,
      'max_tokens': maxTokens,
    });

    final response = await http.post(
      Uri.parse('$baseUrl/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw OpenAIException(
        error['error']?['message'] ?? 'Request failed: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw OpenAIException('No response from model', response.body);
    }

    final message = choices[0]['message'] as Map<String, dynamic>;
    return message['content'] as String;
  }

  /// Stream a chat completion request
  Stream<String> chatStream({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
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
      'model': model,
      'messages': allMessages,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': true,
    });

    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/chat/completions'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $apiKey';
    request.body = body;

    final streamedResponse = await http.Client().send(request);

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

  /// Generate code
  Future<String> generateCode({
    required String prompt,
    String? language,
    String? existingCode,
  }) async {
    final systemPrompt = '''
You are an expert software developer. Generate high-quality, production-ready code.
${language != null ? 'Language: $language' : ''}

Guidelines:
- Write clean, well-documented code
- Follow best practices and conventions
- Include necessary imports
- Add helpful comments where appropriate
''';

    final userMessage = existingCode != null
        ? 'Existing code:\n```\n$existingCode\n```\n\nRequest: $prompt'
        : prompt;

    return await chat(
      messages: [ChatMessage.user(userMessage)],
      systemPrompt: systemPrompt,
      maxTokens: 8192,
    );
  }
}

/// Chat message for OpenAI
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.timestamp,
  });

  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime? timestamp;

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
}

/// OpenAI API exception
class OpenAIException implements Exception {
  const OpenAIException(this.message, [this.body]);

  final String message;
  final String? body;

  @override
  String toString() => 'OpenAIException: $message';
}
