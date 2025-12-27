# PM Stack Flutter - Architecture Documentation

## System Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        PM Stack Flutter App                      │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    Presentation Layer                     │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              Screens & Widgets                      │ │  │
│  │  │  • Dashboard • Projects • Terminal • File Manager   │ │  │
│  │  │  • Settings • Plugins • AI Assistant • Theme       │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  │                          ↕                                │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │          UI Widgets & Components                    │ │  │
│  │  │  • AI Overlay • Tutorial Overlay • Chat Widget      │ │  │
│  │  │  • Voice Control • Analytics Dashboard             │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                          ↓                                      │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              State Management Layer (Riverpod)            │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              Providers & State                      │ │  │
│  │  │  • aiAssistantProvider                             │ │  │
│  │  │  • appInitializationProvider                       │ │  │
│  │  │  • floatingWindowProviders                         │ │  │
│  │  │  • persistentStorageProviders                      │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                          ↓                                      │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │            Business Logic Layer (Services)               │  │
│  │                                                          │  │
│  │  AI Assistant Services:                                 │  │
│  │  ├─ AIChat Service (Conversations)                     │  │
│  │  ├─ Context Analyzer (Screen Detection)               │  │
│  │  ├─ Knowledge Base (Feature Docs)                     │  │
│  │  ├─ Tutorial Manager (Interactive Guides)            │  │
│  │  ├─ Code Generator Service (Code Generation)         │  │
│  │  ├─ Voice Command Service (Voice Recognition)        │  │
│  │  ├─ Debugging Assistant (Debug Help)                 │  │
│  │  └─ Analytics Service (Usage Tracking)               │  │
│  │                                                          │  │
│  │  Advanced AI Tools:                                     │  │
│  │  ├─ Project Templates Service                         │  │
│  │  ├─ Security Scanner Service                          │  │
│  │  ├─ Documentation Generator Service                   │  │
│  │  ├─ CI/CD Assistant Service                           │  │
│  │  ├─ Testing Framework Service                         │  │
│  │  └─ Database Migration Service                        │  │
│  │                                                          │  │
│  │  Feature Services:                                      │  │
│  │  ├─ Project Management (Create, update, delete)       │  │
│  │  ├─ Terminal Emulation (PTY + XTerm)                 │  │
│  │  ├─ File Management (Browser, editor)                │  │
│  │  ├─ Plugin System (Load, manage plugins)             │  │
│  │  ├─ Settings Service (Preferences)                   │  │
│  │  ├─ Theme Service (Dark/Light modes)                │  │
│  │  └─ Screen Sharing Service (WebSocket)              │  │
│  └──────────────────────────────────────────────────────────┘  │
│                          ↓                                      │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │          Data Access Layer (Repositories & Models)        │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │  Data Models                                       │ │  │
│  │  │  • Project • ProjectType • ProjectStatus          │ │  │
│  │  │  • AppContext • AISuggestion • TutorialStep      │ │  │
│  │  │  • Plugin • PluginMetadata • PluginConfig        │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  │                          ↓                                │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │  Data Sources                                      │ │  │
│  │  │  • LocalDatabase (SQLite)                         │ │  │
│  │  │  • RemoteAPI (REST/HTTP)                         │ │  │
│  │  │  • SecureStorage (Encrypted)                     │ │  │
│  │  │  • SharedPreferences (Local storage)             │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                          ↓                                      │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │          Platform Specific Layer (Desktop)                │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │  Linux / macOS / Windows                           │ │  │
│  │  │  • Window Manager (window_manager)                │ │  │
│  │  │  • Multi-window Support (desktop_multi_window)    │ │  │
│  │  │  • Terminal Emulation (flutter_pty + xterm)     │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Feature-Based Module Architecture

