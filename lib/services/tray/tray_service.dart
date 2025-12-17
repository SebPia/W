import 'dart:async';

/// Callback type for tray menu actions.
typedef TrayActionCallback = void Function();

/// TrayService - currently disabled due to snap/Linux build issues with tray_manager.
/// This is a no-op stub. Re-enable tray_manager in pubspec.yaml and restore the
/// original implementation when building with non-snap Flutter or for Windows/macOS.
class TrayService {
  TrayService._();

  static final TrayService _instance = TrayService._();
  static TrayService get instance => _instance;

  TrayActionCallback? onToggleAiOverlay;
  TrayActionCallback? onToggleTerminalOverlay;
  TrayActionCallback? onContextAction;
  TrayActionCallback? onOpenSettings;

  final _trayClickController = StreamController<void>.broadcast();
  Stream<void> get onTrayClick => _trayClickController.stream;

  /// Initialize - no-op (tray_manager disabled).
  Future<void> initialize({String? iconPath}) async {
    // No-op: tray_manager disabled due to snap/Linux glib incompatibility
  }

  /// Update the overlay visibility state - no-op.
  Future<void> setOverlayState({
    bool? aiOverlayVisible,
    bool? terminalOverlayVisible,
  }) async {
    // No-op
  }

  /// Set the tray tooltip text - no-op.
  Future<void> setToolTip(String tooltip) async {
    // No-op
  }

  /// Update the tray icon - no-op.
  Future<void> setIcon(String iconPath) async {
    // No-op
  }

  /// Destroy - no-op.
  Future<void> destroy() async {
    // No-op
  }

  void dispose() {
    _trayClickController.close();
  }
}
