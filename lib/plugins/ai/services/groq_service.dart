import 'dart:convert';
import 'package:http/http.dart' as http;

/// Groq API service (ultra-fast inference)
class GroqService {
  GroqService({
    required this.apiKey,
    this.model = 'llama-3.3-70b-versatile',
  });

  final String apiKey;
  final String model;

  static const String baseUrl = 'https://api.groq.com/openai/v1';

  /// Available Groq models
  static const List<String> availableModels = [
    'llama-3.3-70b-versatile',
    'llama-3.1-70b-versatile',
    'llama-3.1-8b-instant',
    'mixtral-8x7b-32768',
    'gemma2-9b-it',
  ];

  /// Test connection to Groq API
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
      return models.map((m) => m['id'] as String).toList();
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
      'stream': false,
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
      throw GroqException(
        error['error']?['message'] ?? 'Request failed: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw GroqException('No response from model', response.body);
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

  /// Quick code generation (optimized for speed)
  Future<String> quickGenerate({
    required String prompt,
    String? context,
  }) async {
    final systemPrompt = '''
You are a fast, efficient code generator. Generate concise, working code.
Output only the code with minimal comments. Be direct and efficient.
${context != null ? 'Context: $context' : ''}
''';

    return await chat(
      messages: [ChatMessage.user(prompt)],
      systemPrompt: systemPrompt,
      temperature: 0.3, // Lower temperature for more deterministic output
      maxTokens: 2048,
    );
  }
}

/// Chat message for Groq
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

/// Groq API exception
class GroqException implements Exception {
  const GroqException(this.message, [this.body]);

  final String message;
  final String? body;

  @override
  String toString() => 'GroqException: $message';
}
