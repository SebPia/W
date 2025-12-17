# pmstack_flutter Implementation Plan

## Goal
Transform pmstack_flutter into a full-featured development environment manager matching pmgui-react's functionality and design, with persistent user settings.

## User Decisions
- **Default root path:** `/home/sebzu/Projekty` (directory)
- **Terminal:** flutter_pty + xterm (full PTY)
- **Database:** MySQL/MariaDB + PostgreSQL (matching pmgui-react)
- **Scope:** Full implementation - all features at once
- **AI:** Both direct API + Claude Code CLI integration
- **Monetization:** Plugin system for premium features (installable from Software page)

---

## Plugin Architecture (Premium Features)

### Core vs Plugin Features

**CORE (Free - built-in):**
- Basic File Manager (browse, create, delete, rename)
- Settings & Preferences
- Basic Dashboard
- Project Management (basic)
- App Shell & Navigation

**PLUGINS (Installable - potential premium):**
- Git Integration (status badges, commit, push/pull)
- Docker Integration
- Database Manager (MySQL, PostgreSQL)
- AI Assistant (Claude, Gemini, Groq)
- Advanced Terminal (PTY, tabs, snippets)
- Code Editor (syntax highlighting, split view)
- File Manager Pro (git badges, advanced search, tabs)
- FTP/SFTP Client
- Password Manager (KeePass)

### Plugin System Architecture

**Plugin Registry:**
```dart
class PluginInfo {
  final String id;           // 'git-integration'
  final String name;         // 'Git Integration'
  final String description;
  final String version;
  final bool isPremium;
  final bool isInstalled;
  final String? iconPath;
  final List<String> permissions;  // 'file_access', 'network', 'shell'
}
```

**Plugin Manager:**
```dart
abstract class Plugin {
  String get id;
  String get name;
  Widget? get sidebarItem;      // Optional sidebar entry
  Widget? get settingsPanel;    // Optional settings section
  List<String> get routes;      // Routes this plugin provides
  Future<void> onInstall();
  Future<void> onUninstall();
  Future<void> onActivate();
  Future<void> onDeactivate();
}
```

**Storage Structure:**
```
~/.local/share/pmstack_flutter/
├── settings.json
├── plugins/
│   ├── installed.json         # List of installed plugin IDs
│   ├── git-integration/
│   │   ├── plugin.json        # Plugin metadata
│   │   └── settings.json      # Plugin-specific settings
│   ├── docker-integration/
│   └── ...
```

### Software Page (Plugin Marketplace)

**Categories:**
1. **Version Control** - Git Integration
2. **Containers** - Docker Integration
3. **Databases** - MySQL Manager, PostgreSQL Manager
4. **AI Tools** - Claude Assistant, Gemini, Groq
5. **Development** - Advanced Terminal, Code Editor
6. **File Tools** - File Manager Pro, FTP Client
7. **Security** - Password Manager

### License/Activation System

**For Premium Plugins:**
```dart
class LicenseManager {
  Future<bool> validateLicense(String pluginId, String licenseKey);
  Future<bool> isPluginLicensed(String pluginId);
  Future<void> activateLicense(String pluginId, String licenseKey);
  Future<void> deactivateLicense(String pluginId);
}
```

---

## Design System & UI/UX Plan

### Color Palette (Dark Theme - Primary)

```dart
// Base colors (inspired by pmgui-react slate theme)
static const background = Color(0xFF0F172A);      // slate-950
static const surface = Color(0xFF1E293B);          // slate-800
static const surfaceLight = Color(0xFF334155);     // slate-700
static const border = Color(0xFF475569);           // slate-600

// Text colors
static const textPrimary = Color(0xFFF8FAFC);      // slate-50
static const textSecondary = Color(0xFF94A3B8);    // slate-400
static const textMuted = Color(0xFF64748B);        // slate-500

// Accent colors (gradients for sections)
static const accentBlue = Color(0xFF3B82F6);       // blue-500
static const accentPurple = Color(0xFF8B5CF6);     // violet-500
static const accentGreen = Color(0xFF22C55E);      // green-500
static const accentOrange = Color(0xFFF97316);     // orange-500
static const accentPink = Color(0xFFEC4899);       // pink-500
static const accentCyan = Color(0xFF06B6D4);       // cyan-500

// Status colors
static const success = Color(0xFF22C55E);
static const warning = Color(0xFFFBBF24);
static const error = Color(0xFFEF4444);
static const info = Color(0xFF3B82F6);
```

