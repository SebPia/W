import 'dart:async';
import 'dart:ui';
import 'package:window_manager/window_manager.dart';

/// Service for managing the main application window.
/// Handles minimize to tray, window visibility, and close prevention.
class WindowManagerService with WindowListener {
  WindowManagerService._();

  static final WindowManagerService _instance = WindowManagerService._();
  static WindowManagerService get instance => _instance;

  bool _initialized = false;
  bool _minimizeToTray = true;
  bool _closeToTray = true;

  final _visibilityController = StreamController<bool>.broadcast();
  Stream<bool> get onVisibilityChanged => _visibilityController.stream;

  bool _isVisible = true;
  bool get isVisible => _isVisible;

  /// Initialize the window manager service.
  /// Must be called before runApp().
  Future<void> initialize({
    bool minimizeToTray = true,
    bool closeToTray = true,
    bool startMinimized = false,
  }) async {
    if (_initialized) return;

    _minimizeToTray = minimizeToTray;
    _closeToTray = closeToTray;

    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1200, 800),
      minimumSize: Size(800, 600),
      center: true,
      backgroundColor: Color(0x00000000),
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      if (startMinimized && _minimizeToTray) {
        await windowManager.hide();
        _isVisible = false;
      } else {
        await windowManager.show();
        await windowManager.focus();
        _isVisible = true;
      }
    });

    // Prevent close to handle it ourselves
    await windowManager.setPreventClose(true);

    windowManager.addListener(this);
    _initialized = true;
  }

  /// Update settings at runtime.
  void updateSettings({
    bool? minimizeToTray,
    bool? closeToTray,
  }) {
    if (minimizeToTray != null) _minimizeToTray = minimizeToTray;
    if (closeToTray != null) _closeToTray = closeToTray;
  }

  /// Show the main window and bring it to focus.
  Future<void> showMainWindow() async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setSkipTaskbar(false);
    _isVisible = true;
    _visibilityController.add(true);
  }

  /// Hide the main window (minimize to tray).
  Future<void> hideToTray() async {
    if (_minimizeToTray) {
      await windowManager.hide();
      await windowManager.setSkipTaskbar(true);
      _isVisible = false;
      _visibilityController.add(false);
    } else {
      await windowManager.minimize();
    }
  }

  /// Toggle window visibility.
  Future<void> toggleVisibility() async {
    if (_isVisible) {
      await hideToTray();
    } else {
      await showMainWindow();
    }
  }

  /// Minimize the window.
  Future<void> minimize() async {
    if (_minimizeToTray) {
      await hideToTray();
    } else {
      await windowManager.minimize();
    }
  }

  /// Quit the application completely.
  Future<void> quit() async {
    await windowManager.setPreventClose(false);
    await windowManager.close();
  }

  @override
  void onWindowClose() async {
    if (_closeToTray) {
      await hideToTray();
    } else {
      await quit();
    }
  }

  @override
  void onWindowMinimize() {
    if (_minimizeToTray) {
      hideToTray();
    }
  }

  @override
  void onWindowFocus() {
    _isVisible = true;
    _visibilityController.add(true);
  }

  @override
  void onWindowBlur() {
    // Window lost focus but is still visible
  }

  @override
  void onWindowRestore() {
    _isVisible = true;
    _visibilityController.add(true);
  }

  void dispose() {
    windowManager.removeListener(this);
    _visibilityController.close();
  }
}
