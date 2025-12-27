import 'package:flutter/material.dart';
import '../models/app_context.dart';

/// Analyzes current app context and provides intelligent suggestions
class ContextAnalyzer {
  static final ContextAnalyzer instance = ContextAnalyzer._();
  ContextAnalyzer._();

  AppContext? _currentContext;
  final List<AISuggestion> _suggestions = [];

  AppContext? get currentContext => _currentContext;
  List<AISuggestion> get suggestions => List.unmodifiable(_suggestions);

  /// Update current context
  void updateContext(AppContext context) {
    _currentContext = context;
    _analyzeSuggestions();
  }

  /// Analyze and generate suggestions based on context
  void _analyzeSuggestions() {
    _suggestions.clear();

    if (_currentContext == null) return;

    final context = _currentContext!;

    // Dashboard suggestions
    if (context.currentScreen == 'Dashboard') {
      _suggestions.addAll(_getDashboardSuggestions(context));
    }

    // Projects suggestions
    if (context.currentScreen == 'Projects') {
      _suggestions.addAll(_getProjectsSuggestions(context));
    }

    // Docker suggestions
    if (context.currentScreen == 'Docker') {
      _suggestions.addAll(_getDockerSuggestions(context));
    }

    // Terminal suggestions
    if (context.currentScreen == 'Terminal') {
      _suggestions.addAll(_getTerminalSuggestions(context));
    }

    // File Manager suggestions
    if (context.currentScreen == 'FileManager') {
      _suggestions.addAll(_getFileManagerSuggestions(context));
    }

    // AI Assistant suggestions
    if (context.currentScreen == 'AIAssistant') {
      _suggestions.addAll(_getAIAssistantSuggestions(context));
    }

    // General suggestions (always available)
    _suggestions.addAll(_getGeneralSuggestions(context));
  }

  List<AISuggestion> _getDashboardSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'create-first-project',
        title: 'Stwórz swój pierwszy projekt',
        description:
            'Rozpocznij pracę tworząc nowy projekt. Możesz wybrać między WordPress, Laravel, React i wieloma innymi.',
        icon: Icons.add_circle,
        color: Colors.blue,
        priority: SuggestionPriority.high,
        type: SuggestionType.tutorial,
        route: '/projects',
        keywords: ['projekt', 'nowy', 'create', 'start'],
      ),
      AISuggestion(
        id: 'explore-docker',
        title: 'Zarządzaj kontenerami Docker',
        description:
            'Sprawdź status swoich kontenerów, uruchom lub zatrzymaj usługi.',
        icon: Icons.dns,
        color: Colors.purple,
        priority: SuggestionPriority.medium,
        route: '/docker',
        keywords: ['docker', 'kontenery', 'containers'],
      ),
      AISuggestion(
        id: 'open-terminal',
        title: 'Otwórz terminal',
        description:
            'Szybki dostęp do terminala. Naciśnij Ctrl+` lub kliknij ikonę.',
        icon: Icons.terminal,
        color: Colors.green,
        priority: SuggestionPriority.low,
        keywords: ['terminal', 'konsola', 'cmd'],
      ),
    ];
  }

  List<AISuggestion> _getProjectsSuggestions(AppContext context) {
    final projectCount = (context.screenData['projectCount'] as int?) ?? 0;
    final hasProjects = projectCount > 0;

    if (!hasProjects) {
      return [
        AISuggestion(
          id: 'create-project-guide',
          title: 'Jak stworzyć projekt?',
          description:
              'Kliknij przycisk "New Project", wybierz typ (WordPress, Laravel, React) i podaj nazwę. PM Stack automatycznie skonfiguruje środowisko.',
          icon: Icons.help_outline,
          color: Colors.orange,
          priority: SuggestionPriority.high,
          type: SuggestionType.tutorial,
          keywords: ['projekt', 'help', 'pomoc'],
        ),
      ];
    }

    return [
      AISuggestion(
        id: 'project-actions',
        title: 'Akcje projektu',
        description:
            'Kliknij prawym na projekt aby zobaczyć dostępne akcje: start, stop, restart, otwórz w edytorze.',
        icon: Icons.settings,
        color: Colors.blue,
        priority: SuggestionPriority.medium,
        type: SuggestionType.tip,
        keywords: ['akcje', 'actions', 'menu'],
      ),
    ];
  }

  List<AISuggestion> _getDockerSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'docker-status',
        title: 'Status kontenerów',
        description:
            'Zielony indicator = działa, Szary = zatrzymany. Kliknij kontener aby zobaczyć szczegóły i logi.',
        icon: Icons.info_outline,
        color: Colors.blue,
        priority: SuggestionPriority.medium,
        type: SuggestionType.tip,
        keywords: ['docker', 'status', 'kontenery'],
      ),
      AISuggestion(
        id: 'docker-logs',
        title: 'Sprawdź logi',
        description:
            'Masz problem z kontenerem? Sprawdź logi aby zobaczyć co poszło nie tak.',
        icon: Icons.article,
        color: Colors.orange,
        priority: SuggestionPriority.medium,
        keywords: ['logi', 'logs', 'błędy'],
      ),
    ];
  }

  List<AISuggestion> _getTerminalSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'terminal-shortcuts',
        title: 'Skróty terminala',
        description:
            'Ctrl+C = przerwij, Ctrl+L = wyczyść, Tab = autocomplete, ↑↓ = historia komend.',
        icon: Icons.keyboard,
        color: Colors.green,
        priority: SuggestionPriority.low,
        type: SuggestionType.tip,
        keywords: ['shortcuts', 'skróty', 'klawisze'],
      ),
    ];
  }

  List<AISuggestion> _getFileManagerSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'file-navigation',
        title: 'Nawigacja plików',
        description:
            'Lewy panel = drzewo folderów, Środkowy = lista plików, Prawy = podgląd/edytor.',
        icon: Icons.folder_open,
        color: Colors.blue,
        priority: SuggestionPriority.medium,
        type: SuggestionType.tip,
        keywords: ['pliki', 'files', 'nawigacja'],
      ),
    ];
  }

  List<AISuggestion> _getAIAssistantSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'ai-commands',
        title: 'Zapytaj AI o pomoc',
        description:
            'Możesz zapytać: "Jak stworzyć projekt?", "Pokaż mi tutorial Docker", "Co to jest PM Stack?"',
        icon: Icons.chat,
        color: Colors.purple,
        priority: SuggestionPriority.high,
        type: SuggestionType.feature,
        keywords: ['ai', 'pomoc', 'chat'],
      ),
    ];
  }

  List<AISuggestion> _getGeneralSuggestions(AppContext context) {
    return [
      AISuggestion(
        id: 'command-palette',
        title: 'Command Palette (Ctrl+P)',
        description:
            'Szybko nawiguj po aplikacji. Wpisz nazwę ekranu i naciśnij Enter.',
        icon: Icons.search,
        color: Colors.blue,
        priority: SuggestionPriority.low,
        keywords: ['search', 'palette', 'ctrl+p'],
      ),
    ];
  }

  /// Get suggestions by priority
  List<AISuggestion> getSuggestionsByPriority(SuggestionPriority priority) {
    return _suggestions.where((s) => s.priority == priority).toList();
  }

  /// Search suggestions by keyword
  List<AISuggestion> searchSuggestions(String query) {
    final lowerQuery = query.toLowerCase();
    return _suggestions.where((s) {
      return s.title.toLowerCase().contains(lowerQuery) ||
          s.description.toLowerCase().contains(lowerQuery) ||
          s.keywords.any((k) => k.toLowerCase().contains(lowerQuery));
    }).toList();
  }
}
