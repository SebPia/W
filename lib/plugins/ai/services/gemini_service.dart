import 'dart:convert';
import 'package:http/http.dart' as http;

/// Google Gemini API service
class GeminiService {
  GeminiService({
    required this.apiKey,
    this.model = 'gemini-2.0-flash',
  });

  final String apiKey;
  final String model;

  static const String baseUrl = 'https://generativelanguage.googleapis.com/v1beta';

  /// Available Gemini models
  static const List<String> availableModels = [
    'gemini-2.0-flash',
    'gemini-2.0-flash-lite',
    'gemini-1.5-pro',
    'gemini-1.5-flash',
    'gemini-1.5-flash-8b',
  ];

  /// Test connection to Gemini API
  Future<bool> testConnection() async {
    if (apiKey.isEmpty) return false;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/models?key=$apiKey'),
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
        Uri.parse('$baseUrl/models?key=$apiKey'),
      );

      if (response.statusCode != 200) {
        return availableModels;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final models = data['models'] as List<dynamic>? ?? [];
      return models
          .map((m) => (m['name'] as String).replaceFirst('models/', ''))
          .where((name) => name.startsWith('gemini'))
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
    // Convert messages to Gemini format
    final contents = <Map<String, dynamic>>[];

    for (final message in messages) {
      contents.add({
        'role': message.role == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': message.content}
        ],
      });
    }

    final body = <String, dynamic>{
      'contents': contents,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
        'topP': 0.95,
        'topK': 40,
      },
    };

    // Add system instruction if provided
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      body['systemInstruction'] = {
        'parts': [
          {'text': systemPrompt}
        ],
      };
    }

    final response = await http.post(
      Uri.parse('$baseUrl/models/$model:generateContent?key=$apiKey'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw GeminiException(
        error['error']?['message'] ?? 'Request failed: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    // Check for blocked content
    if (data['promptFeedback']?['blockReason'] != null) {
      throw GeminiException(
        'Content blocked: ${data['promptFeedback']['blockReason']}',
        response.body,
      );
    }

    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw GeminiException('No response from model', response.body);
    }

    final content = candidates[0]['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      throw GeminiException('Empty response from model', response.body);
    }

    return parts[0]['text'] as String;
  }

  /// Stream a chat completion request
  Stream<String> chatStream({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async* {
    // Convert messages to Gemini format
    final contents = <Map<String, dynamic>>[];

    for (final message in messages) {
      contents.add({
        'role': message.role == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': message.content}
        ],
      });
    }

    final body = <String, dynamic>{
      'contents': contents,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
        'topP': 0.95,
        'topK': 40,
      },
    };

    // Add system instruction if provided
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      body['systemInstruction'] = {
        'parts': [
          {'text': systemPrompt}
        ],
      };
    }

    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/models/$model:streamGenerateContent?key=$apiKey&alt=sse'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode(body);

    final streamedResponse = await http.Client().send(request);

    await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
      // Parse SSE format
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6).trim();
          if (jsonStr.isNotEmpty) {
            try {
              final data = jsonDecode(jsonStr) as Map<String, dynamic>;
              final candidates = data['candidates'] as List<dynamic>?;
              if (candidates != null && candidates.isNotEmpty) {
                final content = candidates[0]['content'] as Map<String, dynamic>?;
                final parts = content?['parts'] as List<dynamic>?;
                if (parts != null && parts.isNotEmpty) {
                  final text = parts[0]['text'] as String?;
                  if (text != null && text.isNotEmpty) {
                    yield text;
                  }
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

/// Chat message for Gemini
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

/// Gemini API exception
class GeminiException implements Exception {
  const GeminiException(this.message, [this.body]);

  final String message;
  final String? body;

  @override
  String toString() => 'GeminiException: $message';
}
