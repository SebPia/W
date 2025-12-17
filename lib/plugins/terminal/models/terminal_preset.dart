import 'dart:io';
import 'package:flutter/material.dart';

/// Terminal preset types
enum TerminalPresetType {
  defaultTerminal,
  aiCli,
  appCli,
  custom,
}

/// Terminal preset configuration
class TerminalPreset {
  const TerminalPreset({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.shell,
    this.workingDirectory,
    this.environment,
    this.initCommand,
    this.description,
  });

  final String id;
  final String name;
  final TerminalPresetType type;
  final IconData icon;
  final Color color;
  final String? shell;
  final String? workingDirectory;
  final Map<String, String>? environment;
  final String? initCommand;
  final String? description;

  /// Default terminal - standard shell
  static TerminalPreset defaultTerminal() {
    return TerminalPreset(
      id: 'default',
      name: 'Terminal',
      type: TerminalPresetType.defaultTerminal,
      icon: Icons.terminal_rounded,
      color: const Color(0xFF22C55E), // green
      description: 'Standard terminal shell',
    );
  }

  /// AI CLI terminal - for AI interactions
  static TerminalPreset aiCli() {
    return TerminalPreset(
      id: 'ai-cli',
      name: 'AI CLI',
      type: TerminalPresetType.aiCli,
      icon: Icons.smart_toy_rounded,
      color: const Color(0xFFEC4899), // pink
      description: 'AI-powered command line interface',
      environment: {
        ...Platform.environment,
        'PMSTACK_MODE': 'ai',
        'PMSTACK_AI_ENABLED': 'true',
      },
      initCommand: _getAiCliInitCommand(),
    );
  }

  /// PM Stack App CLI - for managing the app
  static TerminalPreset appCli() {
    return TerminalPreset(
      id: 'app-cli',
      name: 'PM Stack CLI',
      type: TerminalPresetType.appCli,
      icon: Icons.rocket_launch_rounded,
      color: const Color(0xFF3B82F6), // blue
      description: 'PM Stack management commands',
      environment: {
        ...Platform.environment,
        'PMSTACK_MODE': 'cli',
      },
      initCommand: _getAppCliInitCommand(),
    );
  }

  /// Get all available presets
  static List<TerminalPreset> allPresets() {
    return [
      defaultTerminal(),
      aiCli(),
      appCli(),
    ];
  }

  /// Get preset by ID
  static TerminalPreset? getById(String id) {
    return allPresets().where((p) => p.id == id).firstOrNull;
  }

  /// Get AI CLI init command
  static String _getAiCliInitCommand() {
    return '''
# PM Stack AI CLI Mode
echo -e "\\033[1;35m╔══════════════════════════════════════╗\\033[0m"
echo -e "\\033[1;35m║       PM Stack AI CLI Mode           ║\\033[0m"
echo -e "\\033[1;35m╚══════════════════════════════════════╝\\033[0m"
echo ""
echo -e "\\033[0;36mCommands:\\033[0m"
echo -e "  \\033[1;33mai\\033[0m <prompt>     - Ask AI a question"
echo -e "  \\033[1;33mai-code\\033[0m <desc>  - Generate code"
echo -e "  \\033[1;33mai-explain\\033[0m      - Explain last command"
echo -e "  \\033[1;33mai-fix\\033[0m          - Fix last error"
echo ""
''';
  }

  /// Get App CLI init command
  static String _getAppCliInitCommand() {
    return '''
# PM Stack CLI Mode
echo -e "\\033[1;34m╔══════════════════════════════════════╗\\033[0m"
echo -e "\\033[1;34m║       PM Stack CLI                   ║\\033[0m"
echo -e "\\033[1;34m╚══════════════════════════════════════╝\\033[0m"
echo ""
echo -e "\\033[0;36mCommands:\\033[0m"
echo -e "  \\033[1;33mpmstack\\033[0m             - Show available commands"
echo -e "  \\033[1;33mpmstack services\\033[0m    - List services"
echo -e "  \\033[1;33mpmstack start\\033[0m <svc> - Start a service"
echo -e "  \\033[1;33mpmstack stop\\033[0m <svc>  - Stop a service"
echo -e "  \\033[1;33mpmstack status\\033[0m      - Show all service status"
echo ""
''';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'shell': shell,
      'workingDirectory': workingDirectory,
      'initCommand': initCommand,
      'description': description,
    };
  }

  static TerminalPreset fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'custom';
    final type = TerminalPresetType.values.firstWhere(
      (t) => t.name == typeStr,
      orElse: () => TerminalPresetType.custom,
    );

    return TerminalPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      type: type,
      icon: _iconForType(type),
      color: _colorForType(type),
      shell: json['shell'] as String?,
      workingDirectory: json['workingDirectory'] as String?,
      initCommand: json['initCommand'] as String?,
      description: json['description'] as String?,
    );
  }

  static IconData _iconForType(TerminalPresetType type) {
    return switch (type) {
      TerminalPresetType.defaultTerminal => Icons.terminal_rounded,
      TerminalPresetType.aiCli => Icons.smart_toy_rounded,
      TerminalPresetType.appCli => Icons.rocket_launch_rounded,
      TerminalPresetType.custom => Icons.code_rounded,
    };
  }

  static Color _colorForType(TerminalPresetType type) {
    return switch (type) {
      TerminalPresetType.defaultTerminal => const Color(0xFF22C55E),
      TerminalPresetType.aiCli => const Color(0xFFEC4899),
      TerminalPresetType.appCli => const Color(0xFF3B82F6),
      TerminalPresetType.custom => const Color(0xFF8B5CF6),
    };
  }
}
