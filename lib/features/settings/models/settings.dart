enum AppThemeMode { light, dark }

enum FileViewMode { list, grid }

class Settings {
  const Settings({
    // Core settings
    required this.projectsPath,
    required this.theme,
    required this.overlayShortcut,
    required this.overlayEnabled,
    required this.overlayHeight,
    required this.defaultPhpVersion,
    // File Manager settings
    required this.fileManagerRootPath,
    required this.favoriteDirectories,
    required this.showHiddenFiles,
    required this.fileViewMode,
    // Editor settings
    required this.editorFontSize,
    required this.editorWordWrap,
    required this.editorMinimap,
    required this.editorTabSize,
    // Terminal settings
    required this.terminalShell,
    required this.terminalFontSize,
    required this.terminalHistorySize,
    // AI settings
    required this.preferredAiProvider,
    required this.lmStudioUrl,
    required this.lmStudioModel,
    required this.openaiApiKey,
    required this.openaiModel,
    required this.claudeApiKey,
    required this.claudeModel,
    required this.groqApiKey,
    required this.groqModel,
    required this.geminiApiKey,
    required this.geminiModel,
    // AI Companion settings
    required this.aiCompanionEnabled,
    required this.aiCompanionSuggestionFrequency,
    // Sidebar settings
    required this.sidebarCollapsed,
    // System Tray settings
    required this.minimizeToTray,
    required this.closeToTray,
    required this.showTrayIcon,
    required this.startMinimized,
    // Overlay settings
    required this.aiOverlayEnabled,
    required this.terminalOverlayEnabled,
    required this.aiOverlayWidth,
    required this.aiOverlayHeight,
    required this.terminalOverlayWidth,
    required this.terminalOverlayHeight,
    required this.aiOverlayPosition,
    required this.terminalOverlayPosition,
    required this.rememberOverlayPositions,
    this.aiOverlayX,
    this.aiOverlayY,
    this.terminalOverlayX,
    this.terminalOverlayY,
    // Global Hotkey settings
    required this.hotkeyAiOverlay,
    required this.hotkeyTerminalOverlay,
    required this.hotkeyContextAction,
    required this.hotkeyShowMainWindow,
    required this.hotkeysEnabled,
  });

  // Core settings
  final String projectsPath;
  final AppThemeMode theme;
  final String overlayShortcut;
  final bool overlayEnabled;
  final double overlayHeight;
  final String defaultPhpVersion;

  // File Manager settings
  final String fileManagerRootPath;
  final List<String> favoriteDirectories;
  final bool showHiddenFiles;
  final FileViewMode fileViewMode;

  // Editor settings
  final int editorFontSize;
  final bool editorWordWrap;
  final bool editorMinimap;
  final int editorTabSize;

  // Terminal settings
  final String terminalShell;
  final int terminalFontSize;
  final int terminalHistorySize;

  // AI settings
  final String preferredAiProvider;
  final String lmStudioUrl;
  final String lmStudioModel;
  final String openaiApiKey;
  final String openaiModel;
  final String claudeApiKey;
  final String claudeModel;
  final String groqApiKey;
  final String groqModel;
  final String geminiApiKey;
  final String geminiModel;

  // AI Companion settings
  final bool aiCompanionEnabled;
  final String aiCompanionSuggestionFrequency;

  // Sidebar settings
  final bool sidebarCollapsed;

  // System Tray settings
  final bool minimizeToTray;
  final bool closeToTray;
  final bool showTrayIcon;
  final bool startMinimized;

  // Overlay settings
  final bool aiOverlayEnabled;
  final bool terminalOverlayEnabled;
  final double aiOverlayWidth;
  final double aiOverlayHeight;
  final double terminalOverlayWidth;
  final double terminalOverlayHeight;
  final String aiOverlayPosition;
  final String terminalOverlayPosition;
  final bool rememberOverlayPositions;
  final double? aiOverlayX;
  final double? aiOverlayY;
  final double? terminalOverlayX;
  final double? terminalOverlayY;

  // Global Hotkey settings
  final String hotkeyAiOverlay;
  final String hotkeyTerminalOverlay;
  final String hotkeyContextAction;
  final String hotkeyShowMainWindow;
  final bool hotkeysEnabled;

