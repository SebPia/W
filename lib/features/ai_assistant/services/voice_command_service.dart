import 'package:flutter/foundation.dart';

/// Voice Command Service for hands-free control
class VoiceCommandService {
  static final VoiceCommandService instance = VoiceCommandService._();
  VoiceCommandService._();

  bool _isListening = false;
  bool _isEnabled = false;
  final List<VoiceCommand> _commands = [];
  VoidCallback? _onCommandRecognized;

  bool get isListening => _isListening;
  bool get isEnabled => _isEnabled;

  VoiceCommandService() {
    _initializeCommands();
  }

  void _initializeCommands() {
    _commands.addAll([
      // Navigation commands
      VoiceCommand(
        patterns: ['otwórz dashboard', 'open dashboard', 'pokaż dashboard'],
        action: VoiceAction.navigate,
        parameter: '/dashboard',
        description: 'Przejdź do Dashboard',
      ),
      VoiceCommand(
        patterns: ['otwórz projekty', 'open projects', 'pokaż projekty'],
        action: VoiceAction.navigate,
        parameter: '/projects',
        description: 'Przejdź do Projects',
      ),
      VoiceCommand(
        patterns: ['otwórz docker', 'open docker', 'pokaż docker'],
        action: VoiceAction.navigate,
        parameter: '/docker',
        description: 'Przejdź do Docker',
      ),
      VoiceCommand(
        patterns: ['otwórz terminal', 'open terminal', 'pokaż terminal'],
        action: VoiceAction.navigate,
        parameter: '/terminal',
        description: 'Otwórz Terminal',
      ),

      // Project commands
      VoiceCommand(
        patterns: [
          'stwórz projekt',
          'create project',
          'nowy projekt',
          'new project'
        ],
        action: VoiceAction.createProject,
        description: 'Utwórz nowy projekt',
      ),
      VoiceCommand(
        patterns: ['uruchom projekt', 'start project', 'włącz projekt'],
        action: VoiceAction.startProject,
        description: 'Uruchom wybrany projekt',
      ),
      VoiceCommand(
        patterns: ['zatrzymaj projekt', 'stop project', 'wyłącz projekt'],
        action: VoiceAction.stopProject,
        description: 'Zatrzymaj wybrany projekt',
      ),

      // Docker commands
      VoiceCommand(
        patterns: ['pokaż kontenery', 'show containers', 'lista kontenerów'],
        action: VoiceAction.listContainers,
        description: 'Wyświetl listę kontenerów',
      ),
      VoiceCommand(
        patterns: ['uruchom kontener', 'start container'],
        action: VoiceAction.startContainer,
        description: 'Uruchom kontener',
      ),
      VoiceCommand(
        patterns: ['zatrzymaj kontener', 'stop container'],
        action: VoiceAction.stopContainer,
        description: 'Zatrzymaj kontener',
      ),
      VoiceCommand(
        patterns: ['pokaż logi', 'show logs', 'wyświetl logi'],
        action: VoiceAction.showLogs,
        description: 'Pokaż logi kontenera',
      ),

      // AI Assistant commands
      VoiceCommand(
        patterns: ['pomoc', 'help', 'asystent', 'assistant'],
        action: VoiceAction.openAssistant,
        description: 'Otwórz AI Asystenta',
      ),
      VoiceCommand(
        patterns: ['tutorial', 'pokaż tutorial', 'show tutorial'],
        action: VoiceAction.startTutorial,
        description: 'Uruchom tutorial',
      ),
      VoiceCommand(
        patterns: ['zamknij', 'close', 'wyjdź', 'exit'],
        action: VoiceAction.close,
        description: 'Zamknij aktualny dialog',
      ),

      // System commands
      VoiceCommand(
        patterns: ['odśwież', 'refresh', 'reload'],
        action: VoiceAction.refresh,
        description: 'Odśwież aktualny widok',
      ),
      VoiceCommand(
        patterns: ['ustawienia', 'settings', 'konfiguracja'],
        action: VoiceAction.navigate,
        parameter: '/settings',
        description: 'Otwórz ustawienia',
      ),
      VoiceCommand(
        patterns: ['wyszukaj', 'search', 'znajdź', 'find'],
        action: VoiceAction.search,
        description: 'Otwórz wyszukiwanie',
      ),

      // Quick actions
      VoiceCommand(
        patterns: ['statystyki', 'statistics', 'stats'],
        action: VoiceAction.showStatistics,
        description: 'Pokaż statystyki systemu',
      ),
      VoiceCommand(
        patterns: ['powiadomienia', 'notifications'],
        action: VoiceAction.showNotifications,
        description: 'Pokaż powiadomienia',
      ),
    ]);
  }

