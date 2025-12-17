import 'dart:async';
import 'package:flutter/foundation.dart';

/// Manages overlay windows (AI chat, terminal) visibility state.
/// For now, this manages in-app overlay panels. Multi-window support
/// can be added in a future enhancement.
class OverlayWindowManager {
  OverlayWindowManager._();

  static final OverlayWindowManager _instance = OverlayWindowManager._();
  static OverlayWindowManager get instance => _instance;

  bool _aiOverlayVisible = false;
  bool _terminalOverlayVisible = false;

  final _aiOverlayVisibilityController = StreamController<bool>.broadcast();
  final _terminalOverlayVisibilityController = StreamController<bool>.broadcast();

  Stream<bool> get onAiOverlayVisibilityChanged => _aiOverlayVisibilityController.stream;
  Stream<bool> get onTerminalOverlayVisibilityChanged => _terminalOverlayVisibilityController.stream;

  bool get isAiOverlayVisible => _aiOverlayVisible;
  bool get isTerminalOverlayVisible => _terminalOverlayVisible;

  /// Toggle the AI overlay.
  void toggleAiOverlay() {
    _aiOverlayVisible = !_aiOverlayVisible;
    _aiOverlayVisibilityController.add(_aiOverlayVisible);
    debugPrint('AI overlay toggled: $_aiOverlayVisible');
  }

  /// Show the AI overlay.
  void showAiOverlay() {
    if (!_aiOverlayVisible) {
      _aiOverlayVisible = true;
      _aiOverlayVisibilityController.add(true);
    }
  }

  /// Hide the AI overlay.
  void hideAiOverlay() {
    if (_aiOverlayVisible) {
      _aiOverlayVisible = false;
      _aiOverlayVisibilityController.add(false);
    }
  }

  /// Toggle the terminal overlay.
  void toggleTerminalOverlay() {
    _terminalOverlayVisible = !_terminalOverlayVisible;
    _terminalOverlayVisibilityController.add(_terminalOverlayVisible);
    debugPrint('Terminal overlay toggled: $_terminalOverlayVisible');
  }

  /// Show the terminal overlay.
  void showTerminalOverlay() {
    if (!_terminalOverlayVisible) {
      _terminalOverlayVisible = true;
      _terminalOverlayVisibilityController.add(true);
    }
  }

  /// Hide the terminal overlay.
  void hideTerminalOverlay() {
    if (_terminalOverlayVisible) {
      _terminalOverlayVisible = false;
      _terminalOverlayVisibilityController.add(false);
    }
  }

  /// Hide all overlays.
  void hideAllOverlays() {
    hideAiOverlay();
    hideTerminalOverlay();
  }

  void dispose() {
    _aiOverlayVisibilityController.close();
    _terminalOverlayVisibilityController.close();
  }
}
