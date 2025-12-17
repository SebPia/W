import 'dart:convert';
import 'package:http/http.dart' as http;

/// Claude API service (Anthropic)
class ClaudeService {
  ClaudeService({
    required this.apiKey,
    this.model = 'claude-sonnet-4-20250514',
  });

  final String apiKey;
  final String model;

  static const String baseUrl = 'https://api.anthropic.com/v1';
  static const String apiVersion = '2023-06-01';

  /// Available Claude models
  static const List<String> availableModels = [
    'claude-sonnet-4-20250514',
    'claude-opus-4-20250514',
    'claude-3-5-sonnet-20241022',
    'claude-3-5-haiku-20241022',
  ];

  /// Test connection to Claude API
  Future<bool> testConnection() async {
    if (apiKey.isEmpty) return false;

    try {
      // Simple message to test the API
      final response = await chat(
        messages: [ChatMessage.user('Hi')],
        maxTokens: 10,
      );
      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Send a chat completion request
  Future<String> chat({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async {
    final requestMessages = messages.map((m) => {
      'role': m.role,
      'content': m.content,
    }).toList();

    final body = <String, dynamic>{
      'model': model,
      'messages': requestMessages,
      'max_tokens': maxTokens,
      'temperature': temperature,
    };

    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      body['system'] = systemPrompt;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/messages'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': apiVersion,
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw ClaudeException(
        error['error']?['message'] ?? 'Request failed: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['content'] as List<dynamic>?;

    if (content == null || content.isEmpty) {
      throw ClaudeException('No response from Claude', response.body);
    }

    // Extract text from content blocks
    final textBlocks = content
        .where((block) => block['type'] == 'text')
        .map((block) => block['text'] as String)
        .join('');

    return textBlocks;
  }

  /// Stream a chat completion request
  Stream<String> chatStream({
    required List<ChatMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async* {
    final requestMessages = messages.map((m) => {
      'role': m.role,
      'content': m.content,
    }).toList();

    final body = <String, dynamic>{
      'model': model,
      'messages': requestMessages,
      'max_tokens': maxTokens,
      'temperature': temperature,
      'stream': true,
    };

    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      body['system'] = systemPrompt;
    }

    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/messages'),
    );
    request.headers['Content-Type'] = 'application/json';
    request.headers['x-api-key'] = apiKey;
    request.headers['anthropic-version'] = apiVersion;
    request.body = jsonEncode(body);

    final streamedResponse = await http.Client().send(request);

    await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
      // Parse SSE format
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6).trim();
          if (jsonStr.isEmpty || jsonStr == '[DONE]') continue;

          try {
            final data = jsonDecode(jsonStr) as Map<String, dynamic>;
            final type = data['type'] as String?;

            if (type == 'content_block_delta') {
              final delta = data['delta'] as Map<String, dynamic>?;
              final text = delta?['text'] as String?;
              if (text != null && text.isNotEmpty) {
                yield text;
              }
            }
          } catch (e) {
            // Skip invalid JSON
          }
        }
      }
    }
  }

  /// Generate code based on context
  Future<String> generateCode({
    required String prompt,
    String? language,
    String? existingCode,
    String? projectContext,
  }) async {
    final systemPrompt = '''
You are an expert software developer. Generate high-quality, production-ready code.
${language != null ? 'Language: $language' : ''}
${projectContext != null ? 'Project context: $projectContext' : ''}

Guidelines:
- Write clean, well-documented code
- Follow best practices and conventions
- Include necessary imports
- Add helpful comments where appropriate
- Handle edge cases and errors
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

/// Chat message for Claude
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.timestamp,
  });

  final String role; // 'user' or 'assistant'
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

/// Claude API exception
class ClaudeException implements Exception {
  const ClaudeException(this.message, [this.body]);

  final String message;
  final String? body;

  @override
  String toString() => 'ClaudeException: $message';
}