```
lib/
├── features/
│   ├── ai_assistant/              (500+ lines - Core AI system)
│   │   ├── ai_assistant_provider.dart      (Riverpod state)
│   │   ├── models/
│   │   │   ├── app_context.dart
│   │   │   └── ai_suggestion.dart
│   │   ├── services/
│   │   │   ├── ai_chat_service.dart
│   │   │   ├── context_analyzer.dart
│   │   │   ├── knowledge_base.dart
│   │   │   ├── tutorial_manager.dart
│   │   │   ├── code_generator_service.dart
│   │   │   ├── terminal_assistant_service.dart
│   │   │   ├── voice_command_service.dart
│   │   │   ├── ai_debugging_assistant_service.dart
│   │   │   ├── analytics_service.dart
│   │   │   ├── code_snippets_library_service.dart
│   │   │   ├── project_templates_service.dart  (NEW)
│   │   │   ├── security_scanner_service.dart  (NEW)
│   │   │   ├── documentation_generator_service.dart  (NEW)
│   │   │   ├── cicd_assistant_service.dart  (NEW)
│   │   │   ├── testing_framework_service.dart  (NEW)
│   │   │   └── database_migration_service.dart  (NEW)
│   │   └── widgets/
│   │       ├── ai_overlay.dart
│   │       ├── tutorial_overlay.dart
│   │       ├── ai_chat_widget.dart
│   │       ├── voice_control_panel_widget.dart
│   │       └── context_hint.dart
│   │
│   ├── projects/                  (Project management)
│   │   ├── providers/
│   │   ├── services/
│   │   ├── models/
│   │   └── widgets/
│   │
│   ├── plugins/                   (Extensible plugin system)
│   │   ├── models/
│   │   ├── providers/
│   │   ├── services/
│   │   └── data/
│   │
│   ├── settings/                  (User preferences)
│   │   ├── providers/
│   │   ├── services/
│   │   ├── models/
│   │   ├── data/
│   │   └── widgets/
│   │
│   ├── screen_sharing/            (LAN screen sharing)
│   │   ├── screens/
│   │   └── services/
│   │
│   ├── files/                     (File management)
│   │   ├── services/
│   │   └── widgets/
│   │
│   ├── theme/                     (Theme management)
│   │   └── services/
│   │
│   └── core/                      (Core functionality)
│       └── providers/
│
├── screens/                       (Main screens)
├── widgets/                       (Global widgets)
├── providers/                     (Global Riverpod providers)
├── routes/                        (Navigation)
├── models/                        (Shared data models)
├── services/                      (Global services)
├── theme/                         (Theming system)
├── ui/                            (UI utilities)
├── utils/                         (Helper functions)
└── main.dart                      (App entry point)
```

## AI Assistant System Detailed Architecture

```
┌─────────────────────────────────────────────────────┐
│         AI Assistant Core System                    │
│                                                    │
│  User Input                                        │
│     ↓                                              │
│  ┌──────────────────────────────────────────────┐ │
│  │  AIContextUpdater                            │ │
│  │  • Detects active screen (go_router)        │ │
│  │  • Builds AppContext object                 │ │
│  │  • Updates Riverpod provider                │ │
│  └──────────────────────────────────────────────┘ │
│     ↓                                              │
│  ┌──────────────────────────────────────────────┐ │
│  │  ContextAnalyzer                             │ │
│  │  • Maps screen → Context                    │ │
│  │  • Generates suggestions for current screen │ │
│  │  • Priority ranking (Critical → Low)        │ │
│  └──────────────────────────────────────────────┘ │
│     ↓                                              │
│  ┌──────────────────────────────────────────────┐ │
│  │  Smart Suggestion Engine                     │ │
│  │  • Filters by priority                      │ │
│  │  • Filters by keywords                      │ │
│  │  • Returns relevant suggestions              │ │
│  └──────────────────────────────────────────────┘ │
│     ↓                                              │
│  ┌──────────────────────────────────────────────┐ │
│  │  UI Presentation (AIOverlay Widget)          │ │
│  │  ┌──────────────────────────────────────┐   │ │
│  │  │ Tab: Suggestions                    │   │ │
│  │  │ • Priority-sorted cards              │   │ │
│  │  │ • Click actions trigger features     │   │ │
│  │  └──────────────────────────────────────┘   │ │
│  │  ┌──────────────────────────────────────┐   │ │
│  │  │ Tab: Tutorials                      │   │ │
│  │  │ • Step-by-step guides               │   │ │
│  │  │ • Progress tracking                 │   │ │
│  │  │ • Auto-advance on detection         │   │ │
│  │  └──────────────────────────────────────┘   │ │
│  │  ┌──────────────────────────────────────┐   │ │
│  │  │ Tab: Help                           │   │ │
│  │  │ • FAQ answers                       │   │ │
│  │  │ • Keyboard shortcuts                │   │ │
│  │  │ • Tips & tricks                     │   │ │
│  │  └──────────────────────────────────────┘   │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└─────────────────────────────────────────────────────┘
```

## Data Flow Diagrams

### User Query Flow

```
User Input (Text/Voice)
       ↓
AIAssistantProvider (Riverpod)
       ↓
AIChat Service
├─ Parse query
├─ Analyze context
└─ Consult Knowledge Base
       ↓
  Knowledge Base Lookup
  ├─ Features catalog
  ├─ Natural language matching
  └─ Confidence scoring
       ↓
Generate Response
├─ Text answer
├─ Code snippets (if applicable)
├─ Tutorial links
└─ Action suggestions
       ↓
Update State (Riverpod)
       ↓
UI Rebuild (ConsumerWidget)
       ↓
Display to User
```

