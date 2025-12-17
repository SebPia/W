/// Callback type for hotkey actions.
typedef HotkeyActionCallback = void Function();

/*
/// Service for managing global system hotkeys - DISABLED
class HotkeyService {
  HotkeyService._();

  static final HotkeyService _instance = HotkeyService._();
  static HotkeyService get instance => _instance;

  bool _initialized = false;
  bool _enabled = true;

  final Map<String, HotKey> _registeredHotkeys = {};

  HotkeyActionCallback? onAiOverlayHotkey;
  HotkeyActionCallback? onTerminalOverlayHotkey;
  HotkeyActionCallback? onContextActionHotkey;
  HotkeyActionCallback? onShowMainWindowHotkey;

  /// Initialize the hotkey service.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
  }

  /// Register all hotkeys based on settings.
  Future<void> registerHotkeys({
    required String aiOverlayShortcut,
    required String terminalOverlayShortcut,
    required String contextActionShortcut,
    required String showMainWindowShortcut,
    required bool enabled,
  }) async {
    // Unregister existing hotkeys first
    await unregisterAllHotkeys();

    _enabled = enabled;
    if (!_enabled) return;

    // Register AI overlay hotkey
    await _registerHotkey(
      'ai_overlay',
      aiOverlayShortcut,
      () => onAiOverlayHotkey?.call(),
    );

    // Register terminal overlay hotkey
    await _registerHotkey(
      'terminal_overlay',
      terminalOverlayShortcut,
      () => onTerminalOverlayHotkey?.call(),
    );

    // Register context action hotkey
    await _registerHotkey(
      'context_action',
      contextActionShortcut,
      () => onContextActionHotkey?.call(),
    );

    // Register show main window hotkey
    await _registerHotkey(
      'show_main_window',
      showMainWindowShortcut,
      () => onShowMainWindowHotkey?.call(),
    );
  }

  Future<void> _registerHotkey(
    String id,
    String shortcutString,
    void Function() callback,
  ) async {
    try {
      final hotKey = _parseHotKey(shortcutString);
      if (hotKey == null) return;

      await hotKeyManager.register(
        hotKey,
        keyDownHandler: (hotKey) {
          callback();
        },
      );

      _registeredHotkeys[id] = hotKey;
    } catch (e) {
      // Hotkey registration failed (might be in use by another app)
      debugPrint('Failed to register hotkey $id ($shortcutString): $e');
    }
  }

  /// Parse a shortcut string like "CommandOrControl+Alt+A" into a HotKey.
  HotKey? _parseHotKey(String shortcutString) {
    if (shortcutString.isEmpty) return null;

    final parts = shortcutString.split('+');
    if (parts.isEmpty) return null;

    PhysicalKeyboardKey? keyCode;
    final modifiers = <HotKeyModifier>[];

    for (final part in parts) {
      final normalized = part.trim().toLowerCase();

      // Check for modifiers
      if (normalized == 'commandorcontrol' || normalized == 'cmdorctrl') {
        if (Platform.isMacOS) {
          modifiers.add(HotKeyModifier.meta);
        } else {
          modifiers.add(HotKeyModifier.control);
        }
      } else if (normalized == 'control' || normalized == 'ctrl') {
        modifiers.add(HotKeyModifier.control);
      } else if (normalized == 'command' ||
          normalized == 'cmd' ||
          normalized == 'meta') {
        modifiers.add(HotKeyModifier.meta);
      } else if (normalized == 'alt' || normalized == 'option') {
        modifiers.add(HotKeyModifier.alt);
      } else if (normalized == 'shift') {
        modifiers.add(HotKeyModifier.shift);
      } else {
        // It's a key
        keyCode = _parseKeyCode(normalized);
      }
    }

    if (keyCode == null) return null;

    return HotKey(
      key: keyCode,
      modifiers: modifiers,
      scope: HotKeyScope.system,
    );
  }

  PhysicalKeyboardKey? _parseKeyCode(String key) {
    // Handle single characters
    if (key.length == 1) {
      final char = key.toUpperCase();
      switch (char) {
        case 'A':
          return PhysicalKeyboardKey.keyA;
        case 'B':
          return PhysicalKeyboardKey.keyB;
        case 'C':
          return PhysicalKeyboardKey.keyC;
        case 'D':
          return PhysicalKeyboardKey.keyD;
        case 'E':
          return PhysicalKeyboardKey.keyE;
        case 'F':
          return PhysicalKeyboardKey.keyF;
        case 'G':
          return PhysicalKeyboardKey.keyG;
        case 'H':
          return PhysicalKeyboardKey.keyH;
        case 'I':
          return PhysicalKeyboardKey.keyI;
        case 'J':
          return PhysicalKeyboardKey.keyJ;
        case 'K':
          return PhysicalKeyboardKey.keyK;
        case 'L':
          return PhysicalKeyboardKey.keyL;
        case 'M':
          return PhysicalKeyboardKey.keyM;
        case 'N':
          return PhysicalKeyboardKey.keyN;
        case 'O':
          return PhysicalKeyboardKey.keyO;
        case 'P':
          return PhysicalKeyboardKey.keyP;
        case 'Q':
          return PhysicalKeyboardKey.keyQ;
        case 'R':
          return PhysicalKeyboardKey.keyR;
        case 'S':
          return PhysicalKeyboardKey.keyS;
        case 'T':
          return PhysicalKeyboardKey.keyT;
        case 'U':
          return PhysicalKeyboardKey.keyU;
        case 'V':
          return PhysicalKeyboardKey.keyV;
        case 'W':
          return PhysicalKeyboardKey.keyW;
        case 'X':
          return PhysicalKeyboardKey.keyX;
        case 'Y':
          return PhysicalKeyboardKey.keyY;
        case 'Z':
          return PhysicalKeyboardKey.keyZ;
        case '0':
          return PhysicalKeyboardKey.digit0;
        case '1':
          return PhysicalKeyboardKey.digit1;
        case '2':
          return PhysicalKeyboardKey.digit2;
        case '3':
          return PhysicalKeyboardKey.digit3;
        case '4':
          return PhysicalKeyboardKey.digit4;
        case '5':
          return PhysicalKeyboardKey.digit5;
        case '6':
          return PhysicalKeyboardKey.digit6;
        case '7':
          return PhysicalKeyboardKey.digit7;
        case '8':
          return PhysicalKeyboardKey.digit8;
        case '9':
          return PhysicalKeyboardKey.digit9;
      }
    }

    // Handle special keys
    switch (key.toLowerCase()) {
      case 'space':
        return PhysicalKeyboardKey.space;
      case 'enter':
        return PhysicalKeyboardKey.enter;
      case 'escape':
        return PhysicalKeyboardKey.escape;
      case 'backspace':
        return PhysicalKeyboardKey.backspace;
      case 'tab':
        return PhysicalKeyboardKey.tab;
      case 'delete':
        return PhysicalKeyboardKey.delete;
      case 'home':
        return PhysicalKeyboardKey.home;
      case 'end':
        return PhysicalKeyboardKey.end;
      case 'pageup':
        return PhysicalKeyboardKey.pageUp;
      case 'pagedown':
        return PhysicalKeyboardKey.pageDown;
      case 'arrowup':
        return PhysicalKeyboardKey.arrowUp;
      case 'arrowdown':
        return PhysicalKeyboardKey.arrowDown;
      case 'arrowleft':
        return PhysicalKeyboardKey.arrowLeft;
      case 'arrowright':
        return PhysicalKeyboardKey.arrowRight;
      case 'f1':
        return PhysicalKeyboardKey.f1;
      case 'f2':
        return PhysicalKeyboardKey.f2;
      case 'f3':
        return PhysicalKeyboardKey.f3;
      case 'f4':
        return PhysicalKeyboardKey.f4;
      case 'f5':
        return PhysicalKeyboardKey.f5;
      case 'f6':
        return PhysicalKeyboardKey.f6;
      case 'f7':
        return PhysicalKeyboardKey.f7;
      case 'f8':
        return PhysicalKeyboardKey.f8;
      case 'f9':
        return PhysicalKeyboardKey.f9;
      case 'f10':
        return PhysicalKeyboardKey.f10;
      case 'f11':
        return PhysicalKeyboardKey.f11;
      case 'f12':
        return PhysicalKeyboardKey.f12;
    }

    return null;
  }

  /// Convert a HotKey to a human-readable string.
  String hotkeyToString(HotKey hotKey) {
    final parts = <String>[];

    for (final modifier in hotKey.modifiers ?? <HotKeyModifier>[]) {
      switch (modifier) {
        case HotKeyModifier.control:
          parts.add(Platform.isMacOS ? 'Ctrl' : 'Ctrl');
          break;
        case HotKeyModifier.meta:
          parts.add(Platform.isMacOS ? 'Cmd' : 'Win');
          break;
        case HotKeyModifier.alt:
          parts.add(Platform.isMacOS ? 'Option' : 'Alt');
          break;
        case HotKeyModifier.shift:
          parts.add('Shift');
          break;
        default:
          break;
      }
    }

    parts.add(_keyCodeToString(hotKey.key));

    return parts.join('+');
  }

  String _keyCodeToString(KeyboardKey keyCode) {
    if (keyCode is PhysicalKeyboardKey) {
      final debugName = keyCode.debugName ?? '';
      // Convert "Key A" to "A", "Digit 1" to "1", etc.
      if (debugName.startsWith('Key ')) {
        return debugName.substring(4).toUpperCase();
      }
      if (debugName.startsWith('Digit ')) {
        return debugName.substring(6);
      }
      return debugName;
    }
    // Fallback for other key types
    return keyCode.toString().split('.').last;
  }

  /// Unregister all hotkeys.
  Future<void> unregisterAllHotkeys() async {
    for (final hotKey in _registeredHotkeys.values) {
      await hotKeyManager.unregister(hotKey);
    }
    _registeredHotkeys.clear();
  }

  /// Enable or disable hotkeys.
  Future<void> setEnabled(bool enabled) async {
    if (_enabled == enabled) return;
    _enabled = enabled;

    if (!_enabled) {
      await unregisterAllHotkeys();
    }
  }

  void dispose() {
    unregisterAllHotkeys();
  }
}
*/

// Stub implementation
class HotkeyService {
  HotkeyService._();
  static final HotkeyService _instance = HotkeyService._();
  static HotkeyService get instance => _instance;

  Future<void> initialize() async {}
  Future<void> registerHotkeys({
    required String aiOverlayShortcut,
    required String terminalOverlayShortcut,
    required String contextActionShortcut,
    required String showMainWindowShortcut,
    required bool enabled,
  }) async {}
  Future<void> unregisterAllHotkeys() async {}
  Future<void> setEnabled(bool enabled) async {}
  void dispose() {}
}
