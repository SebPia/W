import 'package:flutter/material.dart';
import '../models/app_context.dart';

/// Manages interactive tutorials
class TutorialManager {
  static final TutorialManager instance = TutorialManager._();
  TutorialManager._();

  final Map<String, List<TutorialStep>> _tutorials = {};
  TutorialStep? _currentStep;
  int _currentStepIndex = 0;
  String? _currentTutorialId;
  VoidCallback? _onTutorialComplete;

  bool get isTutorialActive => _currentTutorialId != null;
  TutorialStep? get currentStep => _currentStep;
  int get currentStepIndex => _currentStepIndex;
  int get totalSteps => _currentTutorialId != null
      ? (_tutorials[_currentTutorialId]?.length ?? 0)
      : 0;

  TutorialManager() {
    _initializeTutorials();
  }

  void _initializeTutorials() {
    // First Project Tutorial
    _tutorials['first-project'] = [
      TutorialStep(
        id: 'first-project-1',
        title: 'Witaj w PM Stack!',
        description:
            'Stwórzmy razem Twój pierwszy projekt. To łatwiejsze niż myślisz!',
      ),
      TutorialStep(
        id: 'first-project-2',
        title: 'Przejdź do Projects',
        description:
            'Kliknij ikonę Projects w menu po lewej stronie lub naciśnij Ctrl+P i wpisz "projects".',
        targetWidget: 'projects-nav-button',
      ),
      TutorialStep(
        id: 'first-project-3',
        title: 'Kliknij New Project',
        description:
            'Znajdziesz przycisk "New Project" w górnym prawym rogu ekranu.',
        targetWidget: 'new-project-button',
      ),
      TutorialStep(
        id: 'first-project-4',
        title: 'Wybierz typ projektu',
        description:
            'Masz do wyboru: WordPress (blog/strona), Laravel (backend API), React (frontend app), i więcej!',
      ),
      TutorialStep(
        id: 'first-project-5',
        title: 'Podaj nazwę',
        description:
            'Wpisz nazwę projektu, np. "moj-blog" lub "test-app". Bez spacji!',
      ),
      TutorialStep(
        id: 'first-project-6',
        title: 'Kliknij Create',
        description:
            'PM Stack automatycznie skonfiguruje Docker, bazę danych, i wszystko co potrzebne. Zaczekaj chwilę...',
      ),
      TutorialStep(
        id: 'first-project-7',
        title: 'Gotowe! 🎉',
        description:
            'Twój projekt jest gotowy! Możesz go teraz uruchomić klikając Start. URL: http://nazwa-projektu.local',
      ),
    ];

    // Docker Tutorial
    _tutorials['docker-basics'] = [
      TutorialStep(
        id: 'docker-1',
        title: 'Co to jest Docker?',
        description:
            'Docker to narzędzie do uruchamiania aplikacji w izolowanych kontenerach. Każdy kontener to osobne środowisko.',
      ),
      TutorialStep(
        id: 'docker-2',
        title: 'Lista kontenerów',
        description:
            'Przejdź do zakładki Docker aby zobaczyć wszystkie kontenery. Każdy projekt ma swoje kontenery (PHP, MySQL, Nginx).',
        targetWidget: 'docker-nav-button',
      ),
      TutorialStep(
        id: 'docker-3',
        title: 'Status kontenera',
        description:
            'Zielony indicator = kontener działa. Szary = zatrzymany. Możesz kliknąć aby zobaczyć szczegóły.',
      ),
      TutorialStep(
        id: 'docker-4',
        title: 'Zarządzanie',
        description:
            'Przyciski akcji: ▶ Start, ⏹ Stop, ↻ Restart, 🗑 Delete. Kliknij "View Logs" aby zobaczyć co się dzieje.',
      ),
      TutorialStep(
        id: 'docker-5',
        title: 'Sprawdzanie logów',
        description:
            'Logi to najlepszy sposób na debugowanie. Jeśli coś nie działa, zawsze sprawdź logi!',
      ),
    ];

    // Terminal Tutorial
    _tutorials['terminal-basics'] = [
      TutorialStep(
        id: 'terminal-1',
        title: 'Wbudowany Terminal',
        description:
            'PM Stack ma wbudowany terminal Linux/Bash. Nie musisz przełączać się między aplikacjami!',
      ),
      TutorialStep(
        id: 'terminal-2',
        title: 'Otwórz terminal',
        description:
            'Naciśnij Ctrl+` (backtick) aby pokazać/ukryć terminal. Lub kliknij ikonę terminala.',
        targetWidget: 'terminal-toggle',
      ),
      TutorialStep(
        id: 'terminal-3',
        title: 'Multiple tabs',
        description:
            'Kliknij + aby otworzyć nowy tab. Możesz mieć wiele terminali jednocześnie!',
      ),
      TutorialStep(
        id: 'terminal-4',
        title: 'Historia komend',
        description:
            'Użyj strzałek ↑↓ aby przeglądać poprzednie komendy. Ctrl+R aby szukać w historii.',
      ),
      TutorialStep(
        id: 'terminal-5',
        title: 'Copy/Paste',
        description:
            'Ctrl+Shift+C = kopiuj, Ctrl+Shift+V = wklej. Zwykły Ctrl+C przerywa komendę!',
      ),
    ];

    // Command Palette Tutorial
    _tutorials['command-palette'] = [
      TutorialStep(
        id: 'palette-1',
        title: 'Command Palette',
        description:
            'Najszybszy sposób na nawigację po aplikacji. Inspirowany VS Code!',
      ),
      TutorialStep(
        id: 'palette-2',
        title: 'Otwórz paletę',
        description: 'Naciśnij Ctrl+P lub kliknij ikonę lupy w górnym menu.',
        targetWidget: 'command-palette-button',
      ),
      TutorialStep(
        id: 'palette-3',
        title: 'Szukaj',
        description:
            'Wpisz nazwę ekranu np. "docker", "projects", "terminal". Możesz też szukać komend i akcji.',
      ),
      TutorialStep(
        id: 'palette-4',
        title: 'Nawiguj',
        description:
            'Użyj ↑↓ aby się poruszać, Enter aby wybrać. Escape aby zamknąć.',
      ),
    ];

    // AI Assistant Tutorial
    _tutorials['ai-assistant'] = [
      TutorialStep(
        id: 'ai-1',
        title: 'AI Asystent',
        description:
            'Twój osobisty przewodnik po PM Stack. Zawsze gotowy pomóc!',
      ),
      TutorialStep(
        id: 'ai-2',
        title: 'Otwórz asystenta',
        description:
            'Kliknij fioletowy przycisk "AI Pomoc" w prawym dolnym rogu lub naciśnij Ctrl+/.',
      ),
      TutorialStep(
        id: 'ai-3',
        title: 'Zadawaj pytania',
        description:
            'Możesz zapytać: "Jak stworzyć projekt?", "Co to jest Docker?", "Pomóż mi z terminalem".',
      ),
      TutorialStep(
        id: 'ai-4',
        title: 'Sugestie',
        description:
            'AI automatycznie pokazuje sugestie bazując na tym co robisz. Zobacz zakładkę "Sugestie".',
      ),
      TutorialStep(
        id: 'ai-5',
        title: 'Tutoriale',
        description:
            'Zakładka "Tutorial" zawiera krok-po-kroku przewodniki dla każdej funkcji.',
      ),
    ];
  }

