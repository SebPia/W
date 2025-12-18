import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart';

import '../../../theme/colors.dart';
import '../services/terminal_service.dart';

/// Terminal widget using xterm with search and toolbar
class TerminalWidget extends StatefulWidget {
  const TerminalWidget({super.key, required this.session, this.fontSize = 14});

  final TerminalSession session;
  final int fontSize;

  @override
  State<TerminalWidget> createState() => _TerminalWidgetState();
}

class _TerminalWidgetState extends State<TerminalWidget> {
  late Terminal _terminal;
  late TerminalController _terminalController;

  bool _showSearch = false;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  int _searchResultIndex = 0;
  int _searchResultCount = 0;

  @override
  void initState() {
    super.initState();
    _terminal = Terminal(maxLines: 10000);
    _terminalController = TerminalController();

    _setupPty();
  }

  void _setupPty() {
    final pty = widget.session.pty;
    if (pty == null) return;

    // Handle PTY output
    pty.output.listen((data) {
      _terminal.write(utf8.decode(data));
    });

    // Handle terminal input
    _terminal.onOutput = (data) {
      pty.write(utf8.encode(data));
    };

    // Handle resize
    _terminal.onResize = (width, height, pixelWidth, pixelHeight) {
      pty.resize(width, height);
    };
  }

