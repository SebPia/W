import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../plugins/ai/services/ai_service.dart';
import '../../services/error_logger.dart';

/// Message in the companion chat
class CompanionMessage {
  const CompanionMessage({
    required this.content,
    required this.isUser,
    this.timestamp,
  });

  final String content;
  final bool isUser;
  final DateTime? timestamp;
}

/// Action that can be taken from a suggestion
class SuggestionAction {
  const SuggestionAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
}

/// A suggestion from the AI companion
class CompanionSuggestion {
  const CompanionSuggestion({
    required this.id,
    required this.title,
    required this.message,
    this.icon = Icons.lightbulb_outline,
    this.actions = const [],
    this.context,
  });

  final String id;
  final String title;
  final String message;
  final IconData icon;
  final List<SuggestionAction> actions;
  final Map<String, dynamic>? context;
}

/// Context type being tracked
enum ContextType { code, file, terminal, git, error, navigation }

/// Current context information
class CompanionContext {
  const CompanionContext({
    required this.type,
    required this.data,
    this.timestamp,
  });

  final ContextType type;
  final Map<String, dynamic> data;
  final DateTime? timestamp;
}

/// State of the AI companion
class AICompanionState {
  const AICompanionState({
    this.messages = const [],
    this.currentSuggestion,
    this.currentContext,
    this.isLoading = false,
    this.isConnected = true,
  });

  final List<CompanionMessage> messages;
  final CompanionSuggestion? currentSuggestion;
  final CompanionContext? currentContext;
  final bool isLoading;
  final bool isConnected;

  bool get hasSuggestion => currentSuggestion != null;

