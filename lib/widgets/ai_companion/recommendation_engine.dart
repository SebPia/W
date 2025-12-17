import '../../services/error_logger.dart';

/// Recommendation engine for AI companion
class RecommendationEngine {
  RecommendationEngine._();
  static final instance = RecommendationEngine._();

  /// Generate recommendations based on current logs
  List<String> generateRecommendations() {
    final recommendations = <String>[];
    final recentIssues = ErrorLogger.instance.getIssues(
      since: Duration(minutes: 10),
    );

    if (recentIssues.isEmpty) return [];

    // Analyze error patterns
    final errorMap = <String, int>{};
    for (final issue in recentIssues) {
      final key = issue.category;
      errorMap[key] = (errorMap[key] ?? 0) + 1;
    }

    // Rule 1: Too many errors from same category
    for (final entry in errorMap.entries) {
      if (entry.value >= 3) {
        recommendations.add(
          '🔍 Wiele błędów z ${entry.key} (${entry.value}). Sprawdź konfigurację.',
        );
      }
    }

    // Rule 2: Check for memory issues
    final memoryErrors = recentIssues
        .where((l) => l.message.toLowerCase().contains('memory'))
        .length;
    if (memoryErrors > 0) {
      recommendations.add(
        '💾 Możliwe problemy z pamięcią. Spróbuj zamknąć inne aplikacje.',
      );
    }

    // Rule 3: Check for connection issues
    final connErrors = recentIssues
        .where(
          (l) =>
              l.message.toLowerCase().contains('connect') ||
              l.message.toLowerCase().contains('timeout') ||
              l.message.toLowerCase().contains('socket'),
        )
        .length;
    if (connErrors > 0) {
      recommendations.add('🌐 Problem z połączeniem. Sprawdź dostęp do sieci.');
    }

    // Rule 4: Check for file issues
    final fileErrors = recentIssues
        .where(
          (l) =>
              l.message.toLowerCase().contains('file') ||
              l.message.toLowerCase().contains('path') ||
              l.message.toLowerCase().contains('directory'),
        )
        .length;
    if (fileErrors > 0) {
      recommendations.add(
        '📁 Problem z dostępem do pliku. Sprawdź uprawnienia.',
      );
    }

    // Rule 5: Check for parsing/format issues
    final parseErrors = recentIssues
        .where(
          (l) =>
              l.message.toLowerCase().contains('parse') ||
              l.message.toLowerCase().contains('format') ||
              l.message.toLowerCase().contains('invalid') ||
              l.message.toLowerCase().contains('json'),
        )
        .length;
    if (parseErrors > 0) {
      recommendations.add(
        '📋 Problem z formatem danych. Sprawdź strukturę pliku.',
      );
    }

    // Rule 6: Critical errors
    final critical = recentIssues
        .where((l) => l.level == LogLevel.critical)
        .length;
    if (critical > 0) {
      recommendations.add(
        '⚠️  Krytyczne błędy wykryte! Przejrzyj dziennik zdarzeń.',
      );
    }

    // Rule 7: Pattern detection - repeated same error
    if (recentIssues.length >= 5) {
      final msgs = recentIssues.map((e) => e.message).toList();
      final first = msgs.first;
      final repeated = msgs.where((m) => m == first).length;
      if (repeated >= 3) {
        recommendations.add(
          '🔄 Ten sam błąd powtarza się. Rozważ restart aplikacji.',
        );
      }
    }

    return recommendations;
  }

  /// Get action suggestions for specific error
  List<String> getActionsForError(LogEntry error) {
    final actions = <String>[];
    final msg = error.message.toLowerCase();

    // Common fixes
    if (msg.contains('timeout')) {
      actions.addAll(['Zwiększ limit czasu', 'Sprawdź połączenie sieciowe']);
    }
    if (msg.contains('memory') || msg.contains('ram')) {
      actions.addAll([
        'Zwolnij pamięć',
        'Zamknij aplikacje w tle',
        'Zrestartuj aplikację',
      ]);
    }
    if (msg.contains('file') || msg.contains('path')) {
      actions.addAll([
        'Sprawdź uprawnienia pliku',
        'Sprawdź dostępność ścieżki',
      ]);
    }
    if (msg.contains('permission') || msg.contains('denied')) {
      actions.addAll(['Przyznaj uprawnienia', 'Uruchom z uprawnieniami admin']);
    }
    if (msg.contains('parse') || msg.contains('json')) {
      actions.addAll(['Sprawdź format JSON', 'Waliduj dane']);
    }
    if (msg.contains('connect') || msg.contains('refused')) {
      actions.addAll(['Sprawdź serwer', 'Sprawdzić port', 'Zrestartuj usługę']);
    }

    // Default actions
    if (actions.isEmpty) {
      actions.addAll([
        'Przejrzyj szczegóły błędu',
        'Skontaktuj się z supportem',
      ]);
    }

    return actions;
  }

  /// Get summary of current state
  String getSummary() {
    final recent = ErrorLogger.instance.getIssues(since: Duration(minutes: 5));
    if (recent.isEmpty) {
      return '✅ Wszystko działa prawidłowo!';
    }

    final errors = recent.where((e) => e.level == LogLevel.error).length;
    final warnings = recent.where((e) => e.level == LogLevel.warning).length;
    final critical = recent.where((e) => e.level == LogLevel.critical).length;

    final parts = <String>[];
    if (critical > 0) parts.add('$critical krytycznych');
    if (errors > 0) parts.add('$errors błędów');
    if (warnings > 0) parts.add('$warnings ostrzeżeń');

    return '⚠️  Wykryto: ${parts.join(', ')} w ostatnich 5 minutach';
  }

  /// Check if there are urgent issues
  bool hasUrgentIssues() {
    final recent = ErrorLogger.instance.getIssues(since: Duration(minutes: 2));
    return recent.any((e) => e.level == LogLevel.critical) ||
        recent.where((e) => e.level == LogLevel.error).length > 5;
  }
}