  @override
  void dispose() {
    _terminalController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (_showSearch) {
        _searchFocusNode.requestFocus();
      } else {
        _clearSearch();
      }
    });
  }

  List<int> _searchMatches = [];

  void _performSearch(String query) {
    if (query.isEmpty) {
      _clearSearch();
      return;
    }

    // Search through terminal buffer
    final buffer = _terminal.buffer;
    final matches = <int>[];
    final queryLower = query.toLowerCase();

    for (int row = 0; row < buffer.lines.length; row++) {
      final line = buffer.lines[row];
      final text = line.getText().toLowerCase();
      if (text.contains(queryLower)) {
        matches.add(row);
      }
    }

    setState(() {
      _searchMatches = matches;
      _searchResultCount = matches.length;
      _searchResultIndex = matches.isNotEmpty ? 1 : 0;
    });
  }

  void _nextSearchResult() {
    if (_searchMatches.isEmpty) return;
    setState(() {
      _searchResultIndex = (_searchResultIndex % _searchResultCount) + 1;
    });
  }

  void _previousSearchResult() {
    if (_searchMatches.isEmpty) return;
    setState(() {
      _searchResultIndex = _searchResultIndex <= 1
          ? _searchResultCount
          : _searchResultIndex - 1;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchMatches = [];
      _searchResultCount = 0;
      _searchResultIndex = 0;
    });
  }

  Future<void> _copySelection() async {
    final selection = _terminalController.selection;
    if (selection != null) {
      final text = _terminal.buffer.getText(selection);
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      widget.session.write(data!.text!);
    }
  }

  void _clearTerminal() {
    _terminal.buffer.clear();
    _terminal.buffer.setCursor(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.session.isActive) {
      return Container(
        color: AppColors.backgroundThemed(context),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.terminal_rounded,
                  size: 48,
                  color: AppColors.textMutedThemed(context),
                ),
                const SizedBox(height: 16),
                Text(
                  'Terminal not available',
                  style: TextStyle(fontSize: 16, color: AppColors.textSecondaryThemed(context)),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.session.error ?? 'PTY is not supported on this platform',
                  style: TextStyle(fontSize: 13, color: AppColors.textMutedThemed(context)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Text(
                  'Shell: ${widget.session.shell}\nDir: ${widget.session.workingDirectory}',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: AppColors.textMutedThemed(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyEvent,
      child: Column(
        children: [
          // Toolbar
          _buildToolbar(),
          // Search bar (conditional)
          if (_showSearch) _buildSearchBar(),
          // Terminal
          Expanded(
            child: TerminalView(
              _terminal,
              controller: _terminalController,
              autofocus: !_showSearch,
              backgroundOpacity: 1.0,
              theme: _buildTheme(),
              textStyle: TerminalStyle(
                fontSize: widget.fontSize.toDouble(),
                fontFamily: 'JetBrains Mono',
              ),
              onSecondaryTapDown: _showContextMenu,
            ),
          ),
        ],
      ),
    );
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      // Ctrl+F to toggle search
      if (event.logicalKey == LogicalKeyboardKey.keyF &&
          HardwareKeyboard.instance.isControlPressed) {
        _toggleSearch();
      }
      // Escape to close search
      if (event.logicalKey == LogicalKeyboardKey.escape && _showSearch) {
        _toggleSearch();
      }
    }
  }

  void _showContextMenu(TapDownDetails details, CellOffset offset) async {
    final selection = _terminalController.selection;
    final hasSelection = selection != null;

    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        details.globalPosition.dx,
        details.globalPosition.dy,
        details.globalPosition.dx,
        details.globalPosition.dy,
      ),
      items: [
        PopupMenuItem(
          value: 'copy',
          enabled: hasSelection,
          child: Row(
            children: [
              Icon(Icons.copy, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text('Copy'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'paste',
          child: Row(
            children: [
              Icon(Icons.paste, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text('Paste'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'clear',
          child: Row(
            children: [
              Icon(Icons.clear_all, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text('Clear'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'search',
          child: Row(
            children: [
              Icon(Icons.search, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text('Find'),
            ],
          ),
        ),
      ],
    );

    switch (result) {
      case 'copy':
        await _copySelection();
        break;
      case 'paste':
        await _paste();
        break;
      case 'clear':
        _clearTerminal();
        break;
      case 'search':
        _toggleSearch();
        break;
    }
  }

  Widget _buildToolbar() {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          _ToolbarButton(
            icon: Icons.search,
            tooltip: 'Find (Ctrl+F)',
            isActive: _showSearch,
            onPressed: _toggleSearch,
          ),
          _ToolbarButton(
            icon: Icons.copy,
            tooltip: 'Copy selection',
            onPressed: _copySelection,
          ),
          _ToolbarButton(
            icon: Icons.paste,
            tooltip: 'Paste',
            onPressed: _paste,
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 16, color: AppColors.border),
          const SizedBox(width: 8),
          _ToolbarButton(
            icon: Icons.clear_all,
            tooltip: 'Clear terminal',
            onPressed: _clearTerminal,
          ),
          const Spacer(),
          Text(
            widget.session.shell.split('/').last,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(color: AppColors.textMuted),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                isDense: true,
              ),
              onChanged: _performSearch,
              onSubmitted: (_) => _nextSearchResult(),
            ),
          ),
          if (_searchResultCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '$_searchResultIndex / $_searchResultCount',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          _ToolbarButton(
            icon: Icons.keyboard_arrow_up,
            tooltip: 'Previous match',
            onPressed: _searchResultCount > 0 ? _previousSearchResult : null,
          ),
          _ToolbarButton(
            icon: Icons.keyboard_arrow_down,
            tooltip: 'Next match',
            onPressed: _searchResultCount > 0 ? _nextSearchResult : null,
          ),
          _ToolbarButton(
            icon: Icons.close,
            tooltip: 'Close search',
            onPressed: _toggleSearch,
          ),
        ],
      ),
    );
  }

  TerminalTheme _buildTheme() {
    return TerminalTheme(
      cursor: AppColors.accentGreen,
      selection: AppColors.accentBlue.withValues(alpha: 0.3),
      foreground: AppColors.textPrimary,
      background: AppColors.background,
      black: const Color(0xFF1E1E1E),
      red: const Color(0xFFE06C75),
      green: const Color(0xFF98C379),
      yellow: const Color(0xFFE5C07B),
      blue: const Color(0xFF61AFEF),
      magenta: const Color(0xFFC678DD),
      cyan: const Color(0xFF56B6C2),
      white: const Color(0xFFABB2BF),
      brightBlack: const Color(0xFF5C6370),
      brightRed: const Color(0xFFE06C75),
      brightGreen: const Color(0xFF98C379),
      brightYellow: const Color(0xFFE5C07B),
      brightBlue: const Color(0xFF61AFEF),
      brightMagenta: const Color(0xFFC678DD),
      brightCyan: const Color(0xFF56B6C2),
      brightWhite: const Color(0xFFFFFFFF),
      searchHitBackground: AppColors.accentOrange.withValues(alpha: 0.3),
      searchHitBackgroundCurrent: AppColors.accentOrange.withValues(alpha: 0.5),
      searchHitForeground: AppColors.textPrimary,
    );
  }
}

/// Small toolbar button for terminal actions
class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.accentGreen.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            size: 16,
            color: onPressed != null
                ? (isActive ? AppColors.accentGreen : AppColors.textSecondary)
                : AppColors.textMuted.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
