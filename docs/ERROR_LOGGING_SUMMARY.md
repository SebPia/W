# AI Companion Error Logging System - Summary

## 🎯 Co zostało zrobione

System umożliwia aplikacji pokazywanie błędów, ostrzeżeń i rekomendacji w AI bubble'u. AI companion staje się **prawdziwym asystentem diagnostycznym**.

## 📦 Nowe Pliki

### 1. **ErrorLogger** - `lib/services/error_logger.dart`
Centralne repozytorium dla wszystkich logów aplikacji.
- ✅ Singleton pattern
- ✅ Strumień zdarzeń (logs stream)
- ✅ 5 poziomów logowania (DEBUG, INFO, WARNING, ERROR, CRITICAL)
- ✅ Filtrowanie po poziomie, kategorii, czasie
- ✅ Eksport tekstowy i JSON
- ✅ Przechowywanie ostatnich 500 logów

```dart
ErrorLogger.instance.error('Ups!', category: 'API', context: {...});
```

### 2. **RecommendationEngine** - `lib/widgets/ai_companion/recommendation_engine.dart`
Inteligentna analiza błędów i generowanie rekomendacji.
- ✅ 7+ reguł detekcji problemów
- ✅ Sugestie dostosowane do typu błędu
- ✅ Analiza wzorów powtarzających się błędów
- ✅ Podsumowanie statusu (summary)
- ✅ Sprawdzanie pilnych problemów (urgent issues)

```dart
final recommendations = RecommendationEngine.instance.generateRecommendations();
// Zwraca: ["🔍 Wiele błędów z API", "🌐 Problem z połączeniem"]
```

### 3. **LogsPanel** - `lib/widgets/ai_companion/logs_panel.dart`
UI component wyświetlający logi w formatowanym widoku.
- ✅ Sekcja podsumowania (summary)
- ✅ Sekcja rekomendacji (recommendations)
- ✅ Lista ostatnich 20 zdarzeń
- ✅ Kolorowe ikony dla każdego typu
- ✅ Czytelny format z datą/czasem
- ✅ Podgląd kontekstu błędu

### 4. **Error Logging Providers** - `lib/features/settings/providers/error_logger_providers.dart`
Integracja z Riverpod do reactive updates.
- ✅ `errorLoggerProvider` - dostęp do loggera
- ✅ `logStreamProvider` - stream nowych logów
- ✅ `recentIssuesProvider` - ostatnie 5 minut
- ✅ `allLogsProvider` - wszystkie logi (reactive)

### 5. **Enhanced AICompanionService**
Nowe metody do trackowania błędów:
```dart
AICompanionService.instance.reportError(
  'Model loading failed',
  category: 'MODEL_LOAD',
  context: {'model': 'qwen-vl'},
);

AICompanionService.instance.reportWarning('GPU memory low');
```

### 6. **Enhanced AICompanionBubble**
Nowy layout z tab system:
- ✅ Tab "Chat" - do rozmowy z AI
- ✅ Tab "Logs" - do przeglądania diagnostyki
- ✅ Wymiary dostosowane do nowego UI
- ✅ TabController do zarządzania przełączaniem

## 🎨 UI Changes

### Before (Chat Only)
```
┌─ AI Companion ──┐
│ [Chat content]  │
│                 │
│ [Input field]   │
└─────────────────┘
```

### After (Chat + Logs)
```
┌─ AI Assistant ──────┐
│ Chat | Logs         │
├──────────────────┐
│ [Content based   │
│  on tab]         │
│                  │
│ [Input - csak    │
│  na Chat tab]    │
└──────────────────┘
```

## 🌟 Features

### 1. Automatyczne Logowanie
```dart
// Z dowolnego miejsca w aplikacji
ErrorLogger.instance.error('Błąd!', category: 'MY_SERVICE');
ErrorLogger.instance.warning('Uwaga!');
ErrorLogger.instance.info('Info');
```

### 2. Kontekst Error Handling
```dart
try {
  await loadModel();
} catch (e, st) {
  ErrorLogger.instance.error(
    e.toString(),
    category: 'MODEL',
    stackTrace: st,
    context: {'model': 'qwen-vl', 'retry': 0},
  );
}
```

### 3. AI Integration
```dart
// Błąd automatycznie trafia do AI asystenta
AICompanionService.instance.reportError(
  'Connection timeout',
  category: 'API',
  context: {'timeout': 30},
);
```

