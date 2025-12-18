# PM Stack - Development Plan (Branch: DEVELOPMENT)

## 🎯 Planowane funkcje

---

## 1. 📊 Project Time Tracking (Śledzenie czasu w projektach)

### Cel
Automatyczne śledzenie ile czasu spędzamy w każdym projekcie i usłudze.

### Implementacja

#### Model danych
```dart
class ProjectTimeEntry {
  final String projectId;
  final String? serviceId; // null = ogólnie w projekcie
  final DateTime startTime;
  final DateTime? endTime;
  final Duration totalTime;
}

class ProjectTimeStats {
  final String projectId;
  final Duration totalTime;
  final Duration todayTime;
  final Duration weekTime;
  final Map<String, Duration> serviceTime; // serviceId -> duration
  final DateTime lastActive;
}
```

#### Providers
```dart
// lib/features/time_tracking/providers/time_tracking_providers.dart
final activeSessionProvider = StateProvider<ProjectTimeEntry?>((ref) => null);
final projectTimeStatsProvider = FutureProvider.family<ProjectTimeStats, String>((ref, projectId) async {
  // Load from storage
});
```

#### Storage
- Plik: `~/.config/pmstack/time_tracking.json`
- Format: Lista sesji z timestampami

#### UI
- Badge w project card pokazujący "Today: 2h 15m"
- Szczegółowy widok statystyk w Project Details
- Wykres aktywności (tygodniowy/miesięczny)

---

## 2. 🖥️ Separate Terminal Window (Zewnętrzne okno terminala)

### Cel
Terminal jako osobne okno systemowe, które można trzymać obok głównej aplikacji.

### Implementacja

#### Podejście 1: Multi-window (Desktop)
```dart
// Użycie bitsdojo_window lub window_manager
import 'package:window_manager/window_manager.dart';

class TerminalWindowManager {
  static Future<void> openTerminalWindow() async {
    // Create new window
    await windowManager.setSize(Size(800, 600));
    await windowManager.setTitle('PM Stack Terminal');
    // Route to terminal-only view
  }
}
```

#### Podejście 2: Osobny proces
```dart
// Uruchomienie osobnej instancji aplikacji w trybie terminal
// lib/main_terminal.dart
void main() {
  runApp(TerminalOnlyApp());
}
```

#### Build commands
```bash
# Główna aplikacja
flutter build linux

# Terminal (osobny entrypoint)
flutter build linux -t lib/main_terminal.dart
```

---

## 3. 📱 Mobile Version with Local AI Server

### Cel
Mobilna wersja do trenowania AI z telefonu, połączona z lokalnym serwerem.

### Architektura

```
┌─────────────────┐      HTTP/WebSocket      ┌─────────────────┐
│  Mobile App     │ ◄───────────────────────► │  Desktop Server │
│  (Android/iOS)  │                           │  (localhost)    │
└─────────────────┘                           └─────────────────┘
                                                     │
                                              ┌──────┴──────┐
                                              │ LM Studio   │
                                              │ (AI Backend)│
                                              └─────────────┘
```

### Desktop Server (HTTP API)
```dart
// lib/server/ai_training_server.dart
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

class AITrainingServer {
  static Future<HttpServer> start({int port = 8765}) async {
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeaders())
        .addHandler(_router);

    return io.serve(handler, InternetAddress.anyIPv4, port);
  }

  static Router get _router => Router()
    ..get('/api/projects', _getProjects)
    ..get('/api/project/<id>/context', _getProjectContext)
    ..post('/api/ai/chat', _chat)
    ..post('/api/ai/feedback', _submitFeedback)
    ..get('/api/ai/training-data', _getTrainingData);
}
```

### Mobile App Views
1. **Home** - Lista projektów z serwera
2. **Project Context** - Podgląd kontekstu projektu
3. **AI Chat** - Chat z AI (przez serwer)
4. **Training** - Ocenianie odpowiedzi AI
5. **Stats** - Statystyki treningu

