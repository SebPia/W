import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';

/// Manager for creating separate terminal windows
class TerminalWindowManager {
  TerminalWindowManager._();
  static final instance = TerminalWindowManager._();

  final Map<String, WindowController> _windows = {};

  /// Open a new terminal window
  Future<String> openTerminalWindow({
    String? workingDirectory,
    String? title,
  }) async {
    final args = jsonEncode({
      'type': 'terminal',
      'workingDirectory': workingDirectory,
      'title': title ?? 'Terminal',
    });

    final config = WindowConfiguration(
      arguments: args,
      hiddenAtLaunch: false,
    );

    final window = await WindowController.create(config);
    await window.show();

    _windows[window.windowId] = window;
    return window.windowId;
  }

  /// Hide a terminal window
  Future<void> hideWindow(String windowId) async {
    final window = _windows[windowId];
    if (window != null) {
      await window.hide();
    }
  }

  /// Show a terminal window
  Future<void> showWindow(String windowId) async {
    final window = _windows[windowId];
    if (window != null) {
      await window.show();
    }
  }

  /// Get all open window IDs
  List<String> get openWindowIds => _windows.keys.toList();
}