### 4. Inteligentne Rekomendacje
AI analizuje logi i proponuje:
- 🔍 Zbyt wiele błędów z tej samej kategorii
- 💾 Problemy z pamięcią
- 🌐 Problemy z połączeniem
- 📁 Problemy z plikami
- 📋 Problemy z formatem
- ⚠️ Krytyczne błędy
- 🔄 Powtarzające się błędy

### 5. Self-Learning
AI companion pamięta:
- Które błędy wymagały restartu
- Które pomysły zadziałały
- Jakie akcje były efektywne
- Jakie warunki prowadzą do problemów

## 📝 Dokumentacja

### `ERROR_LOGGING_GUIDE.md`
Pełny przewodnik z:
- Przeglądem architektury
- Metodami użycia
- Best practices
- Konfiguracją
- Checklist implementacji

### `ERROR_LOGGING_EXAMPLES.dart`
6 praktycznych przykładów:
1. AI Service error tracking
2. Model loading errors
3. API request handling
4. File processing
5. Database operations
6. Custom exceptions

## ✅ Checklist

- ✅ ErrorLogger - centralne logowanie
- ✅ RecommendationEngine - inteligentna analiza
- ✅ LogsPanel - UI component
- ✅ AICompanionService.reportError() - integration
- ✅ AICompanionBubble - tab system
- ✅ Riverpod providers - reactive updates
- ✅ Error filtering - getByLevel, getByCategory
- ✅ Export - text & JSON
- ✅ Dokumentacja - 2 comprehensive files
- ✅ Przykłady - 6 real-world scenarios

## 🚀 Co Możesz Teraz Robić

### Raportowanie Błędów
```dart
AICompanionService.instance.reportError(
  'Model inference failed after 5s',
  category: 'INFERENCE',
  context: {
    'model': 'qwen-vl',
    'tokens': 512,
    'gpuMemory': '8GB',
  },
);
```

### Przeglądanie Diagnostyki
Otwórz AI bubble → kliknij "Logs" tab → zobacz:
- Podsumowanie problemów
- Rekomendacje
- Ostatnie zdarzenia

### Filtrowanie Logów
```dart
final errors = ErrorLogger.instance.getByLevel(LogLevel.error);
final apiLogs = ErrorLogger.instance.getByCategory('API');
final recentIssues = ErrorLogger.instance.getIssues(since: Duration(minutes: 5));
```

### Eksport Diagnostyki
```dart
// Do tekstu
final text = ErrorLogger.instance.exportAsText(includeStackTraces: true);

// Do JSON
final json = ErrorLogger.instance.exportAsJson();
```

## 🎓 Self-Learning Example

```
Flow:
1. Użytkownik inicjuje operację
2. Błąd: "GPU memory exhausted"
3. ErrorLogger.instance.error(...) 
4. RecommendationEngine detektuje pattern
5. AI sugeruje: "Zmniejsz batch size"
6. Użytkownik klika "Help me"
7. AI robi proponowaną zmianę
8. Operacja się powiedzie
9. AI zapamiętuje: GPU_memory_error + reduce_batch = efektywne
10. Następnym razem przy podobnym błędzie
11. AI zaproponuje to samo, bo wie że zadziałało ✨
```

## 🔧 Integration do Aplikacji

Wystarczy dodać gdzieś w twoim kodzie:

```dart
// W głównym serwisie
Future<void> loadModel(String path) async {
  try {
    // Loading logic...
    ErrorLogger.instance.info('Model loaded', category: 'MODEL_LOADER');
  } catch (e, st) {
    AICompanionService.instance.reportError(
      'Failed to load model: $e',
      category: 'MODEL_LOADER',
      stackTrace: st,
      context: {'model': path},
    );
  }
}
```

To wszystko! System będzie automatycznie:
- ✅ Zbierać logi
- ✅ Analizować problemy
- ✅ Pokazywać rekomendacje
- ✅ Uczyć się z doświadczeń
- ✅ Pomagać użytkownikowi

## 🎯 Następne Kroki

Opcjonalne ulepszen:
- [ ] Historyczne trendy błędów
- [ ] Auto-report na serwer
- [ ] ML-based anomaly detection
- [ ] GitHub Issues integration
- [ ] Cloud sync
- [ ] Error statistics dashboard
