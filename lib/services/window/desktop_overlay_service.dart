import 'dart:async';
import 'package:flutter/foundation.dart';

/// Service for managing desktop overlay visibility state.
/// Controls floating overlay widgets in the app (app launcher, help icon).
class DesktopOverlayService {
  DesktopOverlayService._();
  static final DesktopOverlayService _instance = DesktopOverlayService._();
  static DesktopOverlayService get instance => _instance;

  bool _appLauncherVisible = true;
  bool _helpOverlayVisible = true;

  final _appLauncherController = StreamController<bool>.broadcast();
  final _helpOverlayController = StreamController<bool>.broadcast();

  Stream<bool> get onAppLauncherVisibilityChanged => _appLauncherController.stream;
  Stream<bool> get onHelpOverlayVisibilityChanged => _helpOverlayController.stream;

  bool get isAppLauncherVisible => _appLauncherVisible;
  bool get isHelpOverlayVisible => _helpOverlayVisible;

  bool _initialized = false;

  /// Initialize the desktop overlay service
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    debugPrint('DesktopOverlayService initialized');
  }

  /// Show the app launcher overlay
  void showAppLauncherOverlay() {
    if (!_appLauncherVisible) {
      _appLauncherVisible = true;
      _appLauncherController.add(true);
    }
  }

  /// Hide the app launcher overlay
  void hideAppLauncherOverlay() {
    if (_appLauncherVisible) {
      _appLauncherVisible = false;
      _appLauncherController.add(false);
    }
  }

  /// Toggle app launcher overlay visibility
  void toggleAppLauncherOverlay() {
    _appLauncherVisible = !_appLauncherVisible;
    _appLauncherController.add(_appLauncherVisible);
    debugPrint('App launcher overlay toggled: $_appLauncherVisible');
  }

  /// Show the help overlay
  void showHelpOverlay() {
    if (!_helpOverlayVisible) {
      _helpOverlayVisible = true;
      _helpOverlayController.add(true);
    }
  }

  /// Hide the help overlay
  void hideHelpOverlay() {
    if (_helpOverlayVisible) {
      _helpOverlayVisible = false;
      _helpOverlayController.add(false);
    }
  }

  /// Toggle help overlay visibility
  void toggleHelpOverlay() {
    _helpOverlayVisible = !_helpOverlayVisible;
    _helpOverlayController.add(_helpOverlayVisible);
    debugPrint('Help overlay toggled: $_helpOverlayVisible');
  }

  /// Show all overlay windows
  void showAllOverlays() {
    showAppLauncherOverlay();
    showHelpOverlay();
  }

  /// Hide all overlay windows
  void hideAllOverlays() {
    hideAppLauncherOverlay();
    hideHelpOverlay();
  }

  /// Dispose resources
  void dispose() {
    _appLauncherController.close();
    _helpOverlayController.close();
    _initialized = false;
  }
}