  Settings copyWith({
    String? projectsPath,
    AppThemeMode? theme,
    String? overlayShortcut,
    bool? overlayEnabled,
    double? overlayHeight,
    String? defaultPhpVersion,
    String? fileManagerRootPath,
    List<String>? favoriteDirectories,
    bool? showHiddenFiles,
    FileViewMode? fileViewMode,
    int? editorFontSize,
    bool? editorWordWrap,
    bool? editorMinimap,
    int? editorTabSize,
    String? terminalShell,
    int? terminalFontSize,
    int? terminalHistorySize,
    String? preferredAiProvider,
    String? lmStudioUrl,
    String? lmStudioModel,
    String? openaiApiKey,
    String? openaiModel,
    String? claudeApiKey,
    String? claudeModel,
    String? groqApiKey,
    String? groqModel,
    String? geminiApiKey,
    String? geminiModel,
    bool? aiCompanionEnabled,
    String? aiCompanionSuggestionFrequency,
    bool? sidebarCollapsed,
    bool? minimizeToTray,
    bool? closeToTray,
    bool? showTrayIcon,
    bool? startMinimized,
    bool? aiOverlayEnabled,
    bool? terminalOverlayEnabled,
    double? aiOverlayWidth,
    double? aiOverlayHeight,
    double? terminalOverlayWidth,
    double? terminalOverlayHeight,
    String? aiOverlayPosition,
    String? terminalOverlayPosition,
    bool? rememberOverlayPositions,
    double? aiOverlayX,
    double? aiOverlayY,
    double? terminalOverlayX,
    double? terminalOverlayY,
    String? hotkeyAiOverlay,
    String? hotkeyTerminalOverlay,
    String? hotkeyContextAction,
    String? hotkeyShowMainWindow,
    bool? hotkeysEnabled,
  }) {
    return Settings(
      projectsPath: projectsPath ?? this.projectsPath,
      theme: theme ?? this.theme,
      overlayShortcut: overlayShortcut ?? this.overlayShortcut,
      overlayEnabled: overlayEnabled ?? this.overlayEnabled,
      overlayHeight: overlayHeight ?? this.overlayHeight,
      defaultPhpVersion: defaultPhpVersion ?? this.defaultPhpVersion,
      fileManagerRootPath: fileManagerRootPath ?? this.fileManagerRootPath,
      favoriteDirectories: favoriteDirectories ?? this.favoriteDirectories,
      showHiddenFiles: showHiddenFiles ?? this.showHiddenFiles,
      fileViewMode: fileViewMode ?? this.fileViewMode,
      editorFontSize: editorFontSize ?? this.editorFontSize,
      editorWordWrap: editorWordWrap ?? this.editorWordWrap,
      editorMinimap: editorMinimap ?? this.editorMinimap,
      editorTabSize: editorTabSize ?? this.editorTabSize,
      terminalShell: terminalShell ?? this.terminalShell,
      terminalFontSize: terminalFontSize ?? this.terminalFontSize,
      terminalHistorySize: terminalHistorySize ?? this.terminalHistorySize,
      preferredAiProvider: preferredAiProvider ?? this.preferredAiProvider,
      lmStudioUrl: lmStudioUrl ?? this.lmStudioUrl,
      lmStudioModel: lmStudioModel ?? this.lmStudioModel,
      openaiApiKey: openaiApiKey ?? this.openaiApiKey,
      openaiModel: openaiModel ?? this.openaiModel,
      claudeApiKey: claudeApiKey ?? this.claudeApiKey,
      claudeModel: claudeModel ?? this.claudeModel,
      groqApiKey: groqApiKey ?? this.groqApiKey,
      groqModel: groqModel ?? this.groqModel,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      geminiModel: geminiModel ?? this.geminiModel,
      aiCompanionEnabled: aiCompanionEnabled ?? this.aiCompanionEnabled,
      aiCompanionSuggestionFrequency:
          aiCompanionSuggestionFrequency ?? this.aiCompanionSuggestionFrequency,
      sidebarCollapsed: sidebarCollapsed ?? this.sidebarCollapsed,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      closeToTray: closeToTray ?? this.closeToTray,
      showTrayIcon: showTrayIcon ?? this.showTrayIcon,
      startMinimized: startMinimized ?? this.startMinimized,
      aiOverlayEnabled: aiOverlayEnabled ?? this.aiOverlayEnabled,
      terminalOverlayEnabled:
          terminalOverlayEnabled ?? this.terminalOverlayEnabled,
      aiOverlayWidth: aiOverlayWidth ?? this.aiOverlayWidth,
      aiOverlayHeight: aiOverlayHeight ?? this.aiOverlayHeight,
      terminalOverlayWidth: terminalOverlayWidth ?? this.terminalOverlayWidth,
      terminalOverlayHeight:
          terminalOverlayHeight ?? this.terminalOverlayHeight,
      aiOverlayPosition: aiOverlayPosition ?? this.aiOverlayPosition,
      terminalOverlayPosition:
          terminalOverlayPosition ?? this.terminalOverlayPosition,
      rememberOverlayPositions:
          rememberOverlayPositions ?? this.rememberOverlayPositions,
      aiOverlayX: aiOverlayX ?? this.aiOverlayX,
      aiOverlayY: aiOverlayY ?? this.aiOverlayY,
      terminalOverlayX: terminalOverlayX ?? this.terminalOverlayX,
      terminalOverlayY: terminalOverlayY ?? this.terminalOverlayY,
      hotkeyAiOverlay: hotkeyAiOverlay ?? this.hotkeyAiOverlay,
      hotkeyTerminalOverlay:
          hotkeyTerminalOverlay ?? this.hotkeyTerminalOverlay,
      hotkeyContextAction: hotkeyContextAction ?? this.hotkeyContextAction,
      hotkeyShowMainWindow: hotkeyShowMainWindow ?? this.hotkeyShowMainWindow,
      hotkeysEnabled: hotkeysEnabled ?? this.hotkeysEnabled,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'projectsPath': projectsPath,
      'theme': theme.name,
      'overlayShortcut': overlayShortcut,
      'overlayEnabled': overlayEnabled,
      'overlayHeight': overlayHeight,
      'defaultPhpVersion': defaultPhpVersion,
      'fileManagerRootPath': fileManagerRootPath,
      'favoriteDirectories': favoriteDirectories,
      'showHiddenFiles': showHiddenFiles,
      'fileViewMode': fileViewMode.name,
      'editorFontSize': editorFontSize,
      'editorWordWrap': editorWordWrap,
      'editorMinimap': editorMinimap,
      'editorTabSize': editorTabSize,
      'terminalShell': terminalShell,
      'terminalFontSize': terminalFontSize,
      'terminalHistorySize': terminalHistorySize,
      'preferredAiProvider': preferredAiProvider,
      'lmStudioUrl': lmStudioUrl,
      'lmStudioModel': lmStudioModel,
      'openaiApiKey': openaiApiKey,
      'openaiModel': openaiModel,
      'claudeApiKey': claudeApiKey,
      'claudeModel': claudeModel,
      'groqApiKey': groqApiKey,
      'groqModel': groqModel,
      'geminiApiKey': geminiApiKey,
      'geminiModel': geminiModel,
      'aiCompanionEnabled': aiCompanionEnabled,
      'aiCompanionSuggestionFrequency': aiCompanionSuggestionFrequency,
      'sidebarCollapsed': sidebarCollapsed,
      'minimizeToTray': minimizeToTray,
      'closeToTray': closeToTray,
      'showTrayIcon': showTrayIcon,
      'startMinimized': startMinimized,
      'aiOverlayEnabled': aiOverlayEnabled,
      'terminalOverlayEnabled': terminalOverlayEnabled,
      'aiOverlayWidth': aiOverlayWidth,
      'aiOverlayHeight': aiOverlayHeight,
      'terminalOverlayWidth': terminalOverlayWidth,
      'terminalOverlayHeight': terminalOverlayHeight,
      'aiOverlayPosition': aiOverlayPosition,
      'terminalOverlayPosition': terminalOverlayPosition,
      'rememberOverlayPositions': rememberOverlayPositions,
      'aiOverlayX': aiOverlayX,
      'aiOverlayY': aiOverlayY,
      'terminalOverlayX': terminalOverlayX,
      'terminalOverlayY': terminalOverlayY,
      'hotkeyAiOverlay': hotkeyAiOverlay,
      'hotkeyTerminalOverlay': hotkeyTerminalOverlay,
      'hotkeyContextAction': hotkeyContextAction,
      'hotkeyShowMainWindow': hotkeyShowMainWindow,
      'hotkeysEnabled': hotkeysEnabled,
    };
  }