### Light Theme Variant
```dart
static const backgroundLight = Color(0xFFF8FAFC);  // slate-50
static const surfaceLight = Color(0xFFFFFFFF);     // white
static const borderLight = Color(0xFFE2E8F0);      // slate-200
static const textPrimaryLight = Color(0xFF0F172A); // slate-950
```

### Typography

```dart
// Font family
static const fontFamily = 'Inter';  // or 'SF Pro Display' for macOS feel
static const monoFont = 'JetBrains Mono';  // for code/terminal

// Text styles
static const headingXL = TextStyle(fontSize: 32, fontWeight: FontWeight.bold);
static const headingL = TextStyle(fontSize: 24, fontWeight: FontWeight.w600);
static const headingM = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
static const headingS = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
static const bodyL = TextStyle(fontSize: 16, fontWeight: FontWeight.normal);
static const bodyM = TextStyle(fontSize: 14, fontWeight: FontWeight.normal);
static const bodyS = TextStyle(fontSize: 12, fontWeight: FontWeight.normal);
static const code = TextStyle(fontSize: 13, fontFamily: 'JetBrains Mono');
```

### Layout Structure

```
┌──────────────────────────────────────────────────────────────────┐
│  HEADER (56px)                                                   │
│  [Logo] PM Stack v2                    [Search] [Notifications]  │
├────────────┬─────────────────────────────────────────────────────┤
│            │                                                     │
│  SIDEBAR   │             MAIN CONTENT AREA                       │
│  (240px    │                                                     │
│  expanded  │  ┌─────────────────────────────────────────────┐   │
│  or 64px   │  │  Toolbar / Breadcrumbs                      │   │
│  collapsed)│  ├─────────────────────────────────────────────┤   │
│            │  │                                             │   │
│  [Icons]   │  │  Content                                    │   │
│  Dashboard │  │  (scrollable)                               │   │
│  Projects  │  │                                             │   │
│  Files     │  │                                             │   │
│  Terminal  │  │                                             │   │
│  Git       │  │                                             │   │
│  Docker    │  │                                             │   │
│  Database  │  │                                             │   │
│  AI        │  └─────────────────────────────────────────────┘   │
│  ───────── │                                                     │
│  Software  │  ┌─────────────────────────────────────────────┐   │
│  Settings  │  │  FLOATING PANEL (Terminal/Logs) - resizable │   │
│            │  └─────────────────────────────────────────────┘   │
└────────────┴─────────────────────────────────────────────────────┘
                              STATUS BAR (24px)
```

### Glassmorphic Effects

```dart
// Glass card decoration
BoxDecoration glassCard({Color? tint}) => BoxDecoration(
  color: (tint ?? surface).withOpacity(0.7),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: border.withOpacity(0.3)),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ],
);

// Blur effect for overlays
BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  child: Container(
    decoration: glassCard(),
    child: content,
  ),
);
```

### Animations & Transitions

```dart
// Page transitions
SlideTransition + FadeTransition (300ms, Curves.easeOutCubic)

// Card hover
Transform.scale(1.0 → 1.02) + BoxShadow increase (150ms)

// Sidebar collapse
AnimatedContainer width (200ms, Curves.easeInOut)

// Loading states
Shimmer effect for skeleton loading
Pulse animation for status indicators

// Notifications
SlideIn from top-right + FadeOut (3s auto-dismiss)

// Modal dialogs
Scale (0.9 → 1.0) + Fade (200ms)
BackdropFilter blur on overlay
```

### Responsive Breakpoints

```dart
// Desktop (primary target)
large: >= 1200px   // Full layout
medium: >= 900px   // Sidebar auto-collapses
small: >= 600px    // Single column, bottom nav

// Panel sizes
sidebarExpanded: 240px
sidebarCollapsed: 64px
minContentWidth: 600px
previewPaneWidth: 300px (resizable)
terminalHeight: 200-400px (resizable)
```

### UX Improvements over pmgui-react

1. **Keyboard-first navigation**
   - Full keyboard shortcuts for all actions
   - Focus indicators visible and styled
   - Tab navigation logical flow

2. **Better feedback**
   - Loading skeletons instead of spinners
   - Optimistic UI updates
   - Undo for destructive actions