### Projectotemplate Creation Flow

```
User selects template
       ↓
ProjectTemplatesService
├─ Validate template exists
├─ Apply customizations
├─ Generate boilerplate
├─ Create directory structure
└─ Initialize files
       ↓
Database (optional)
├─ Save project metadata
└─ Record in activity log
       ↓
Update Provider
       ↓
UI Shows success
```

## State Management Pattern (Riverpod)

```
┌─────────────────────────────────────────────┐
│         Global Providers (Top-level)         │
│                                             │
│  final aiAssistantProvider                 │
│  final appInitializationProvider           │
│  final floatingWindowProviders             │
│  final persistentStorageProviders          │
└─────────────────────────────────────────────┘
         ↓           ↓           ↓
    ┌────────┬───────────┬────────┐
    ↓        ↓           ↓        ↓
 Widget  Widget      Widget    Widget
  Watch  Watch       Watch     Watch
    ↓      ↓           ↓        ↓
 Rebuild Rebuild   Rebuild  Rebuild

Key Benefits:
✅ Reactive updates
✅ Dependency injection
✅ Easy testing
✅ No setState() boilerplate
```

## Dependency Graph

```
AI Widgets
  ↓ depends on
AI Services (10+)
  ↓ depends on
Models + Riverpod Providers
  ↓ depends on
Data Sources (Database, API, Storage)
  ↓ depends on
External Packages (40+)
  └─ flutter_riverpod, http, mysql1, etc.
```

---

## Design Patterns Used

### 1. Feature-Based Modular Design
- Each feature in its own folder
- Services for business logic
- Widgets for UI
- Providers for state management
- Models for data

### 2. Service Layer Pattern
- Separation of concerns
- Reusable services
- Easy testing
- Dependency injection

### 3. Repository Pattern
- Abstract data sources
- Local/remote data handling
- Caching strategies

### 4. Provider Pattern (Riverpod)
- Reactive state management
- Immutable state
- Dependency resolution
- Testable

### 5. Builder Pattern
- UI component composition
- ConfigurableWidget builds

---

## Integration Points

### Database Integration
- MySQL & PostgreSQL support
- SQLite for local storage
- Connection pooling
- Query builders

### API Integration
- HTTP client (http package)
- WebSocket support (real-time)
- Error handling & retries
- Request/response logging

### Terminal Integration
- PTY (Pseudo-Terminal) via flutter_pty
- XTerm emulation
- Shell command execution
- Output streaming

### Desktop Integration
- Window management (window_manager)
- Multi-window support
- Platform-specific menus
- Tray icon (optional)

---

## Performance Considerations

1. **State Management**
   - Use `.select()` for partial state watching
   - Avoid watching entire large objects
   - Cache computed values

2. **UI Rendering**
   - Const widgets where possible
   - RepaintBoundary for animation zones
   - Lazy list building for large lists

3. **Async Operations**
   - Use FutureProvider for async operations
   - Proper loading/error state handling
   - Debouncing for frequent operations

4. **Database**
   - Connection pooling
   - Index optimization
   - Query result caching

---

## Testing Strategy

```
Test Pyramid:

       ◊ E2E Tests (Integration)
      ◊◊◊ Widget Tests (UI)
    ◊◊◊◊◊ Unit Tests (Services)
  ◊◊◊◊◊◊◊ Models & Utilities

Coverage Goals:
• Services: 90%+ (critical)
• Widgets: 70%+
• Providers: 85%+
• Integration: Key workflows
```

---

## Deployment Architecture

```
Development
  ↓
Build (flutter build <platform>)
  ↓
Test (flutter test)
  ↓
Lint (flutter analyze)
  ↓
Package (platform-specific)
  ↓
Distribution
├─ Linux: .AppImage / .snap
├─ macOS: .dmg / App Store
└─ Windows: .exe / Microsoft Store
```

---

## Security Architecture

```
User Input Validation
       ↓
Sanitization
       ↓
Authentication Check
       ↓
Authorization Check
       ↓
Encrypted Storage (for sensitive data)
       ↓
Secure API Communication (HTTPS)
       ↓
Session Management
```

---

This architecture supports:
- ✅ Scalability (easy to add features)
- ✅ Maintainability (clear structure)
- ✅ Testability (dependency injection)
- ✅ Performance (optimized state management)
- ✅ Security (encrypted storage)
- ✅ Multi-platform (Linux/macOS/Windows)