  static Settings fromJson(Object? json) {
    if (json is! Map) return Defaults.values;

    return Settings(
      projectsPath:
          (json['projectsPath'] as String?)?.trim().ifEmptyOrNull() ??
              Defaults.values.projectsPath,
      theme: _themeFromName(json['theme'] as String?) ?? Defaults.values.theme,
      overlayShortcut: (json['overlayShortcut'] as String?) ??
          Defaults.values.overlayShortcut,
      overlayEnabled:
          (json['overlayEnabled'] as bool?) ?? Defaults.values.overlayEnabled,
      overlayHeight: (json['overlayHeight'] as num?)?.toDouble() ??
          Defaults.values.overlayHeight,
      defaultPhpVersion: (json['defaultPhpVersion'] as String?) ??
          Defaults.values.defaultPhpVersion,
      fileManagerRootPath:
          (json['fileManagerRootPath'] as String?)?.trim().ifEmptyOrNull() ??
              Defaults.values.fileManagerRootPath,
      favoriteDirectories: (json['favoriteDirectories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          Defaults.values.favoriteDirectories,
      showHiddenFiles: (json['showHiddenFiles'] as bool?) ??
          Defaults.values.showHiddenFiles,
      fileViewMode: _viewModeFromName(json['fileViewMode'] as String?) ??
          Defaults.values.fileViewMode,
      editorFontSize:
          (json['editorFontSize'] as int?) ?? Defaults.values.editorFontSize,
      editorWordWrap:
          (json['editorWordWrap'] as bool?) ?? Defaults.values.editorWordWrap,
      editorMinimap:
          (json['editorMinimap'] as bool?) ?? Defaults.values.editorMinimap,
      editorTabSize:
          (json['editorTabSize'] as int?) ?? Defaults.values.editorTabSize,
      terminalShell:
          (json['terminalShell'] as String?) ?? Defaults.values.terminalShell,
      terminalFontSize: (json['terminalFontSize'] as int?) ??
          Defaults.values.terminalFontSize,
      terminalHistorySize: (json['terminalHistorySize'] as int?) ??
          Defaults.values.terminalHistorySize,
      preferredAiProvider: (json['preferredAiProvider'] as String?) ??
          Defaults.values.preferredAiProvider,
      lmStudioUrl:
          (json['lmStudioUrl'] as String?) ?? Defaults.values.lmStudioUrl,
      lmStudioModel:
          (json['lmStudioModel'] as String?) ?? Defaults.values.lmStudioModel,
      openaiApiKey:
          (json['openaiApiKey'] as String?) ?? Defaults.values.openaiApiKey,
      openaiModel:
          (json['openaiModel'] as String?) ?? Defaults.values.openaiModel,
      claudeApiKey:
          (json['claudeApiKey'] as String?) ?? Defaults.values.claudeApiKey,
      claudeModel:
          (json['claudeModel'] as String?) ?? Defaults.values.claudeModel,
      groqApiKey:
          (json['groqApiKey'] as String?) ?? Defaults.values.groqApiKey,
      groqModel: (json['groqModel'] as String?) ?? Defaults.values.groqModel,
      geminiApiKey:
          (json['geminiApiKey'] as String?) ?? Defaults.values.geminiApiKey,
      geminiModel:
          (json['geminiModel'] as String?) ?? Defaults.values.geminiModel,
      aiCompanionEnabled: (json['aiCompanionEnabled'] as bool?) ??
          Defaults.values.aiCompanionEnabled,
      aiCompanionSuggestionFrequency:
          (json['aiCompanionSuggestionFrequency'] as String?) ??
              Defaults.values.aiCompanionSuggestionFrequency,
      sidebarCollapsed: (json['sidebarCollapsed'] as bool?) ??
          Defaults.values.sidebarCollapsed,
      minimizeToTray:
          (json['minimizeToTray'] as bool?) ?? Defaults.values.minimizeToTray,
      closeToTray:
          (json['closeToTray'] as bool?) ?? Defaults.values.closeToTray,
      showTrayIcon:
          (json['showTrayIcon'] as bool?) ?? Defaults.values.showTrayIcon,
      startMinimized:
          (json['startMinimized'] as bool?) ?? Defaults.values.startMinimized,
      aiOverlayEnabled: (json['aiOverlayEnabled'] as bool?) ??
          Defaults.values.aiOverlayEnabled,
      terminalOverlayEnabled: (json['terminalOverlayEnabled'] as bool?) ??
          Defaults.values.terminalOverlayEnabled,
      aiOverlayWidth: (json['aiOverlayWidth'] as num?)?.toDouble() ??
          Defaults.values.aiOverlayWidth,
      aiOverlayHeight: (json['aiOverlayHeight'] as num?)?.toDouble() ??
          Defaults.values.aiOverlayHeight,
      terminalOverlayWidth: (json['terminalOverlayWidth'] as num?)?.toDouble() ??
          Defaults.values.terminalOverlayWidth,
      terminalOverlayHeight:
          (json['terminalOverlayHeight'] as num?)?.toDouble() ??
              Defaults.values.terminalOverlayHeight,
      aiOverlayPosition: (json['aiOverlayPosition'] as String?) ??
          Defaults.values.aiOverlayPosition,
      terminalOverlayPosition: (json['terminalOverlayPosition'] as String?) ??
          Defaults.values.terminalOverlayPosition,
      rememberOverlayPositions: (json['rememberOverlayPositions'] as bool?) ??
          Defaults.values.rememberOverlayPositions,
      aiOverlayX: (json['aiOverlayX'] as num?)?.toDouble(),
      aiOverlayY: (json['aiOverlayY'] as num?)?.toDouble(),
      terminalOverlayX: (json['terminalOverlayX'] as num?)?.toDouble(),
      terminalOverlayY: (json['terminalOverlayY'] as num?)?.toDouble(),
      hotkeyAiOverlay: (json['hotkeyAiOverlay'] as String?) ??
          Defaults.values.hotkeyAiOverlay,
      hotkeyTerminalOverlay: (json['hotkeyTerminalOverlay'] as String?) ??
          Defaults.values.hotkeyTerminalOverlay,
      hotkeyContextAction: (json['hotkeyContextAction'] as String?) ??
          Defaults.values.hotkeyContextAction,
      hotkeyShowMainWindow: (json['hotkeyShowMainWindow'] as String?) ??
          Defaults.values.hotkeyShowMainWindow,
      hotkeysEnabled:
          (json['hotkeysEnabled'] as bool?) ?? Defaults.values.hotkeysEnabled,
    );
  }
}

AppThemeMode? _themeFromName(String? name) {
  if (name == null) return null;
  return AppThemeMode.values.firstWhere(
    (t) => t.name == name,
    orElse: () => AppThemeMode.dark,
  );
}

FileViewMode? _viewModeFromName(String? name) {
  if (name == null) return null;
  return FileViewMode.values.firstWhere(
    (m) => m.name == name,
    orElse: () => FileViewMode.list,
  );
}

extension _IfEmptyOrNull on String {
  String? ifEmptyOrNull() => trim().isEmpty ? null : trim();
}

class Defaults {
  static const values = Settings(
    // Core
    projectsPath: '/home/sebzu/Projekty',
    theme: AppThemeMode.dark,
    overlayShortcut: 'CommandOrControl+Alt+E',
    overlayEnabled: true,
    overlayHeight: 400,
    defaultPhpVersion: '8.1',
    // File Manager
    fileManagerRootPath: '/home/sebzu/Projekty',
    favoriteDirectories: [],
    showHiddenFiles: false,
    fileViewMode: FileViewMode.list,
    // Editor
    editorFontSize: 14,
    editorWordWrap: true,
    editorMinimap: true,
    editorTabSize: 2,
    // Terminal
    terminalShell: '/bin/bash',
    terminalFontSize: 14,
    terminalHistorySize: 1000,
    // AI
    preferredAiProvider: 'lm-studio',
    lmStudioUrl: 'http://localhost:1234',
    lmStudioModel: '',
    openaiApiKey: '',
    openaiModel: 'gpt-4o',
    claudeApiKey: '',
    claudeModel: 'claude-sonnet-4-20250514',
    groqApiKey: '',
    groqModel: 'llama-3.3-70b-versatile',
    geminiApiKey: '',
    geminiModel: 'gemini-2.0-flash',
    // AI Companion
    aiCompanionEnabled: true,
    aiCompanionSuggestionFrequency: 'medium',
    // Sidebar
    sidebarCollapsed: false,
    // System Tray
    minimizeToTray: true,
    closeToTray: true,
    showTrayIcon: true,
    startMinimized: false,
    // Overlays
    aiOverlayEnabled: true,
    terminalOverlayEnabled: true,
    aiOverlayWidth: 400,
    aiOverlayHeight: 500,
    terminalOverlayWidth: 600,
    terminalOverlayHeight: 400,
    aiOverlayPosition: 'bottom-right',
    terminalOverlayPosition: 'bottom-center',
    rememberOverlayPositions: true,
    aiOverlayX: null,
    aiOverlayY: null,
    terminalOverlayX: null,
    terminalOverlayY: null,
    // Hotkeys
    hotkeyAiOverlay: 'CommandOrControl+Alt+A',
    hotkeyTerminalOverlay: 'CommandOrControl+Alt+T',
    hotkeyContextAction: 'CommandOrControl+Alt+H',
    hotkeyShowMainWindow: 'CommandOrControl+Alt+P',
    hotkeysEnabled: true,
  );
}