3. **Contextual actions**
   - Right-click menus everywhere relevant
   - Action bar appears on selection
   - Inline editing where possible

4. **Accessibility**
   - High contrast mode option
   - Screen reader support
   - Reduced motion option

5. **Performance**
   - Virtualized lists for large directories
   - Lazy loading of plugin content
   - Cached file previews

---

## Implementation Order (Full Build)

### Step 1: Foundation & Dependencies
1. [x] Update pubspec.yaml with all dependencies
2. [x] Extend Settings model with all new fields
3. [x] Update SettingsRepository for new fields
4. [x] Create theme system (dark/light with glassmorphic effects)

### Step 2: Plugin System (Core Infrastructure)
5. [x] Create PluginInfo model
6. [x] Create abstract Plugin class
7. [x] Create PluginManager service
8. [x] Create PluginRepository (installed.json)
9. [x] Create LicenseManager service
10. [x] Create plugin providers (Riverpod)

### Step 3: App Shell & Navigation
11. [x] Create Sidebar widget (dynamic from plugins)
12. [x] Refactor App to shell layout (header + sidebar + content)
13. [x] Update AppRouter with dynamic plugin routes
14. [x] Create placeholder screens for core sections

### Step 4: Software Page (Plugin Marketplace)
15. [x] Create SoftwareScreen with plugin grid
16. [x] Create PluginCard widget
17. [x] Implement plugin install/uninstall
18. [x] Add license activation UI
19. [x] Plugin categories and filtering

### Step 5: Settings Screen
20. [x] Build SettingsScreen with tabbed sections
21. [ ] Implement directory picker for root paths
22. [x] Add theme toggle with live preview
23. [ ] Add API keys section (encrypted storage)
24. [ ] Add Plugins settings tab (manage installed)
25. [ ] Wire settings to all dependent components

### Step 6: Core File Manager (Built-in)
26. [x] Connect File Manager to settings root path
27. [ ] Add grid/list view toggle
28. [ ] Add file type icons
29. [ ] Basic operations (create, delete, rename, copy, move)

### Step 7: Project Management (Core)
30. [x] Create Project model and provider
31. [x] Build Projects screen with grid cards
32. [x] Implement project templates
33. [ ] Add favorites and recent projects
34. [x] Project creation/import dialogs

---
## PLUGINS (Each as separate installable module)
---

### Plugin: File Manager Pro
35. [ ] Create FileManagerProPlugin class
36. [ ] Git status badges integration
37. [ ] Advanced search
38. [ ] Multiple tabs
39. [ ] Extended preview

### Plugin: Terminal
40. [x] Create TerminalPlugin class
41. [ ] Set up flutter_pty integration
42. [x] Create TerminalWidget with xterm
43. [ ] Implement terminal tabs
44. [ ] Add command history persistence
45. [ ] Build command snippets manager
46. [ ] Create global overlay terminal

### Plugin: Code Editor
47. [x] Create CodeEditorPlugin class
48. [ ] Integrate re_editor for syntax highlighting
49. [ ] Build editor tabs system
50. [ ] Add find & replace
51. [ ] Implement split view

### Plugin: Git Integration
52. [x] Create GitPlugin class
53. [x] Create GitService (CLI-based)
54. [x] Build Git screen with status view
55. [ ] Implement stage/unstage/commit
56. [ ] Add push/pull functionality
57. [ ] Build branch management UI
58. [ ] Create diff viewer

### Plugin: Docker Integration
59. [x] Create DockerPlugin class
60. [x] Create DockerService (docker CLI wrapper)
61. [x] Build Docker screen with container list
62. [ ] Implement container controls
63. [ ] Add live logs streaming
64. [ ] Docker Compose support

### Plugin: Database Manager
65. [x] Create DatabasePlugin class
66. [x] Create DatabaseService
67. [ ] MySQL/MariaDB connection (mysql1)
68. [ ] PostgreSQL connection (postgres)
69. [ ] Build connection profiles UI
70. [ ] Implement query execution
71. [ ] Create table browser

### Plugin: AI Assistant
72. [x] Create AIPlugin class
73. [x] Create AIService with provider abstraction
74. [x] Implement Claude API integration
75. [x] Implement Gemini API integration
76. [x] Implement Groq API integration
77. [ ] Add Claude Code CLI subprocess
78. [ ] Build chat interface with markdown
79. [ ] Add file context awareness

