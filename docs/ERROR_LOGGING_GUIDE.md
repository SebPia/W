# AI Companion Error Logging System

System integracji błędów aplikacji z AI asystentem. Pokazuje błędy, ostrzeżenia i podejmuje inteligentne rekomendacje.

## 📋 Przegląd

Nowy system pozwala na:
- ✅ Centralne logowanie wszystkich błędów i ostrzeżeń z aplikacji
- ✅ Wyświetlanie logów w dedykowanej karcie AI bubble'a
- ✅ Inteligentne rekomendacje na podstawie wzorów błędów
- ✅ Śledzenie kontekstu błędów (kategoria, stack trace, dodatkowe dane)
- ✅ Samo-nauka AI asystenta na podstawie błędów (self-learning)

## 🏗️ Architektura

### ErrorLogger (`lib/services/error_logger.dart`)
Centralne repozytorium logów aplikacji.

```dart
// Singleton - dostęp z dowolnego miejsca
ErrorLogger.instance.error('Oops!', category: 'API');
ErrorLogger.instance.warning('Be careful', category: 'CONFIG');
ErrorLogger.instance.info('All good', category: 'APP');

// Różne poziomy
ErrorLogger.instance.log(
  message: 'Something broke',
  category: 'DATABASE',
  level: LogLevel.error,
  stackTrace: StackTrace.current,
  context: {'userId': 123, 'action': 'save'},
);
```

### RecommendationEngine (`lib/widgets/ai_companion/recommendation_engine.dart`)
Generuje inteligentne rekomendacje na podstawie wzorów błędów.

```dart
// Automatycznie detektuje problemy
final recommendations = RecommendationEngine.instance.generateRecommendations();

// Analiza:
// - Zbyt wiele błędów z tej samej kategorii
// - Problemy z pamięcią (memory, RAM)
// - Problemy z połączeniem (timeout, socket)
// - Problemy z plikami (permissions, path)
// - Problemy z formatem danych (JSON, parsing)
// - Krytyczne błędy
// - Powtarzające się błędy
```

### AICompanionService Enhancement
Metody do reportowania błędów bezpośrednio do AI asystenta.

```dart
// Raportuj błąd z AI integration
AICompanionService.instance.reportError(
  'Failed to load model',
  category: 'MODEL_LOAD',
  context: {'modelName': 'qwen-vl', 'timeout': 30000},
);

// Raportuj ostrzeżenie
AICompanionService.instance.reportWarning(
  'Model loading is slow',
  category: 'PERFORMANCE',
);
```

### LogsPanel (`lib/widgets/ai_companion/logs_panel.dart`)
UI component wyświetlający logi w formatowanym widoku.

## 📦 Komponenty

### 1. ErrorLogger
- Przechwytuje wszystkie błędy i ostrzeżenia
- Przechowuje ostatnie 500 logów
- Emituje stream nowych wpisów
- Można filtrować po poziomie, kategorii, czasie

### 2. RecommendationEngine
Reguły detektujące problemy:
- **Zbyt wiele błędów** → "Wiele błędów z [kategoria]. Sprawdź konfigurację."
- **Memory errors** → "Możliwe problemy z pamięcią. Spróbuj zamknąć inne aplikacje."
- **Connection errors** → "Problem z połączeniem. Sprawdź dostęp do sieci."
- **File errors** → "Problem z dostępem do pliku. Sprawdź uprawnienia."
- **Parse errors** → "Problem z formatem danych. Sprawdź strukturę pliku."
- **Critical errors** → "Krytyczne błędy wykryte! Przejrzyj dziennik zdarzeń."
- **Repeated error** → "Ten sam błąd powtarza się. Rozważ restart aplikacji."

### 3. LogsPanel
Wyświetla:
- **Summary** - podsumowanie aktualnego stanu
- **Recommendations** - rekomendacje dla użytkownika
- **Recent events** - ostatnie 20 zdarzeń z ikońkami i kolorami

## 🚀 Użycie

### Logowanie błędów z dowolnego miejsca

```dart
import 'package:pmstack_flutter/services/error_logger.dart';

// Zwykłe logowanie
ErrorLogger.instance.info('App started', category: 'LIFECYCLE');

// Logowanie błędów z stack trace
try {
  // coś ryzykownego
} catch (e, st) {
  ErrorLogger.instance.error(
    'Failed to process',
    category: 'PROCESSOR',
    stackTrace: st,
    context: {'input': inputData},
  );
}

// Ostrzeżenia
ErrorLogger.instance.warning(
  'GPU memory low',
  category: 'GPU',
  context: {'used': '90%'},
);
```

### Raportowanie do AI Companion

```dart
import 'package:pmstack_flutter/widgets/ai_companion/ai_companion_service.dart';

// AI bubble będzie pinged i pokaże notification
AICompanionService.instance.reportError(
  'Model inference failed',
  category: 'INFERENCE',
  context: {'model': 'qwen-vl', 'duration': '5s'},
);

// AI będzie wiedział o błędzie i będzie mógł zaproponować pomoc
```

### Filtrowanie logów

