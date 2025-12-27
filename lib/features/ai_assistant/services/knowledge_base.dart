import 'package:flutter/material.dart';
import '../models/app_context.dart';

/// Knowledge base about the entire application
class AppKnowledgeBase {
  static final AppKnowledgeBase instance = AppKnowledgeBase._();
  AppKnowledgeBase._();

  final Map<String, ScreenHelp> _screenHelp = {};

  AppKnowledgeBase() {
    _initializeKnowledge();
  }

  void _initializeKnowledge() {
    // Dashboard
    _screenHelp['dashboard'] = ScreenHelp(
      screenName: 'Dashboard',
      title: 'Panel główny PM Stack',
      description:
          'Centralny panel zarządzania wszystkimi projektami, usługami i narzędziami developerskimi.',
      features: [
        FeatureExplanation(
          name: 'System Performance',
          description: 'Monitoring zasobów systemowych w czasie rzeczywistym',
          icon: Icons.speed,
          howToUse:
              'Widget po prawej stronie pokazuje użycie CPU, RAM i dysku. Odświeża się co 2 sekundy.',
          examples: [
            'Sprawdź czy system nie jest przeciążony',
            'Monitoruj wydajność podczas pracy'
          ],
        ),
        FeatureExplanation(
          name: 'Recent Activity',
          description: 'Historia ostatnich operacji',
          icon: Icons.history,
          howToUse:
              'Lista pokazuje ostatnie akcje: utworzone projekty, uruchomione kontenery, wykonane komendy.',
          examples: [
            'Zobacz co ostatnio robiłeś',
            'Szybki dostęp do ostatnich projektów'
          ],
        ),
        FeatureExplanation(
          name: 'Quick Actions',
          description: 'Szybkie akcje do najczęściej używanych funkcji',
          icon: Icons.flash_on,
          howToUse:
              'Kliknij przyciski Start/Stop/Restart aby zarządzać całym stack-iem.',
          examples: [
            'Uruchom wszystkie usługi jednym kliknięciem',
            'Zatrzymaj stack przed zamknięciem komputera'
          ],
        ),
      ],
      tips: [
        'Używaj Ctrl+P aby szybko nawigować między ekranami',
        'Command Palette (ikona lupy) pomaga znaleźć dowolną funkcję',
        'Notifications Center pokazuje ważne powiadomienia',
      ],
      quickStart: [
        TutorialStep(
          id: 'dashboard-1',
          title: 'Witaj w PM Stack!',
          description:
              'To jest główny panel aplikacji. Stąd możesz zarządzać wszystkimi swoimi projektami.',
        ),
        TutorialStep(
          id: 'dashboard-2',
          title: 'Twoje projekty',
          description:
              'Sekcja "Popular Services" pokazuje najczęściej używane narzędzia. Kliknij aby otworzyć.',
        ),
        TutorialStep(
          id: 'dashboard-3',
          title: 'Monitoring systemu',
          description:
              'Widget "System Performance" pokazuje użycie zasobów. Upewnij się że masz wystarczająco RAM.',
        ),
      ],
    );

    // Projects
    _screenHelp['projects'] = ScreenHelp(
      screenName: 'Projects',
      title: 'Zarządzanie projektami',
      description:
          'Twórz, zarządzaj i monitoruj wszystkie swoje projekty developerskie w jednym miejscu.',
      features: [
        FeatureExplanation(
          name: 'Tworzenie projektu',
          description: 'Szybkie tworzenie nowych projektów z różnych szablonów',
          icon: Icons.add,
          howToUse:
              'Kliknij "New Project", wybierz typ (WordPress, Laravel, React, etc.), podaj nazwę i ścieżkę.',
          examples: [
            'WordPress blog - wybierz WordPress, podaj nazwę, gotowe!',
            'React app - wybierz React, PM Stack skonfiguruje webpack, babel, etc.',
          ],
        ),
        FeatureExplanation(
          name: 'Status projektów',
          description: 'Sprawdź który projekt działa, a który jest zatrzymany',
          icon: Icons.circle,
          howToUse:
              'Zielony punkt = działa, Szary punkt = zatrzymany. Kliknij projekt aby zobaczyć szczegóły.',
          examples: [
            'Szybko zobacz które projekty są aktywne',
            'Zatrzymaj nieużywane projekty aby oszczędzić zasoby'
          ],
        ),
        FeatureExplanation(
          name: 'Akcje projektu',
          description: 'Zarządzaj projektem przez menu kontekstowe',
          icon: Icons.more_vert,
          howToUse:
              'Kliknij prawym przyciskiem na projekt lub kliknij ikonę ⋮ aby zobaczyć menu.',
          examples: [
            'Start/Stop - uruchom lub zatrzymaj projekt',
            'Open in Editor - otwórz w VS Code',
            'View Logs - zobacz logi projektu',
            'Delete - usuń projekt (z potwierdzeniem)',
          ],
        ),
      ],
      tips: [
        'Możesz mieć wiele projektów tego samego typu',
        'Każdy projekt ma swoją izolowaną bazę danych',
        'URL projektu = http://nazwa-projektu.local',
        'Backup projektu przed większymi zmianami',
      ],
    );

    // Docker
    _screenHelp['docker'] = ScreenHelp(
      screenName: 'Docker',
      title: 'Zarządzanie kontenerami Docker',
      description:
          'Pełna kontrola nad kontenerami, obrazami i sieciami Docker.',
      features: [
        FeatureExplanation(
          name: 'Lista kontenerów',
          description: 'Wszystkie Twoje kontenery Docker w jednym miejscu',
          icon: Icons.view_list,
          howToUse:
              'Karta "Containers" pokazuje wszystkie kontenery. Zielony = działa, Szary = zatrzymany.',
          examples: [
            'Sprawdź status MySQL kontenera',
            'Zobacz ile zasobów używa kontener'
          ],
        ),
        FeatureExplanation(
          name: 'Zarządzanie kontenerem',
          description: 'Start, stop, restart, remove kontenerów',
          icon: Icons.settings,
          howToUse:
              'Przyciski akcji przy każdym kontenerze. Start ▶, Stop ⏹, Restart ↻, Delete 🗑.',
          examples: [
            'Restart kontenera gdy coś nie działa',
            'Stop nieużywanego kontenera',
            'Remove starych kontenerów',
          ],
        ),
        FeatureExplanation(
          name: 'Logi kontenerów',
          description: 'Podgląd logów w czasie rzeczywistym',
          icon: Icons.article,
          howToUse:
              'Kliknij kontener i wybierz "View Logs". Możesz filtrować i szukać w logach.',
          examples: [
            'Debuguj błędy aplikacji',
            'Zobacz co się dzieje wewnątrz kontenera'
          ],
        ),
      ],
      tips: [
        'Docker musi być zainstalowany i uruchomiony',
        'Regularnie czyść nieużywane obrazy (docker system prune)',
        'Logi mogą być duże - używaj filtrów',
      ],
    );

    // Terminal
    _screenHelp['terminal'] = ScreenHelp(
      screenName: 'Terminal',
      title: 'Zintegrowany terminal',
      description: 'Pełnoprawny terminal Linux/Bash wbudowany w aplikację.',
      features: [
        FeatureExplanation(
          name: 'Multiple tabs',
          description: 'Otwórz wiele terminali jednocześnie',
          icon: Icons.tab,
          howToUse: 'Kliknij + aby dodać nowy tab. Kliknij X aby zamknąć.',
          examples: [
            'Server w jednym tabie, logi w drugim',
            'Różne projekty w różnych tabach'
          ],
        ),
        FeatureExplanation(
          name: 'Historia komend',
          description: 'Przeglądaj poprzednio wykonane komendy',
          icon: Icons.history,
          howToUse:
              'Użyj strzałek ↑↓ aby przeglądać historię. Ctrl+R aby szukać w historii.',
          examples: [
            'Szybko uruchom ponownie poprzednią komendę',
            'Znajdź komendę z wczoraj'
          ],
        ),
        FeatureExplanation(
          name: 'Copy/Paste',
          description: 'Kopiuj i wklej tekst',
          icon: Icons.content_copy,
          howToUse:
              'Ctrl+Shift+C = kopiuj, Ctrl+Shift+V = wklej. Zwykły Ctrl+C przerywa komendę.',
          examples: ['Skopiuj output komendy', 'Wklej długą komendę'],
        ),
      ],
      tips: [
        'Ctrl+C przerywa działającą komendę',
        'Ctrl+L czyści ekran',
        'Tab autocomplete działa jak w zwykłym terminalu',
        'Możesz przeciągać pliki do terminala',
      ],
    );

    // Add more screens...
  }

