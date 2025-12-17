import 'package:flutter/material.dart';
import '../models/settings.dart';
import 'hotkey_input_field.dart';

/// Settings section for system tray, overlay, and hotkey configuration.
class TraySettingsSection extends StatelessWidget {
  const TraySettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final Settings settings;
  final ValueChanged<Settings> onSettingsChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // System Tray Section
          _buildSectionHeader(theme, 'System Tray'),
          const SizedBox(height: 16),
          _buildSwitchTile(
            theme,
            title: 'Show tray icon',
            subtitle: 'Display an icon in the system tray',
            value: settings.showTrayIcon,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(showTrayIcon: value));
            },
          ),
          _buildSwitchTile(
            theme,
            title: 'Minimize to tray',
            subtitle: 'Hide window from taskbar when minimized',
            value: settings.minimizeToTray,
            onChanged: settings.showTrayIcon
                ? (value) {
                    onSettingsChanged(settings.copyWith(minimizeToTray: value));
                  }
                : null,
          ),
          _buildSwitchTile(
            theme,
            title: 'Close to tray',
            subtitle: 'Minimize to tray instead of quitting when closing window',
            value: settings.closeToTray,
            onChanged: settings.showTrayIcon
                ? (value) {
                    onSettingsChanged(settings.copyWith(closeToTray: value));
                  }
                : null,
          ),
          _buildSwitchTile(
            theme,
            title: 'Start minimized',
            subtitle: 'Start the app minimized to tray',
            value: settings.startMinimized,
            onChanged: settings.showTrayIcon && settings.minimizeToTray
                ? (value) {
                    onSettingsChanged(settings.copyWith(startMinimized: value));
                  }
                : null,
          ),

          const SizedBox(height: 32),

          // Overlays Section
          _buildSectionHeader(theme, 'Overlay Windows'),
          const SizedBox(height: 16),
          _buildSwitchTile(
            theme,
            title: 'AI Chat overlay',
            subtitle: 'Enable floating AI chat window',
            value: settings.aiOverlayEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(aiOverlayEnabled: value));
            },
          ),
          _buildSwitchTile(
            theme,
            title: 'Terminal overlay',
            subtitle: 'Enable floating terminal window',
            value: settings.terminalOverlayEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(terminalOverlayEnabled: value));
            },
          ),
          _buildSwitchTile(
            theme,
            title: 'Remember overlay positions',
            subtitle: 'Save and restore overlay window positions',
            value: settings.rememberOverlayPositions,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(rememberOverlayPositions: value));
            },
          ),

          const SizedBox(height: 32),

          // Global Hotkeys Section
          _buildSectionHeader(theme, 'Global Hotkeys'),
          const SizedBox(height: 8),
          Text(
            'These shortcuts work even when the app is minimized',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(153),
            ),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile(
            theme,
            title: 'Enable global hotkeys',
            subtitle: 'Register system-wide keyboard shortcuts',
            value: settings.hotkeysEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(hotkeysEnabled: value));
            },
          ),

          const SizedBox(height: 16),

          HotkeyInputField(
            label: 'Toggle AI Chat',
            value: settings.hotkeyAiOverlay,
            enabled: settings.hotkeysEnabled && settings.aiOverlayEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(hotkeyAiOverlay: value));
            },
          ),

          const SizedBox(height: 16),

          HotkeyInputField(
            label: 'Toggle Terminal',
            value: settings.hotkeyTerminalOverlay,
            enabled: settings.hotkeysEnabled && settings.terminalOverlayEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(hotkeyTerminalOverlay: value));
            },
          ),

          const SizedBox(height: 16),

          HotkeyInputField(
            label: 'Ask AI for Help',
            value: settings.hotkeyContextAction,
            enabled: settings.hotkeysEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(hotkeyContextAction: value));
            },
          ),

          const SizedBox(height: 16),

          HotkeyInputField(
            label: 'Show Main Window',
            value: settings.hotkeyShowMainWindow,
            enabled: settings.hotkeysEnabled,
            onChanged: (value) {
              onSettingsChanged(settings.copyWith(hotkeyShowMainWindow: value));
            },
          ),

          const SizedBox(height: 24),

          // Reset hotkeys button
          OutlinedButton.icon(
            onPressed: settings.hotkeysEnabled
                ? () {
                    onSettingsChanged(settings.copyWith(
                      hotkeyAiOverlay: Defaults.values.hotkeyAiOverlay,
                      hotkeyTerminalOverlay: Defaults.values.hotkeyTerminalOverlay,
                      hotkeyContextAction: Defaults.values.hotkeyContextAction,
                      hotkeyShowMainWindow: Defaults.values.hotkeyShowMainWindow,
                    ));
                  }
                : null,
            icon: const Icon(Icons.refresh),
            label: const Text('Reset to defaults'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildSwitchTile(
    ThemeData theme, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    final enabled = onChanged != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: enabled
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withAlpha(128),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: enabled
                        ? theme.colorScheme.onSurface.withAlpha(153)
                        : theme.colorScheme.onSurface.withAlpha(77),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
