import 'lm_studio_service.dart' as lm;
import 'openai_service.dart' as openai;
import 'claude_service.dart' as claude;
import 'groq_service.dart' as groq;
import 'gemini_service.dart' as gemini;

/// AI provider types
enum AIProvider {
  lmStudio('LM Studio', 'Local LLM server'),
  openai('OpenAI', 'GPT-4o and GPT models'),
  claude('Claude', 'Anthropic Claude API'),
  groq('Groq', 'Ultra-fast inference'),
  gemini('Gemini', 'Google Gemini API');

  const AIProvider(this.label, this.description);
  final String label;
  final String description;
}

/// Unified AI service that supports multiple providers
class AIService {
  AIService({
    required this.provider,
    this.lmStudioUrl,
    this.lmStudioModel,
    this.openaiApiKey,
    this.openaiModel,
    this.claudeApiKey,
    this.claudeModel,
    this.groqApiKey,
    this.groqModel,
    this.geminiApiKey,
    this.geminiModel,
  });

  final AIProvider provider;

  // LM Studio settings
  final String? lmStudioUrl;
  final String? lmStudioModel;

  // OpenAI settings
  final String? openaiApiKey;
  final String? openaiModel;

  // Claude settings
  final String? claudeApiKey;
  final String? claudeModel;

  // Groq settings
  final String? groqApiKey;
  final String? groqModel;

  // Gemini settings
  final String? geminiApiKey;
  final String? geminiModel;

  // Service instances (lazy initialized)
  lm.LMStudioService? _lmStudioService;
  openai.OpenAIService? _openaiService;
  claude.ClaudeService? _claudeService;
  groq.GroqService? _groqService;
  gemini.GeminiService? _geminiService;

  lm.LMStudioService get _lmStudio {
    _lmStudioService ??= lm.LMStudioService(
      baseUrl: lmStudioUrl ?? 'http://localhost:1234',
      model: lmStudioModel,
    );
    return _lmStudioService!;
  }

  openai.OpenAIService get _openai {
    _openaiService ??= openai.OpenAIService(
      apiKey: openaiApiKey ?? '',
      model: openaiModel ?? 'gpt-4o',
    );
    return _openaiService!;
  }

  claude.ClaudeService get _claude {
    _claudeService ??= claude.ClaudeService(
      apiKey: claudeApiKey ?? '',
      model: claudeModel ?? 'claude-sonnet-4-20250514',
    );
    return _claudeService!;
  }

  groq.GroqService get _groq {
    _groqService ??= groq.GroqService(
      apiKey: groqApiKey ?? '',
      model: groqModel ?? 'llama-3.3-70b-versatile',
    );
    return _groqService!;
  }

  gemini.GeminiService get _gemini {
    _geminiService ??= gemini.GeminiService(
      apiKey: geminiApiKey ?? '',
      model: geminiModel ?? 'gemini-2.0-flash',
    );
    return _geminiService!;
  }

  /// Test connection to the current provider
  Future<bool> testConnection() async {
    switch (provider) {
      case AIProvider.lmStudio:
        return await _lmStudio.testConnection();
      case AIProvider.openai:
        return await _openai.testConnection();
      case AIProvider.claude:
        return await _claude.testConnection();
      case AIProvider.groq:
        return await _groq.testConnection();
      case AIProvider.gemini:
        return await _gemini.testConnection();
    }
  }

