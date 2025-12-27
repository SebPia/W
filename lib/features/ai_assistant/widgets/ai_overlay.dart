import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../models/app_context.dart';
import '../services/context_analyzer.dart';

/// AI Overlay that shows hints and suggestions over the app
class AIOverlay extends ConsumerStatefulWidget {
  final Widget child;

  const AIOverlay({super.key, required this.child});

  @override
  ConsumerState<AIOverlay> createState() => _AIOverlayState();
}

class _AIOverlayState extends ConsumerState<AIOverlay>
    with SingleTickerProviderStateMixin {
  bool _showOverlay = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleOverlay() {
    setState(() {
      _showOverlay = !_showOverlay;
      if (_showOverlay) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = ContextAnalyzer.instance.suggestions;

    return Stack(
      children: [
        widget.child,

        // AI Assistant Button (floating)
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _toggleOverlay,
            icon: Icon(_showOverlay ? Icons.close : Icons.psychology),
            label: Text(_showOverlay ? 'Zamknij' : 'AI Pomoc'),
            backgroundColor: Colors.purple,
          ),
        ),

        // Overlay panel
        if (_showOverlay)
          FadeTransition(
            opacity: _fadeAnimation,
            child: GestureDetector(
              onTap: () {}, // Prevent closing when clicking inside
              child: Container(
                color: Colors.black45,
                child: Center(
                  child: GestureDetector(
                    onTap: () {}, // Prevent closing
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: MediaQuery.of(context).size.height * 0.8,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.purple, Colors.deepPurple],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.psychology,
                                    color: Colors.white),
                                const SizedBox(width: 12),
                                const Text(
                                  'AI Asystent',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Colors.white),
                                  onPressed: _toggleOverlay,
                                ),
                              ],
                            ),
                          ),

                          // Content
                          Expanded(
                            child: DefaultTabController(
                              length: 3,
                              child: Column(
                                children: [
                                  const TabBar(
                                    tabs: [
                                      Tab(
                                          icon: Icon(Icons.lightbulb),
                                          text: 'Sugestie'),
                                      Tab(
                                          icon: Icon(Icons.school),
                                          text: 'Tutorial'),
                                      Tab(
                                          icon: Icon(Icons.help),
                                          text: 'Pomoc'),
                                    ],
                                  ),
                                  Expanded(
                                    child: TabBarView(
                                      children: [
                                        _buildSuggestionsTab(suggestions),
                                        _buildTutorialTab(),
                                        _buildHelpTab(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSuggestionsTab(List<AISuggestion> suggestions) {
    if (suggestions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text('Wszystko działa! Nie mam sugestii w tym momencie.'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return _SuggestionCard(suggestion: suggestion);
      },
    );
  }

  Widget _buildTutorialTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _TutorialCard(
          title: 'Jak stworzyć pierwszy projekt?',
          description: 'Kompletny przewodnik krok po kroku',
          icon: Icons.add_circle,
          color: Colors.blue,
          steps: const [
            'Przejdź do zakładki Projects',
            'Kliknij przycisk "New Project"',
            'Wybierz typ projektu (WordPress, Laravel, etc.)',
            'Podaj nazwę projektu',
            'Kliknij Create - gotowe!',
          ],
        ),
        const SizedBox(height: 16),
        _TutorialCard(
          title: 'Zarządzanie kontenerami Docker',
          description: 'Naucz się używać Docker w PM Stack',
          icon: Icons.dns,
          color: Colors.purple,
          steps: const [
            'Otwórz zakładkę Docker',
            'Zobacz listę kontenerów',
            'Kliknij kontener aby zobaczyć szczegóły',
            'Użyj przycisków Start/Stop/Restart',
            'Sprawdź logi klikając "View Logs"',
          ],
        ),
        const SizedBox(height: 16),
        _TutorialCard(
          title: 'Praca z terminalem',
          description: 'Wszystko o wbudowanym terminalu',
          icon: Icons.terminal,
          color: Colors.green,
          steps: const [
            'Naciśnij Ctrl+` aby pokazać terminal',
            'Kliknij + aby otworzyć nowy tab',
            'Używaj ↑↓ aby przeglądać historię',
            'Ctrl+Shift+C/V do kopiowania',
            'Przeciągnij pliki do terminala',
          ],
        ),
      ],
    );
  }

  Widget _buildHelpTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HelpSection(
          icon: Icons.question_answer,
          title: 'Często zadawane pytania',
          items: const [
            'Jak stworzyć projekt? - Przejdź do Projects > New Project',
            'Jak sprawdzić logi? - Docker > kliknij kontener > View Logs',
            'Jak otworzyć terminal? - Naciśnij Ctrl+`',
            'Jak używać Command Palette? - Naciśnij Ctrl+P',
          ],
        ),
        const SizedBox(height: 16),
        _HelpSection(
          icon: Icons.keyboard,
          title: 'Skróty klawiszowe',
          items: const [
            'Ctrl+P - Command Palette',
            'Ctrl+` - Toggle Terminal',
            'Ctrl+Shift+C - Kopiuj (terminal)',
            'Ctrl+Shift+V - Wklej (terminal)',
            'Ctrl+/ - Toggle AI Assistant',
          ],
        ),
        const SizedBox(height: 16),
        _HelpSection(
          icon: Icons.tips_and_updates,
          title: 'Wskazówki',
          items: const [
            'Regularnie sprawdzaj logi kontenerów',
            'Używaj Command Palette do szybkiej nawigacji',
            'Backup projektów przed większymi zmianami',
            'Zatrzymuj nieużywane kontenery aby oszczędzić zasoby',
            'AI Asystent zawsze chętnie pomoże!',
          ],
        ),
      ],
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final AISuggestion suggestion;

  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: suggestion.color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(suggestion.icon, color: suggestion.color),
        ),
        title: Text(
          suggestion.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(suggestion.description),
        trailing: Icon(
          _getPriorityIcon(suggestion.priority),
          color: _getPriorityColor(suggestion.priority),
        ),
        onTap: () {
          if (suggestion.action != null) {
            suggestion.action!();
          }
        },
      ),
    );
  }

  IconData _getPriorityIcon(SuggestionPriority priority) {
    switch (priority) {
      case SuggestionPriority.critical:
        return Icons.warning;
      case SuggestionPriority.high:
        return Icons.priority_high;
      case SuggestionPriority.medium:
        return Icons.info;
      case SuggestionPriority.low:
        return Icons.info_outline;
    }
  }

  Color _getPriorityColor(SuggestionPriority priority) {
    switch (priority) {
      case SuggestionPriority.critical:
        return Colors.red;
      case SuggestionPriority.high:
        return Colors.orange;
      case SuggestionPriority.medium:
        return Colors.blue;
      case SuggestionPriority.low:
        return Colors.grey;
    }
  }
}

class _TutorialCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> steps;

  const _TutorialCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: steps.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(entry.value)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;

  const _HelpSection({
    required this.icon,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(child: Text(item)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