  /// Start tutorial
  void startTutorial(String tutorialId, {VoidCallback? onComplete}) {
    if (!_tutorials.containsKey(tutorialId)) {
      debugPrint('Tutorial $tutorialId not found');
      return;
    }

    _currentTutorialId = tutorialId;
    _currentStepIndex = 0;
    _currentStep = _tutorials[tutorialId]![0];
    _onTutorialComplete = onComplete;
  }

  /// Next step
  void nextStep() {
    if (_currentTutorialId == null) return;

    final steps = _tutorials[_currentTutorialId]!;
    _currentStep?.onComplete?.call();

    if (_currentStepIndex < steps.length - 1) {
      _currentStepIndex++;
      _currentStep = steps[_currentStepIndex];
    } else {
      completeTutorial();
    }
  }

  /// Previous step
  void previousStep() {
    if (_currentTutorialId == null || _currentStepIndex == 0) return;

    _currentStepIndex--;
    _currentStep = _tutorials[_currentTutorialId]![_currentStepIndex];
  }

  /// Complete tutorial
  void completeTutorial() {
    _onTutorialComplete?.call();
    _currentTutorialId = null;
    _currentStep = null;
    _currentStepIndex = 0;
    _onTutorialComplete = null;
  }

  /// Cancel tutorial
  void cancelTutorial() {
    _currentTutorialId = null;
    _currentStep = null;
    _currentStepIndex = 0;
    _onTutorialComplete = null;
  }

  /// Get available tutorials
  List<String> getAvailableTutorials() {
    return _tutorials.keys.toList();
  }

  /// Get tutorial info
  Map<String, dynamic> getTutorialInfo(String tutorialId) {
    if (!_tutorials.containsKey(tutorialId)) return {};

    final steps = _tutorials[tutorialId]!;
    return {
      'id': tutorialId,
      'title': steps.first.title,
      'description': steps.first.description,
      'stepCount': steps.length,
    };
  }
}
