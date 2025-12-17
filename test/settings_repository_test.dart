import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:pmstack_flutter/features/settings/data/settings_repository.dart';
import 'package:pmstack_flutter/features/settings/models/settings.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.baseDir);

  final String baseDir;

  @override
  Future<String?> getApplicationSupportPath() async => baseDir;
}

void main() {
  group('SettingsRepository', () {
    late Directory tempDir;
    late PathProviderPlatform oldInstance;
    late SettingsRepository repo;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('pmstack_settings_test_');
      oldInstance = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
      repo = SettingsRepository(fileName: 'settings.json');
    });

    tearDown(() {
      PathProviderPlatform.instance = oldInstance;
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('returns defaults when missing or invalid', () async {
      final loaded = await repo.load();
      expect(loaded.projectsPath, Defaults.values.projectsPath);

      final file = File(p.join(tempDir.path, 'settings.json'));
      await file.parent.create(recursive: true);
      await file.writeAsString('not json');

      final loaded2 = await repo.load();
      expect(loaded2.projectsPath, Defaults.values.projectsPath);
    });

    test('saves and loads settings', () async {
      const settings = Settings(
        projectsPath: '/work',
        theme: AppThemeMode.light,
        overlayShortcut: 'Ctrl+Alt+E',
        overlayEnabled: false,
        overlayHeight: 320,
        defaultPhpVersion: '8.2',
        fileManagerRootPath: '/home/test',
        favoriteDirectories: [],
        showHiddenFiles: false,
        fileViewMode: FileViewMode.list,
        editorFontSize: 14,
        editorWordWrap: true,
        editorMinimap: true,
        editorTabSize: 2,
        terminalShell: '/bin/bash',
        terminalFontSize: 14,
        terminalHistorySize: 1000,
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
        aiCompanionEnabled: true,
        aiCompanionSuggestionFrequency: 'medium',
        sidebarCollapsed: false,
        // System Tray settings
        minimizeToTray: true,
        closeToTray: true,
        showTrayIcon: true,
        startMinimized: false,
        // Overlay settings
        aiOverlayEnabled: true,
        terminalOverlayEnabled: true,
        aiOverlayWidth: 400,
        aiOverlayHeight: 500,
        terminalOverlayWidth: 600,
        terminalOverlayHeight: 400,
        aiOverlayPosition: 'bottom-right',
        terminalOverlayPosition: 'bottom-center',
        rememberOverlayPositions: true,
        // Hotkey settings
        hotkeyAiOverlay: 'CommandOrControl+Alt+A',
        hotkeyTerminalOverlay: 'CommandOrControl+Alt+T',
        hotkeyContextAction: 'CommandOrControl+Alt+H',
        hotkeyShowMainWindow: 'CommandOrControl+Alt+P',
        hotkeysEnabled: true,
      );

      await repo.save(settings);
      final loaded = await repo.load();

      expect(loaded.projectsPath, '/work');
      expect(loaded.theme, AppThemeMode.light);
      expect(loaded.overlayEnabled, isFalse);
      expect(loaded.overlayHeight, 320);
      expect(loaded.defaultPhpVersion, '8.2');
    });
  });
}