```dart
// Ostatnie błędy
final errors = ErrorLogger.instance.getByLevel(LogLevel.error);

// Problemy z ostatnich 10 minut
final issues = ErrorLogger.instance.getIssues(since: Duration(minutes: 10));

// Logi z konkretnej kategorii
final apiLogs = ErrorLogger.instance.getByCategory('API');

// Eksport do tekstu
final text = ErrorLogger.instance.exportAsText(includeStackTraces: true);

// Eksport do JSON
final json = ErrorLogger.instance.exportAsJson();
```

## 🧠 Self-Learning System

AI companion śledzi:
1. **Wzory błędów** - jakie błędy się powtarzają
2. **Kontekst** - w jakich warunkach błędy się zdarzają
3. **Akcje użytkownika** - co robi użytkownik aby naprawić błędy
4. **Efektywność** - które rady zadziałały

Przykład flow'u:
```
1. Błąd: "Connection timeout" 
   → ErrorLogger.instance.error("Connection timeout", ...)
   
2. AI Companion się aktywuje
   → AICompanionService.instance.reportError(...)
   
3. AI proponuje rekomendację
   → "Problem z połączeniem. Sprawdź dostęp do sieci."
   
4. Użytkownik kliknie "Help me"
   → AI zapamiętuje: timeout + internet check = efektywna rada
   
5. Następnym razem przy podobnym błędzie
   → AI zaproponuje to samo, bo wie że zadziałało
```

## 🎨 UI Integration

### Logs Tab w AI Bubble

```
┌─ AI Companion ──┐
│ Chat | Logs     │
├─────────────────┤
│ ✅ Wszystko     │
│    działa       │
│ prawidłowo      │
│                 │
│ 💡 Rekomendacje│
│ 🔍 Wiele błędów│
│ 🌐 Problem z   │
│    połączeniem  │
│                 │
│ ⚠️ ERROR       │
│ [API] Connection│
│ timeout         │
│ userId: 123    │
│ 2m temu        │
└─────────────────┘
```

## 📊 Dane Logowania

Każdy log entry zawiera:
- `timestamp` - kiedy
- `level` - ERROR, WARNING, INFO, DEBUG, CRITICAL
- `category` - z której części aplikacji
- `message` - co się stało
- `stackTrace` - (opcjonalnie) stack trace
- `context` - (opcjonalnie) dodatkowe dane

Przykład:
```json
{
  "timestamp": "2025-12-17T14:30:45.123Z",
  "level": "error",
  "category": "MODEL_LOAD",
  "message": "Failed to load Qwen-VL model",
  "stackTrace": "...",
  "context": {
    "modelName": "qwen-vl",
    "timeout": 30000,
    "error_code": "TIMEOUT"
  }
}
```

## 🔧 Konfiguracja

```dart
// Zmień minimum log level
ErrorLogger.instance.minLogLevel = LogLevel.warning;

// W production - tylko warnings i wyżej
if (kReleaseMode) {
  ErrorLogger.instance.minLogLevel = LogLevel.warning;
}

// W debug - wszystko
if (kDebugMode) {
  ErrorLogger.instance.minLogLevel = LogLevel.debug;
}
```

## 🌟 Rekomendacje dla Dewelopera

### Best Practices

1. **Bądź sprecyzowany w kategorii**
   ```dart
   // ✅ Dobre
   ErrorLogger.instance.error('...', category: 'AUDIO_ENCODER');
   
   // ❌ Złe
   ErrorLogger.instance.error('...', category: 'ERROR');
   ```

2. **Dodawaj kontekst**
   ```dart
   // ✅ Dobre
   ErrorLogger.instance.error('Failed', context: {
     'fileSize': 102400,
     'format': 'mp3',
     'supportedFormats': ['wav', 'flac'],
   });
   
   // ❌ Złe
   ErrorLogger.instance.error('Failed');
   ```

3. **Nie loguj sensitive data**
   ```dart
   // ❌ Złe
   ErrorLogger.instance.error('...', context: {
     'apiKey': 'secret-key-123',
     'password': 'user-password',
   });
   ```

4. **Używaj reportError do AI integration**
   ```dart
   // ✅ Dobre - AI będzie mógł pomóc
   AICompanionService.instance.reportError(
     'Model loading failed',
     category: 'MODEL_LOAD',
     context: {...},
   );
   
   // ⚠️ Mniej fajne - AI nie wie o problemie
   ErrorLogger.instance.error('Model loading failed', ...);
   ```

## 📝 Checklist Implementacji

- ✅ ErrorLogger singleton - centralne logowanie
- ✅ RecommendationEngine - inteligentne analizy
- ✅ AICompanionService.reportError() - integration
- ✅ LogsPanel - UI do wyświetlania
- ✅ Tab w AI bubble - dostęp do logów
- ✅ Stream provider - reactive updates
- ✅ Filtry - getByLevel, getByCategory, getIssues
- ✅ Export - tekst i JSON

## 🎯 Next Steps

Opcjonalne ulepszen:
- [ ] Historyczne trendy błędów (wykres)
- [ ] Auto-report do serwera diagnostyki
- [ ] ML-based anomaly detection
- [ ] Integration z GitHub Issues
- [ ] Sync logów na chmurze
- [ ] Video recording błędu (desktop)