### API Endpoints
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/projects` | Lista projektów |
| GET | `/api/project/:id/context` | Kontekst projektu |
| POST | `/api/ai/chat` | Wyślij wiadomość do AI |
| POST | `/api/ai/feedback` | Oceń odpowiedź AI |
| GET | `/api/ai/training-data` | Dane treningowe |
| GET | `/api/ai/models` | Dostępne modele |

---

## 4. 🎓 AI Training System with Ratings

### Cel
System oceniania odpowiedzi AI z zapisem w kontekście projektu.

### Model danych
```dart
class AIFeedback {
  final String id;
  final String projectId;
  final String conversationId;
  final String messageId;

  final int rating; // 1-5 stars
  final String? category; // 'helpful', 'accurate', 'creative', 'clear'
  final String? comment;
  final List<String> tags; // 'good_code', 'wrong_syntax', 'helpful_explanation'

  final String modelUsed;
  final String prompt;
  final String response;

  final DateTime createdAt;
}

class ProjectAIContext {
  final String projectId;
  final List<String> preferredPatterns; // Patterns AI should follow
  final List<String> avoidPatterns; // Patterns to avoid
  final Map<String, dynamic> projectMetadata;
  final List<AIFeedback> feedbackHistory;
  final double averageRating;
}
```

### Storage per project
```
project_root/
├── .pmstack/
│   ├── ai_context.json      # AI preferences for this project
│   ├── ai_feedback.json     # Feedback history
│   └── training_data.jsonl  # Export format for fine-tuning
```

### UI Components

#### Rating Widget
```dart
class AIResponseRating extends StatelessWidget {
  // Quick rating: 👍 👎
  // Detailed rating: ⭐⭐⭐⭐⭐
  // Categories: Code Quality, Explanation, Accuracy
  // Tags: #good_code #helpful #needs_improvement
}
```

#### Training Dashboard
- Statystyki: % dobrych/złych odpowiedzi
- Najczęstsze problemy (tagi)
- Export danych treningowych
- Historia feedbacku

---

## 5. 🗂️ Project Context Storage for AI

### Cel
Każdy projekt ma swój kontekst AI, który wpływa na odpowiedzi.

### Struktura kontekstu
```dart
class ProjectAISettings {
  // Project info
  final String projectType; // 'flutter', 'react', 'python', etc.
  final String frameworkVersion;
  final List<String> usedLibraries;

  // Coding preferences
  final String codeStyle; // 'google', 'airbnb', 'custom'
  final bool preferFunctional;
  final bool useTypeScript;
  final int maxLineLength;

  // AI behavior
  final String responseStyle; // 'concise', 'detailed', 'educational'
  final String languagePreference; // 'pl', 'en'
  final List<String> alwaysInclude; // Always mention these
  final List<String> neverSuggest; // Don't suggest these

  // Custom instructions
  final String customSystemPrompt;
  final List<String> examplePrompts;
  final List<String> exampleResponses;
}
```

### Auto-detection
```dart
class ProjectContextDetector {
  static Future<ProjectAISettings> detect(String projectPath) async {
    // Detect from package.json, pubspec.yaml, requirements.txt, etc.
    // Analyze existing code style
    // Read .editorconfig, .prettierrc, etc.
  }
}
```

---

## 6. 📺 Screen Sharing (Desktop ↔ Mobile)

### Cel
Dzielenie ekranu między desktopem a telefonem - w stylu TeamViewer, bez potrzeby API zewnętrznego.

### Architektura

```
┌─────────────────┐      WebSocket + WebRTC      ┌─────────────────┐
│  Desktop App    │ ◄──────────────────────────► │  Mobile App     │
│  (Screen Host)  │                              │  (Viewer/Control)│
└─────────────────┘                              └─────────────────┘
       │                                                │
       │  Captures screen                              │  Displays stream
       │  Sends frames                                 │  Sends input events
       └────────────────────────────────────────────────┘