  /// Start listening for voice commands
  Future<void> startListening() async {
    if (!_isEnabled) {
      debugPrint('[VoiceCommandService] Service not enabled');
      return;
    }

    _isListening = true;
    debugPrint('[VoiceCommandService] Started listening...');

    // TODO: Integrate with speech_to_text package
    // For now, simulate voice recognition
    await Future.delayed(const Duration(seconds: 2));

    // Simulate recognized command
    final mockCommand = _commands.first;
    _processCommand(mockCommand);

    _isListening = false;
  }

  /// Stop listening
  void stopListening() {
    _isListening = false;
    debugPrint('[VoiceCommandService] Stopped listening');
  }

  /// Enable/disable voice commands
  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    debugPrint('[VoiceCommandService] ${enabled ? "Enabled" : "Disabled"}');
  }

  /// Process recognized voice command
  void _processCommand(VoiceCommand command) {
    debugPrint('[VoiceCommandService] Processing: ${command.description}');
    _onCommandRecognized?.call();
    // Command execution will be handled by UI layer
  }

  /// Set callback for command recognition
  void setCommandRecognizedCallback(VoidCallback callback) {
    _onCommandRecognized = callback;
  }

  /// Get all available commands
  List<VoiceCommand> getAvailableCommands() {
    return List.unmodifiable(_commands);
  }

  /// Get commands by category
  List<VoiceCommand> getCommandsByAction(VoiceAction action) {
    return _commands.where((cmd) => cmd.action == action).toList();
  }

  /// Test voice command (for development)
  Future<VoiceCommand?> testCommand(String text) async {
    final lowerText = text.toLowerCase();

    for (final command in _commands) {
      for (final pattern in command.patterns) {
        if (lowerText.contains(pattern.toLowerCase())) {
          _processCommand(command);
          return command;
        }
      }
    }

    return null;
  }

  /// Get command suggestions based on context
  List<String> getContextualSuggestions(String currentScreen) {
    final suggestions = <String>[];

    switch (currentScreen) {
      case 'Dashboard':
        suggestions.addAll([
          'Otwórz projekty',
          'Pokaż Docker',
          'Uruchom tutorial',
        ]);
        break;
      case 'Projects':
        suggestions.addAll([
          'Stwórz projekt',
          'Uruchom projekt',
          'Zatrzymaj projekt',
        ]);
        break;
      case 'Docker':
        suggestions.addAll([
          'Pokaż kontenery',
          'Uruchom kontener',
          'Pokaż logi',
        ]);
        break;
      default:
        suggestions.addAll([
          'Pomoc',
          'Otwórz dashboard',
          'Wyszukaj',
        ]);
    }

    return suggestions;
  }
}

/// Voice command model
class VoiceCommand {
  final List<String> patterns;
  final VoiceAction action;
  final String? parameter;
  final String description;

  const VoiceCommand({
    required this.patterns,
    required this.action,
    this.parameter,
    required this.description,
  });
}

/// Voice action types
enum VoiceAction {
  navigate,
  createProject,
  startProject,
  stopProject,
  listContainers,
  startContainer,
  stopContainer,
  showLogs,
  openAssistant,
  startTutorial,
  close,
  refresh,
  search,
  showStatistics,
  showNotifications,
}

/// Voice recognition result
class VoiceRecognitionResult {
  final String text;
  final double confidence;
  final VoiceCommand? matchedCommand;

  const VoiceRecognitionResult({
    required this.text,
    required this.confidence,
    this.matchedCommand,
  });
}

/// Text-to-Speech Service
class TextToSpeechService {
  static final TextToSpeechService instance = TextToSpeechService._();
  TextToSpeechService._();

  bool _isEnabled = false;
  double _speechRate = 1.0;
  double _pitch = 1.0;
  String _language = 'pl-PL';

  bool get isEnabled => _isEnabled;

  /// Speak text
  Future<void> speak(String text) async {
    if (!_isEnabled) return;

    debugPrint('[TTS] Speaking: $text');
    // TODO: Integrate with flutter_tts package
    await Future.delayed(Duration(milliseconds: text.length * 50));
  }

  /// Stop speaking
  Future<void> stop() async {
    debugPrint('[TTS] Stopped');
  }

  /// Set speech rate (0.5 - 2.0)
  void setSpeechRate(double rate) {
    _speechRate = rate.clamp(0.5, 2.0);
  }

  /// Set pitch (0.5 - 2.0)
  void setPitch(double pitch) {
    _pitch = pitch.clamp(0.5, 2.0);
  }

  /// Set language
  void setLanguage(String language) {
    _language = language;
  }

  /// Enable/disable TTS
  void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  /// Get available languages
  List<String> getAvailableLanguages() {
    return ['pl-PL', 'en-US', 'de-DE', 'fr-FR', 'es-ES'];
  }
}