  /// Get help for specific screen
  ScreenHelp? getScreenHelp(String screenName) {
    return _screenHelp[screenName.toLowerCase()];
  }

  /// Search knowledge base
  List<FeatureExplanation> searchFeatures(String query) {
    final results = <FeatureExplanation>[];
    final lowerQuery = query.toLowerCase();

    for (final help in _screenHelp.values) {
      for (final feature in help.features) {
        if (feature.name.toLowerCase().contains(lowerQuery) ||
            feature.description.toLowerCase().contains(lowerQuery) ||
            feature.howToUse.toLowerCase().contains(lowerQuery)) {
          results.add(feature);
        }
      }
    }

    return results;
  }

  /// Get all tips
  List<String> getAllTips() {
    final tips = <String>[];
    for (final help in _screenHelp.values) {
      tips.addAll(help.tips);
    }
    return tips;
  }

  /// Answer common questions
  String? answerQuestion(String question) {
    final lowerQuestion = question.toLowerCase();

    if (lowerQuestion.contains('jak') && lowerQuestion.contains('projekt')) {
      return 'Aby stworzyć projekt: 1) Przejdź do Projects, 2) Kliknij "New Project", 3) Wybierz typ (WordPress, Laravel, etc.), 4) Podaj nazwę, 5) Kliknij Create. PM Stack automatycznie skonfiguruje wszystko!';
    }

    if (lowerQuestion.contains('docker')) {
      return 'Docker to platforma do uruchamiania aplikacji w kontenerach. W PM Stack możesz zarządzać kontenerami przez zakładkę Docker - start, stop, restart, view logs. Każdy projekt ma swoje kontenery (np. MySQL, PHP, Nginx).';
    }

    if (lowerQuestion.contains('terminal')) {
      return 'Terminal to wbudowana konsola Linux/Bash. Możesz wykonywać dowolne komendy, masz dostęp do historii (↑↓), autocomplete (Tab) i możesz otwierać wiele tabów. Skrót: Ctrl+` aby pokazać/ukryć.';
    }

    if (lowerQuestion.contains('ctrl+p') ||
        lowerQuestion.contains('command palette')) {
      return 'Command Palette (Ctrl+P) to szybki sposób nawigacji. Wpisz nazwę ekranu i naciśnij Enter aby tam przejść. Możesz też szukać komend i funkcji.';
    }

    if (lowerQuestion.contains('pm stack')) {
      return 'PM Stack to kompleksowe środowisko do zarządzania projektami developerskimi. Łączy w sobie Docker, Git, terminal, edytor plików, bazy danych i AI asystenta. Wszystko w jednej aplikacji!';
    }

    return null;
  }
}
