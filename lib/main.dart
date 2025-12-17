import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'plugins/plugin_registry.dart';
import 'features/plugins/services/plugin_manager.dart';
import 'providers/app_initialization_provider.dart';
import 'services/window/window_manager_service.dart';
import 'services/tray/tray_service.dart';
import 'services/init/first_init_service.dart';
// import 'services/hotkey/hotkey_service.dart';  // Disabled: hotkey_manager removed from pubspec
import 'services/window/overlay_window_manager.dart';
import 'features/settings/models/settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check for first-run and perform initial setup
  await FirstInitService.instance.initialize();
  if (FirstInitService.instance.isFirstRun) {
    await FirstInitService.instance.performFirstRunSetup();
  }

  // Initialize desktop services only on desktop platforms
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    await _initializeDesktopServices();
  }

  // Register all plugin implementations
  PluginRegistry.registerAll();

  // Initialize the plugin manager
  await PluginManager.instance.initialize();

  runApp(
    ProviderScope(
      overrides: [
        // Trigger app initialization when the app starts
        FutureProvider.family(
          (ref, key) => ref.watch(appInitializationProvider.future),
        ),
      ],
      child: const App(),
    ),
  );
}

/// Initialize desktop-specific services (tray, hotkeys, window management).
Future<void> _initializeDesktopServices() async {
  final settings = Defaults.values;

  // Initialize window manager
  await WindowManagerService.instance.initialize(
    minimizeToTray: settings.minimizeToTray,
    closeToTray: settings.closeToTray,
    startMinimized: settings.startMinimized,
  );

  // Initialize tray service
  if (settings.showTrayIcon) {
    await TrayService.instance.initialize();

    // Set up tray callbacks
    TrayService.instance.onToggleAiOverlay = () {
      OverlayWindowManager.instance.toggleAiOverlay();
      TrayService.instance.setOverlayState(
        aiOverlayVisible: OverlayWindowManager.instance.isAiOverlayVisible,
      );
    };

    TrayService.instance.onToggleTerminalOverlay = () {
      OverlayWindowManager.instance.toggleTerminalOverlay();
      TrayService.instance.setOverlayState(
        terminalOverlayVisible:
            OverlayWindowManager.instance.isTerminalOverlayVisible,
      );
    };

    TrayService.instance.onContextAction = () {
      // This will be connected to the AI help modal later
      WindowManagerService.instance.showMainWindow();
    };

    // Double-click tray icon to show main window
    TrayService.instance.onTrayClick.listen((_) {
      WindowManagerService.instance.toggleVisibility();
    });
  }

  // Initialize hotkey service - DISABLED due to snap/Linux build issues with keybinder-3.0
  // await HotkeyService.instance.initialize();

  // if (settings.hotkeysEnabled) {
  //   // Set up hotkey callbacks
  //   HotkeyService.instance.onAiOverlayHotkey = () {
  //     OverlayWindowManager.instance.toggleAiOverlay();
  //     if (settings.showTrayIcon) {
  //       TrayService.instance.setOverlayState(
  //         aiOverlayVisible: OverlayWindowManager.instance.isAiOverlayVisible,
  //       );
  //     }
  //   };

  //   HotkeyService.instance.onTerminalOverlayHotkey = () {
  //     OverlayWindowManager.instance.toggleTerminalOverlay();
  //     if (settings.showTrayIcon) {
  //       TrayService.instance.setOverlayState(
  //         terminalOverlayVisible:
  //             OverlayWindowManager.instance.isTerminalOverlayVisible,
  //       );
  //     }
  //   };

  //   HotkeyService.instance.onContextActionHotkey = () {
  //     WindowManagerService.instance.showMainWindow();
  //     // Will trigger AI help modal
  //   };

  //   HotkeyService.instance.onShowMainWindowHotkey = () {
  //     WindowManagerService.instance.showMainWindow();
  //   };

  //   // Register hotkeys
  //   await HotkeyService.instance.registerHotkeys(
  //     aiOverlayShortcut: settings.hotkeyAiOverlay,
  //     terminalOverlayShortcut: settings.hotkeyTerminalOverlay,
  //     contextActionShortcut: settings.hotkeyContextAction,
  //     showMainWindowShortcut: settings.hotkeyShowMainWindow,
  //     enabled: settings.hotkeysEnabled,
  //   );
  // }
}