---

### Step 8: Polish & Extras
80. [x] Command palette (Ctrl+Shift+P) - widget created
81. [ ] Keyboard shortcuts system
82. [x] Notifications system
83. [ ] Animations and transitions
84. [ ] Final UI polish

---

## NEW: AI Manager Features (Priority)

### AI Manager CLI Tool (Dart)
85. [x] Create CLI binary structure with args package
86. [x] Implement server management commands
87. [x] Implement model management commands
88. [x] Add code generation command
89. [x] Add interactive chat mode
90. [x] Config file management

### LM Studio Integration (Enhanced)
91. [x] Auto-detect LM Studio installation
92. [x] Server health monitoring widget
93. [x] Model selection dropdown in settings
94. [ ] VRAM usage indicator
95. [ ] Auto-start server option
96. [ ] Model recommendations based on VRAM

### AI Context System
97. [x] Project structure analyzer
98. [x] Current file context provider
99. [ ] Recent errors/logs collector
100. [ ] Selected code integration
101. [ ] Git diff context for reviews

### AI-Powered Features
102. [ ] Smart code completion
103. [ ] AI code review before commit
104. [ ] Natural language to code
105. [ ] Auto-generate tests
106. [ ] Documentation generator
107. [ ] Commit message suggester

### Marketplace Backend
108. [ ] Plugin discovery API
109. [ ] Plugin download/install flow
110. [ ] Update checking service
111. [ ] License validation API
112. [ ] Plugin ratings/reviews

---

## Key Dependencies to Add

```yaml
dependencies:
  # Terminal
  flutter_pty: ^0.4.0
  xterm: ^4.0.0

  # Editor
  re_editor: ^0.3.0

  # Database
  mysql1: ^0.20.0
  postgres: ^2.6.0

  # AI
  http: ^1.1.0

  # UI
  flutter_animate: ^4.3.0
  file_picker: ^6.1.0

  # Storage
  shared_preferences: ^2.2.0
  flutter_secure_storage: ^9.0.0  # For API keys

  # Utils
  intl: ^0.18.0
  collection: ^1.17.0
```

---

## Critical Files to Modify

1. `lib/features/settings/models/settings.dart` - Extend model
2. `lib/features/settings/data/settings_repository.dart` - Add new fields
3. `lib/app.dart` - New shell layout
4. `lib/routes/app_router.dart` - Add new routes
5. `lib/screens/file_manager_screen.dart` - Use settings for root
6. `pubspec.yaml` - Add dependencies

## New Files to Create

### Core Infrastructure
1. `lib/features/plugins/models/plugin_info.dart`
2. `lib/features/plugins/models/plugin.dart`
3. `lib/features/plugins/services/plugin_manager.dart`
4. `lib/features/plugins/services/license_manager.dart`
5. `lib/features/plugins/data/plugin_repository.dart`
6. `lib/features/plugins/providers/plugin_providers.dart`
7. `lib/theme/app_theme.dart`
8. `lib/theme/colors.dart`
9. `lib/widgets/sidebar.dart`
10. `lib/screens/settings_screen.dart`
11. `lib/screens/software_screen.dart`
12. `lib/widgets/plugin_card.dart`

### Core Features
13. `lib/screens/projects_screen.dart`
14. `lib/features/projects/models/project.dart`
15. `lib/features/projects/providers/projects_provider.dart`
16. `lib/features/projects/data/projects_repository.dart`

### Plugins (Each as self-contained module)
17. `lib/plugins/file_manager_pro/` (plugin module)
18. `lib/plugins/terminal/` (plugin module)
19. `lib/plugins/code_editor/` (plugin module)
20. `lib/plugins/git/` (plugin module)
21. `lib/plugins/docker/` (plugin module)
22. `lib/plugins/database/` (plugin module)
23. `lib/plugins/ai_assistant/` (plugin module)

### Plugin Module Structure (example for git)
```
lib/plugins/git/
├── git_plugin.dart           # Plugin class implementing Plugin interface
├── models/
│   ├── git_status.dart
│   ├── commit.dart
│   └── branch.dart
├── services/
│   └── git_service.dart
├── providers/
│   └── git_providers.dart
├── screens/
│   └── git_screen.dart
└── widgets/
    ├── commit_list.dart
    ├── branch_selector.dart
    └── diff_viewer.dart
```