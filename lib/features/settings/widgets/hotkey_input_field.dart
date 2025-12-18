import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A widget that captures keyboard shortcuts for hotkey configuration.
class HotkeyInputField extends StatefulWidget {
  const HotkeyInputField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<HotkeyInputField> createState() => _HotkeyInputFieldState();
}

class _HotkeyInputFieldState extends State<HotkeyInputField> {
  bool _isCapturing = false;
  final FocusNode _focusNode = FocusNode();
  String _currentValue = '';

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  void didUpdateWidget(HotkeyInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _currentValue = widget.value;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _startCapturing() {
    if (!widget.enabled) return;
    setState(() {
      _isCapturing = true;
    });
    _focusNode.requestFocus();
  }

  void _stopCapturing() {
    setState(() {
      _isCapturing = false;
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (!_isCapturing) return;
    if (event is! KeyDownEvent) return;

    // Ignore modifier-only keys
    if (_isModifierKey(event.logicalKey)) return;

    final modifiers = <String>[];

    // Check modifiers
    if (HardwareKeyboard.instance.isControlPressed) {
      modifiers.add(Platform.isMacOS ? 'Control' : 'Ctrl');
    }
    if (HardwareKeyboard.instance.isMetaPressed) {
      modifiers.add(Platform.isMacOS ? 'Cmd' : 'Win');
    }
    if (HardwareKeyboard.instance.isAltPressed) {
      modifiers.add(Platform.isMacOS ? 'Option' : 'Alt');
    }
    if (HardwareKeyboard.instance.isShiftPressed) {
      modifiers.add('Shift');
    }

    // Get the key name
    final keyName = _getKeyName(event.logicalKey);
    if (keyName == null) return;

    // Build the shortcut string
    final parts = [...modifiers, keyName];
    final shortcut = parts.join('+');

    // Convert to standard format for storage
    final storageFormat = _toStorageFormat(modifiers, keyName);

    setState(() {
      _currentValue = shortcut;
      _isCapturing = false;
    });

    widget.onChanged(storageFormat);
  }

  bool _isModifierKey(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight ||
        key == LogicalKeyboardKey.metaLeft ||
        key == LogicalKeyboardKey.metaRight ||
        key == LogicalKeyboardKey.altLeft ||
        key == LogicalKeyboardKey.altRight ||
        key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight;
  }

  String? _getKeyName(LogicalKeyboardKey key) {
    final keyLabel = key.keyLabel;
    if (keyLabel.isNotEmpty && keyLabel.length == 1) {
      return keyLabel.toUpperCase();
    }

    // Handle special keys
    if (key == LogicalKeyboardKey.space) return 'Space';
    if (key == LogicalKeyboardKey.enter) return 'Enter';
    if (key == LogicalKeyboardKey.escape) return 'Escape';
    if (key == LogicalKeyboardKey.backspace) return 'Backspace';
    if (key == LogicalKeyboardKey.tab) return 'Tab';
    if (key == LogicalKeyboardKey.delete) return 'Delete';
    if (key == LogicalKeyboardKey.home) return 'Home';
    if (key == LogicalKeyboardKey.end) return 'End';
    if (key == LogicalKeyboardKey.pageUp) return 'PageUp';
    if (key == LogicalKeyboardKey.pageDown) return 'PageDown';
    if (key == LogicalKeyboardKey.arrowUp) return 'ArrowUp';
    if (key == LogicalKeyboardKey.arrowDown) return 'ArrowDown';
    if (key == LogicalKeyboardKey.arrowLeft) return 'ArrowLeft';
    if (key == LogicalKeyboardKey.arrowRight) return 'ArrowRight';
    if (key == LogicalKeyboardKey.f1) return 'F1';
    if (key == LogicalKeyboardKey.f2) return 'F2';
    if (key == LogicalKeyboardKey.f3) return 'F3';
    if (key == LogicalKeyboardKey.f4) return 'F4';
    if (key == LogicalKeyboardKey.f5) return 'F5';
    if (key == LogicalKeyboardKey.f6) return 'F6';
    if (key == LogicalKeyboardKey.f7) return 'F7';
    if (key == LogicalKeyboardKey.f8) return 'F8';
    if (key == LogicalKeyboardKey.f9) return 'F9';
    if (key == LogicalKeyboardKey.f10) return 'F10';
    if (key == LogicalKeyboardKey.f11) return 'F11';
    if (key == LogicalKeyboardKey.f12) return 'F12';

    return null;
  }

  String _toStorageFormat(List<String> modifiers, String key) {
    final parts = <String>[];

    for (final mod in modifiers) {
      if (mod == 'Ctrl' || mod == 'Control') {
        parts.add('CommandOrControl');
      } else if (mod == 'Cmd' || mod == 'Win') {
        parts.add('CommandOrControl');
      } else if (mod == 'Alt' || mod == 'Option') {
        parts.add('Alt');
      } else if (mod == 'Shift') {
        parts.add('Shift');
      }
    }

    parts.add(key);
    return parts.join('+');
  }

  String _formatDisplayValue(String value) {
    if (value.isEmpty) return 'Not set';

    // Convert storage format to display format
    return value
        .replaceAll('CommandOrControl', Platform.isMacOS ? 'Cmd' : 'Ctrl')
        .replaceAll('Control', Platform.isMacOS ? 'Ctrl' : 'Ctrl')
        .replaceAll('Meta', Platform.isMacOS ? 'Cmd' : 'Win');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        KeyboardListener(
          focusNode: _focusNode,
          onKeyEvent: _handleKeyEvent,
          child: GestureDetector(
            onTap: _startCapturing,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _isCapturing
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isCapturing
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline.withValues(alpha: 0.5),
                  width: _isCapturing ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isCapturing
                          ? 'Press a key combination...'
                          : _formatDisplayValue(_currentValue),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _isCapturing
                            ? theme.colorScheme.onPrimaryContainer
                            : widget.enabled
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  if (_isCapturing)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: _stopCapturing,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  else if (widget.enabled)
                    Icon(
                      Icons.keyboard,
                      size: 18,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