  /// Send a chat message
  Future<String> chat({
    required List<AIMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) async {
    switch (provider) {
      case AIProvider.lmStudio:
        return await _lmStudio.chat(
          messages: messages.map((m) => lm.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.openai:
        return await _openai.chat(
          messages: messages.map((m) => openai.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.claude:
        return await _claude.chat(
          messages: messages.map((m) => claude.ChatMessage(
            role: m.role == 'system' ? 'user' : m.role, // Claude doesn't use system in messages
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.groq:
        return await _groq.chat(
          messages: messages.map((m) => groq.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.gemini:
        return await _gemini.chat(
          messages: messages.map((m) => gemini.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );
    }
  }

  /// Stream a chat response
  Stream<String> chatStream({
    required List<AIMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 4096,
  }) {
    switch (provider) {
      case AIProvider.lmStudio:
        return _lmStudio.chatStream(
          messages: messages.map((m) => lm.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.openai:
        return _openai.chatStream(
          messages: messages.map((m) => openai.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.claude:
        return _claude.chatStream(
          messages: messages.map((m) => claude.ChatMessage(
            role: m.role == 'system' ? 'user' : m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.groq:
        return _groq.chatStream(
          messages: messages.map((m) => groq.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );

      case AIProvider.gemini:
        return _gemini.chatStream(
          messages: messages.map((m) => gemini.ChatMessage(
            role: m.role,
            content: m.content,
          )).toList(),
          systemPrompt: systemPrompt,
          temperature: temperature,
          maxTokens: maxTokens,
        );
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
${projectContext != null ? 'Project context:\n$projectContext' : ''}

Guidelines:
- Write clean, well-documented code
- Follow best practices and conventions for the language
- Include necessary imports/dependencies
- Handle errors appropriately
- Output ONLY the code, no explanations unless asked
''';

    final userMessage = existingCode != null
        ? 'Existing code:\n```\n$existingCode\n```\n\nRequest: $prompt'
        : prompt;

    return await chat(
      messages: [AIMessage.user(userMessage)],
      systemPrompt: systemPrompt,
      maxTokens: 8192,
    );
  }

  /// Generate file from template based on project analysis
  Future<String> generateFromTemplate({
    required String templateDescription,
    required String fileName,
    required List<String> existingFiles,
    String? projectStructure,
  }) async {
    final systemPrompt = '''
You are a code generator that creates new files matching the style and patterns of an existing project.

Project Structure:
${projectStructure ?? 'Not provided'}

Existing files in project:
${existingFiles.take(20).join('\n')}

Your task:
1. Analyze the project's coding style and patterns
2. Generate a new file that fits naturally into this project
3. Follow the same naming conventions, import styles, and code organization
4. Output ONLY the file content, ready to save
''';

    return await chat(
      messages: [AIMessage.user('''
Create a new file: $fileName

Description: $templateDescription

Generate the complete file content that matches this project's style.
''')],
      systemPrompt: systemPrompt,
      maxTokens: 8192,
    );
  }

  /// Explain code
  Future<String> explainCode({
    required String code,
    String? language,
  }) async {
    return await chat(
      messages: [AIMessage.user('''
Explain this ${language ?? ''} code:

```${language ?? ''}
$code
```

Provide a clear, concise explanation of what this code does.
''')],
      systemPrompt: 'You are a helpful programming tutor. Explain code clearly and concisely.',
    );
  }

  /// Refactor code
  Future<String> refactorCode({
    required String code,
    String? language,
    String? instructions,
  }) async {
    return await chat(
      messages: [AIMessage.user('''
Refactor this ${language ?? ''} code:

```${language ?? ''}
$code
```

${instructions ?? 'Improve readability, performance, and follow best practices.'}

Output only the refactored code.
''')],
      systemPrompt: 'You are an expert code refactoring assistant. Output clean, improved code.',
      maxTokens: 8192,
    );
  }

  /// Fix code issues
  Future<String> fixCode({
    required String code,
    required String error,
    String? language,
  }) async {
    return await chat(
      messages: [AIMessage.user('''
Fix this ${language ?? ''} code that has an error:

```${language ?? ''}
$code
```

Error: $error

Output the fixed code.
''')],
      systemPrompt: 'You are a debugging expert. Fix code issues and output corrected code.',
      maxTokens: 8192,
    );
  }
}

/// Unified AI message
class AIMessage {
  const AIMessage({
    required this.role,
    required this.content,
    this.timestamp,
  });

  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime? timestamp;

  factory AIMessage.user(String content) => AIMessage(
        role: 'user',
        content: content,
        timestamp: DateTime.now(),
      );

  factory AIMessage.assistant(String content) => AIMessage(
        role: 'assistant',
        content: content,
        timestamp: DateTime.now(),
      );

  factory AIMessage.system(String content) => AIMessage(
        role: 'system',
        content: content,
      );

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'timestamp': timestamp?.toIso8601String(),
      };

  factory AIMessage.fromJson(Map<String, dynamic> json) => AIMessage(
        role: json['role'] as String,
        content: json['content'] as String,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : null,
      );
}