```

### Implementacja

#### Desktop Screen Capture
```dart
// lib/features/screen_sharing/services/screen_capture_service.dart
import 'package:screen_capturer/screen_capturer.dart';

class ScreenCaptureService {
  static Future<void> startSharing({
    required int port,
    int fps = 30,
    int quality = 80,
  }) async {
    // Capture screen at intervals
    // Compress frames (JPEG/WebP)
    // Send via WebSocket
  }
}
```

#### WebSocket Server (Desktop)
```dart
// lib/features/screen_sharing/services/sharing_server.dart
class ScreenSharingServer {
  static Future<HttpServer> start({int port = 8766}) async {
    // WebSocket endpoint for video stream
    // Separate channel for input events
    // Authentication via PIN code
  }
}
```

#### Mobile Viewer
```dart
// lib/features/screen_sharing/screens/remote_viewer_screen.dart
class RemoteViewerScreen extends StatefulWidget {
  // Display received frames
  // Touch gestures → mouse events
  // Keyboard input
  // Pinch to zoom
}
```

### Features
- **Screen viewing** - Podgląd ekranu desktopa na telefonie
- **Remote control** - Sterowanie myszką i klawiaturą
- **PIN authentication** - Bezpieczne połączenie via 6-cyfrowy PIN
- **Quality settings** - Regulacja jakości (WiFi vs LTE)
- **Clipboard sync** - Synchronizacja schowka
- **File transfer** - Przesyłanie plików między urządzeniami

### Security
- Połączenie tylko w sieci lokalnej (LAN)
- PIN code ważny przez 5 minut
- Opcjonalne szyfrowanie AES
- Whitelist zaufanych urządzeń

### Dependencies
```yaml
dependencies:
  screen_capturer: ^0.1.0  # Desktop screen capture
  web_socket_channel: ^2.4.0
  image: ^4.0.0  # Frame compression
```

---

## 📅 Roadmap implementacji

### Phase 1: Core (1-2 tygodnie)
- [ ] Project time tracking (basic)
- [ ] AI feedback model & storage
- [ ] Project context detection

### Phase 2: Server (1 tydzień)
- [ ] HTTP server for mobile
- [ ] API endpoints
- [ ] WebSocket for real-time

### Phase 3: Mobile (2 tygodnie)
- [ ] Mobile-optimized UI
- [ ] Server discovery (mDNS)
- [ ] AI training interface
- [ ] Offline cache

### Phase 4: Terminal Window (1 tydzień)
- [ ] Multi-window support
- [ ] Detachable terminal
- [ ] Position persistence

### Phase 5: Screen Sharing (1-2 tygodnie)
- [ ] Desktop screen capture service
- [ ] WebSocket streaming server
- [ ] Mobile viewer component
- [ ] PIN authentication
- [ ] Remote input handling

### Phase 6: Polish (ongoing)
- [ ] Better time tracking UI
- [ ] Training data export
- [ ] Analytics dashboard
- [ ] Performance optimizations

---

## 🛠️ Technical Notes

### Dependencies to add
```yaml
dependencies:
  # Server
  shelf: ^1.4.0
  shelf_router: ^1.1.0
  shelf_cors_headers: ^0.1.0

  # Multi-window (Linux/Windows)
  window_manager: ^0.3.0

  # Time tracking
  hive: ^2.2.0  # Fast local storage

  # mDNS for mobile discovery
  multicast_dns: ^0.3.0

  # Screen sharing
  screen_capturer: ^0.1.0  # Desktop screen capture
  web_socket_channel: ^2.4.0
  image: ^4.0.0  # Frame compression
```

### Mobile-specific considerations
- Responsywny layout (phone/tablet)
- Touch-friendly controls
- Battery optimization (background sync)
- Offline mode with sync queue

### Security
- Server runs only on localhost by default
- Optional: API key for remote access
- All AI data encrypted at rest