  AICompanionState copyWith({
    List<CompanionMessage>? messages,
    CompanionSuggestion? currentSuggestion,
    CompanionContext? currentContext,
    bool? isLoading,
    bool? isConnected,
    bool clearSuggestion = false,
  }) {
    return AICompanionState(
      messages: messages ?? this.messages,
      currentSuggestion: clearSuggestion
          ? null
          : (currentSuggestion ?? this.currentSuggestion),
      currentContext: currentContext ?? this.currentContext,
      isLoading: isLoading ?? this.isLoading,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

/// Learned preference from user
class LearnedPreference {
  const LearnedPreference({
    required this.id,
    required this.pattern,
    required this.action,
    required this.learnedAt,
  });

  final String id;
  final String pattern;
  final String action;
  final DateTime learnedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'pattern': pattern,
    'action': action,
    'learnedAt': learnedAt.toIso8601String(),
  };

  factory LearnedPreference.fromJson(Map<String, dynamic> json) {
    return LearnedPreference(
      id: json['id'] as String,
      pattern: json['pattern'] as String,
      action: json['action'] as String,
      learnedAt: DateTime.parse(json['learnedAt'] as String),
    );
  }
}

/// AI Companion Service - tracks context and provides suggestions
class AICompanionService extends StateNotifier<AICompanionState> {
  AICompanionService._() : super(const AICompanionState());

  static final instance = AICompanionService._();

  final _notificationController =
      StreamController<CompanionSuggestion>.broadcast();
  Stream<CompanionSuggestion> get notificationStream =>
      _notificationController.stream;

  final List<LearnedPreference> _learnedPreferences = [];
  final List<CompanionContext> _contextHistory = [];

  AIService? _aiService;

  /// Initialize with AI service
  void initialize(AIService service) {
    _aiService = service;
  }

  /// Update current context
  void updateContext(ContextType type, Map<String, dynamic> data) {
    final context = CompanionContext(
      type: type,
      data: data,
      timestamp: DateTime.now(),
    );

    _contextHistory.add(context);
    if (_contextHistory.length > 50) {
      _contextHistory.removeAt(0);
    }

    state = state.copyWith(currentContext: context);

    // Analyze context and maybe generate suggestion
    _analyzeContext(context);
  }

  /// Analyze context and generate suggestions
  void _analyzeContext(CompanionContext context) {
    // Check for patterns that might warrant a suggestion
    switch (context.type) {
      case ContextType.code:
        _analyzeCodeContext(context.data);
        break;
      case ContextType.error:
        _analyzeErrorContext(context.data);
        break;
      case ContextType.file:
        _analyzeFileContext(context.data);
        break;
      case ContextType.git:
        _analyzeGitContext(context.data);
        break;
      case ContextType.terminal:
        _analyzeTerminalContext(context.data);
        break;
      case ContextType.navigation:
        // No suggestions for navigation
        break;
    }
  }

  void _analyzeCodeContext(Map<String, dynamic> data) {
    final code = data['code'] as String? ?? '';
    final fileName = data['fileName'] as String? ?? '';
    final language = data['language'] as String? ?? '';

    // Detect patterns that might need suggestions
    if (code.contains('TODO') || code.contains('FIXME')) {
      _showSuggestion(
        CompanionSuggestion(
          id: 'todo-detected',
          title: 'TODO Found',
          message:
              'I noticed a TODO comment in your code. Would you like me to help implement it?',
          icon: Icons.check_circle_outline,
          actions: [
            SuggestionAction(
              label: 'Help implement',
              isPrimary: true,
              onPressed: () => _helpWithTodo(code),
            ),
            SuggestionAction(label: 'Ignore', onPressed: dismissSuggestion),
          ],
        ),
      );
    }

    // Detect missing error handling
    if ((language == 'dart' ||
            language == 'typescript' ||
            language == 'javascript') &&
        code.contains('async') &&
        !code.contains('try') &&
        !code.contains('catch')) {
      _showSuggestion(
        CompanionSuggestion(
          id: 'missing-try-catch',
          title: 'Missing Error Handling',
          message:
              'This async code doesn\'t have try/catch. Should I add error handling?',
          icon: Icons.warning_amber_rounded,
          actions: [
            SuggestionAction(
              label: 'Add try/catch',
              isPrimary: true,
              onPressed: () => _addErrorHandling(code, fileName),
            ),
          ],
        ),
      );
    }
  }

  void _analyzeErrorContext(Map<String, dynamic> data) {
    final error = data['error'] as String? ?? '';
    final stackTrace = data['stackTrace'] as String?;

    // Log the error
    ErrorLogger.instance.error(
      error,
      category: 'APP_ERROR',
      stackTrace: stackTrace != null ? StackTrace.fromString(stackTrace) : null,
      context: data,
    );

    _showSuggestion(
      CompanionSuggestion(
        id: 'error-detected',
        title: 'Error Detected',
        message:
            'I see an error: "${_truncate(error, 100)}". Want me to help debug it?',
        icon: Icons.bug_report_rounded,
        actions: [
          SuggestionAction(
            label: 'Help fix',
            isPrimary: true,
            onPressed: () => _helpFixError(error, stackTrace),
          ),
          SuggestionAction(
            label: 'Explain error',
            onPressed: () => _explainError(error),
          ),
        ],
      ),
    );
  }

  void _analyzeFileContext(Map<String, dynamic> data) {
    final fileName = data['fileName'] as String? ?? '';
    final isNew = data['isNew'] as bool? ?? false;

    if (isNew) {
      final extension = fileName.split('.').last;
      _showSuggestion(
        CompanionSuggestion(
          id: 'new-file',
          title: 'New File Created',
          message:
              'I can help you set up this $extension file with boilerplate code.',
          icon: Icons.note_add_rounded,
          actions: [
            SuggestionAction(
              label: 'Add boilerplate',
              isPrimary: true,
              onPressed: () => _addBoilerplate(fileName, extension),
            ),
          ],
        ),
      );
    }
  }

  void _analyzeGitContext(Map<String, dynamic> data) {
    final action = data['action'] as String? ?? '';
    final changes = data['changes'] as int? ?? 0;

    if (action == 'staged' && changes > 0) {
      _showSuggestion(
        CompanionSuggestion(
          id: 'suggest-commit-message',
          title: 'Ready to Commit',
          message:
              'You have $changes staged changes. Want me to suggest a commit message?',
          icon: Icons.commit_rounded,
          actions: [
            SuggestionAction(
              label: 'Suggest message',
              isPrimary: true,
              onPressed: () => _suggestCommitMessage(),
            ),
          ],
        ),
      );
    }
  }

  void _analyzeTerminalContext(Map<String, dynamic> data) {
    final command = data['command'] as String? ?? '';
    final exitCode = data['exitCode'] as int?;

    if (exitCode != null && exitCode != 0) {
      _showSuggestion(
        CompanionSuggestion(
          id: 'command-failed',
          title: 'Command Failed',
          message: 'The command "$command" failed. Need help troubleshooting?',
          icon: Icons.terminal_rounded,
          actions: [
            SuggestionAction(
              label: 'Help fix',
              isPrimary: true,
              onPressed: () => _helpWithCommand(command, exitCode),
            ),
          ],
        ),
      );
    }
  }

  void _showSuggestion(CompanionSuggestion suggestion) {
    // Check if we've learned to skip this type of suggestion
    final shouldSkip = _learnedPreferences.any(
      (p) => p.pattern == suggestion.id && p.action == 'skip',
    );
    if (shouldSkip) return;

    state = state.copyWith(currentSuggestion: suggestion);
    _notificationController.add(suggestion);
  }

  /// Dismiss current suggestion
  void dismissSuggestion() {
    state = state.copyWith(clearSuggestion: true);
  }

  /// Report an error to the AI companion and log it
  void reportError(
    String error, {
    String category = 'ERROR',
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    // Log to error logger
    ErrorLogger.instance.error(
      error,
      category: category,
      stackTrace: stackTrace,
      context: context,
    );

    // Also update context so AI companion knows about it
    updateContext(ContextType.error, {
      'error': error,
      'stackTrace': stackTrace?.toString(),
      'category': category,
      ...?context,
    });
  }

  /// Report a warning to the AI companion
  void reportWarning(
    String warning, {
    String category = 'WARNING',
    Map<String, dynamic>? context,
  }) {
    ErrorLogger.instance.warning(warning, category: category, context: context);
  }

  /// Learn from a suggestion interaction
  void learnFromSuggestion(CompanionSuggestion suggestion) {
    _learnedPreferences.add(
      LearnedPreference(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        pattern: suggestion.id,
        action: 'remember',
        learnedAt: DateTime.now(),
      ),
    );

    // Show confirmation
    _addAssistantMessage('Got it! I\'ll remember this preference.');
    dismissSuggestion();
  }

  /// Send a message to the companion
  Future<void> sendMessage(String text) async {
    // Add user message
    final userMessage = CompanionMessage(
      content: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    try {
      if (_aiService == null) {
        _addAssistantMessage(
          'AI service is not connected. Please check your settings.',
        );
        return;
      }

      // Build context for the AI
      final contextInfo = _buildContextInfo();

      final response = await _aiService!.chat(
        messages: [AIMessage.user(text)],
        systemPrompt:
            '''You are a helpful AI companion embedded in a development IDE.
You have access to the user's current context:
$contextInfo

Be concise, friendly, and proactive. Offer specific help based on what you can see.
If you notice opportunities to help, mention them briefly.''',
        maxTokens: 1024,
      );

      _addAssistantMessage(response);
    } catch (e) {
      _addAssistantMessage('Sorry, I encountered an error: ${e.toString()}');
    }
  }

  void _addAssistantMessage(String content) {
    final message = CompanionMessage(
      content: content,
      isUser: false,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, message],
      isLoading: false,
    );
  }

  String _buildContextInfo() {
    if (_contextHistory.isEmpty) return 'No context available yet.';

    final recent = _contextHistory.reversed.take(5);
    final buffer = StringBuffer();

    for (final ctx in recent) {
      buffer.writeln('- ${ctx.type.name}: ${_summarizeContext(ctx.data)}');
    }

    return buffer.toString();
  }

  String _summarizeContext(Map<String, dynamic> data) {
    if (data.containsKey('fileName')) return 'File: ${data['fileName']}';
    if (data.containsKey('error')) {
      return 'Error: ${_truncate(data['error'] as String, 50)}';
    }
    if (data.containsKey('command')) return 'Command: ${data['command']}';
    return data.toString();
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Action handlers
  void _helpWithTodo(String code) {
    sendMessage('Help me implement the TODO in this code:\n```\n$code\n```');
  }

  void _addErrorHandling(String code, String fileName) {
    sendMessage(
      'Add proper try/catch error handling to this code:\n```\n$code\n```',
    );
  }

  void _helpFixError(String error, String? stackTrace) {
    var message = 'Help me fix this error: $error';
    if (stackTrace != null) {
      message += '\n\nStack trace:\n$stackTrace';
    }
    sendMessage(message);
  }

  void _explainError(String error) {
    sendMessage('Explain this error and what might cause it: $error');
  }

  void _addBoilerplate(String fileName, String extension) {
    sendMessage(
      'Generate boilerplate code for a new $extension file named $fileName',
    );
  }

  void _suggestCommitMessage() {
    sendMessage('Suggest a commit message for my staged changes');
  }

  void _helpWithCommand(String command, int exitCode) {
    sendMessage(
      'The command "$command" failed with exit code $exitCode. Help me fix it.',
    );
  }

  /// Clear chat history
  void clearChat() {
    state = state.copyWith(messages: []);
  }

  @override
  void dispose() {
    _notificationController.close();
    super.dispose();
  }
}

/// Provider for AI companion state
final aiCompanionProvider =
    StateNotifierProvider<AICompanionService, AICompanionState>((ref) {
      return AICompanionService.instance;
    });
