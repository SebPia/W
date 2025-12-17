import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';

/// Command definition
class Command {
  const Command({
    required this.id,
    required this.label,
    required this.category,
    this.icon,
    this.shortcut,
    this.action,
    this.route,
  });

  final String id;
  final String label;
  final String category;
  final IconData? icon;
  final String? shortcut;
  final VoidCallback? action;
  final String? route;
}

/// Command Palette widget
class CommandPalette extends StatefulWidget {
  const CommandPalette({
    super.key,
    required this.commands,
    required this.onDismiss,
  });

  final List<Command> commands;
  final VoidCallback onDismiss;

  /// Show command palette as a dialog
  static Future<void> show(BuildContext context, List<Command> commands) async {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => CommandPalette(
        commands: commands,
        onDismiss: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Command> _filteredCommands = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _filteredCommands = widget.commands;
    _focusNode.requestFocus();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCommands = widget.commands;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredCommands = widget.commands.where((cmd) {
          return cmd.label.toLowerCase().contains(lowerQuery) ||
              cmd.category.toLowerCase().contains(lowerQuery);
        }).toList();
      }
      _selectedIndex = 0;
    });
  }

  void _selectCommand(Command command) {
    widget.onDismiss();

    if (command.route != null) {
      GoRouter.of(context).go(command.route!);
    } else if (command.action != null) {
      command.action!();
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _selectedIndex = (_selectedIndex + 1) % _filteredCommands.length;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _selectedIndex = (_selectedIndex - 1 + _filteredCommands.length) % _filteredCommands.length;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_filteredCommands.isNotEmpty) {
        _selectCommand(_filteredCommands[_selectedIndex]);
      }
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDismiss();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Center(
        child: Container(
          width: 600,
          constraints: const BoxConstraints(maxHeight: 500),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Search input
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: AppColors.textMuted, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Type a command...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: AppColors.textMuted),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'ESC',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Command list
              Flexible(
                child: _filteredCommands.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No commands found',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _filteredCommands.length,
                        itemBuilder: (context, index) {
                          final command = _filteredCommands[index];
                          final isSelected = index == _selectedIndex;

                          return _CommandItem(
                            command: command,
                            isSelected: isSelected,
                            onTap: () => _selectCommand(command),
                          );
                        },
                      ),
              ),
              // Footer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    _KeyHint(label: '↑↓', hint: 'Navigate'),
                    const SizedBox(width: 16),
                    _KeyHint(label: '↵', hint: 'Select'),
                    const SizedBox(width: 16),
                    _KeyHint(label: 'ESC', hint: 'Close'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Command item widget
class _CommandItem extends StatelessWidget {
  const _CommandItem({
    required this.command,
    required this.isSelected,
    required this.onTap,
  });

  final Command command;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: isSelected ? AppColors.accentBlue.withValues(alpha: 0.1) : null,
        child: Row(
          children: [
            if (command.icon != null) ...[
              Icon(
                command.icon,
                size: 18,
                color: isSelected ? AppColors.accentBlue : AppColors.textMuted,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    command.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected ? AppColors.accentBlue : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                  Text(
                    command.category,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (command.shortcut != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  command.shortcut!,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontFamily: 'JetBrains Mono',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Key hint widget
class _KeyHint extends StatelessWidget {
  const _KeyHint({
    required this.label,
    required this.hint,
  });

  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          hint,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Default commands for the application
List<Command> getDefaultCommands() {
  return [
    // Navigation
    const Command(
      id: 'go-dashboard',
      label: 'Go to Dashboard',
      category: 'Navigation',
      icon: Icons.dashboard_rounded,
      route: '/',
    ),
    const Command(
      id: 'go-projects',
      label: 'Go to Projects',
      category: 'Navigation',
      icon: Icons.folder_rounded,
      route: '/projects',
    ),
    const Command(
      id: 'go-files',
      label: 'Go to Files',
      category: 'Navigation',
      icon: Icons.folder_open_rounded,
      route: '/files',
    ),
    const Command(
      id: 'go-terminal',
      label: 'Go to Terminal',
      category: 'Navigation',
      icon: Icons.terminal_rounded,
      route: '/terminal',
    ),
    const Command(
      id: 'go-editor',
      label: 'Go to Code Editor',
      category: 'Navigation',
      icon: Icons.code_rounded,
      route: '/editor',
    ),
    const Command(
      id: 'go-git',
      label: 'Go to Git',
      category: 'Navigation',
      icon: Icons.commit_rounded,
      route: '/git',
    ),
    const Command(
      id: 'go-docker',
      label: 'Go to Docker',
      category: 'Navigation',
      icon: Icons.view_in_ar_rounded,
      route: '/docker',
    ),
    const Command(
      id: 'go-database',
      label: 'Go to Database',
      category: 'Navigation',
      icon: Icons.storage_rounded,
      route: '/database',
    ),
    const Command(
      id: 'go-ai',
      label: 'Go to AI Assistant',
      category: 'Navigation',
      icon: Icons.auto_awesome_rounded,
      route: '/ai',
    ),
    const Command(
      id: 'go-software',
      label: 'Go to Software',
      category: 'Navigation',
      icon: Icons.apps_rounded,
      route: '/software',
    ),
    const Command(
      id: 'go-settings',
      label: 'Go to Settings',
      category: 'Navigation',
      icon: Icons.settings_rounded,
      shortcut: 'Ctrl+,',
      route: '/settings',
    ),

    // Actions
    const Command(
      id: 'new-file',
      label: 'New File',
      category: 'File',
      icon: Icons.add_rounded,
      shortcut: 'Ctrl+N',
      route: '/editor',
    ),
    const Command(
      id: 'new-terminal',
      label: 'New Terminal',
      category: 'Terminal',
      icon: Icons.add_rounded,
      route: '/terminal',
    ),
  ];
}
