import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_editor/re_editor.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../services/editor_service.dart';

/// Code Editor screen with tabs
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, this.initialFile});

  final String? initialFile;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final EditorService _editorService = EditorService.instance;
  final List<_TabData> _tabs = [];
  int _activeTabIndex = 0;

  bool _showFindReplace = false;
  final TextEditingController _findController = TextEditingController();
  final TextEditingController _replaceController = TextEditingController();
  List<SearchResult> _searchResults = [];
  int _currentResultIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialFile != null) {
      _openFile(widget.initialFile!);
    } else {
      _createNewTab();
    }
  }

  Future<void> _openFile(String filePath) async {
    final tab = await _editorService.openFile(filePath);
    final controller = CodeLineEditingController.fromText(tab.content);

    setState(() {
      _tabs.add(_TabData(
        tab: tab,
        controller: controller,
      ));
      _activeTabIndex = _tabs.length - 1;
    });
  }

  void _createNewTab() {
    final tab = _editorService.createNew();
    final controller = CodeLineEditingController();

    setState(() {
      _tabs.add(_TabData(
        tab: tab,
        controller: controller,
      ));
      _activeTabIndex = _tabs.length - 1;
    });
  }

  void _closeTab(int index) {
    if (_tabs.length <= 1) return;

    final tabData = _tabs[index];
    if (tabData.tab.isModified) {
      _showUnsavedDialog(index);
      return;
    }

    _editorService.closeTab(tabData.tab.id);
    tabData.controller.dispose();

    setState(() {
      _tabs.removeAt(index);
      if (_activeTabIndex >= _tabs.length) {
        _activeTabIndex = _tabs.length - 1;
      }
    });
  }

  Future<void> _showUnsavedDialog(int index) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unsaved Changes'),
        content: Text('Do you want to save changes to "${_tabs[index].tab.fileName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == 'save') {
      await _saveTab(index);
      _forceCloseTab(index);
    } else if (result == 'discard') {
      _forceCloseTab(index);
    }
  }

  void _forceCloseTab(int index) {
    final tabData = _tabs[index];
    _editorService.closeTab(tabData.tab.id);
    tabData.controller.dispose();

    setState(() {
      _tabs.removeAt(index);
      if (_activeTabIndex >= _tabs.length) {
        _activeTabIndex = _tabs.length - 1;
      }
    });
  }

  Future<void> _saveTab(int index) async {
    final tabData = _tabs[index];
    tabData.tab.content = tabData.controller.text;

    if (tabData.tab.filePath.isEmpty) {
      // TODO: Show save dialog
      return;
    }

    final success = await _editorService.saveTab(tabData.tab);
    if (success) {
      setState(() {
        tabData.tab.isModified = false;
      });
      _showMessage('File saved');
    } else {
      _showError('Failed to save file');
    }
  }

  void _onContentChanged(int index) {
    if (index < _tabs.length) {
      setState(() {
        _tabs[index].tab.isModified = true;
      });
    }
  }

  void _toggleFindReplace() {
    setState(() {
      _showFindReplace = !_showFindReplace;
      if (!_showFindReplace) {
        _searchResults = [];
      }
    });
  }

  void _performFind() {
    if (_tabs.isEmpty || _findController.text.isEmpty) return;

    final content = _tabs[_activeTabIndex].controller.text;
    setState(() {
      _searchResults = findInContent(content, _findController.text);
      _currentResultIndex = 0;
    });
  }

  void _findNext() {
    if (_searchResults.isEmpty) return;
    setState(() {
      _currentResultIndex = (_currentResultIndex + 1) % _searchResults.length;
    });
    // TODO: Scroll to result
  }

  void _findPrevious() {
    if (_searchResults.isEmpty) return;
    setState(() {
      _currentResultIndex = (_currentResultIndex - 1 + _searchResults.length) % _searchResults.length;
    });
    // TODO: Scroll to result
  }

  void _replaceNext() {
    if (_searchResults.isEmpty || _tabs.isEmpty) return;

    final content = _tabs[_activeTabIndex].controller.text;
    final newContent = replaceInContent(
      content,
      _findController.text,
      _replaceController.text,
      replaceAll: false,
    );

    _tabs[_activeTabIndex].controller.text = newContent;
    _onContentChanged(_activeTabIndex);
    _performFind();
  }

  void _replaceAll() {
    if (_findController.text.isEmpty || _tabs.isEmpty) return;

    final content = _tabs[_activeTabIndex].controller.text;
    final newContent = replaceInContent(
      content,
      _findController.text,
      _replaceController.text,
      replaceAll: true,
    );

    _tabs[_activeTabIndex].controller.text = newContent;
    _onContentChanged(_activeTabIndex);
    _performFind();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.success),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  void dispose() {
    for (final tab in _tabs) {
      tab.controller.dispose();
    }
    _findController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final fontSize = settings.valueOrNull?.editorFontSize ?? 14;
    final showMinimap = settings.valueOrNull?.editorMinimap ?? true;

    return Container(
      color: AppColors.backgroundThemed(context),
      child: Column(
        children: [
          // Toolbar
          _buildToolbar(context),
          // Tab bar
          _buildTabBar(context),
          // Find & Replace bar
          if (_showFindReplace) _buildFindReplaceBar(context),
          // Editor
          Expanded(
            child: _tabs.isEmpty
                ? _buildEmptyState(context)
                : _buildEditor(context, fontSize, showMinimap),
          ),
          // Status bar
          _buildStatusBar(context),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.code, size: 18, color: AppColors.accentBlue),
          const SizedBox(width: 8),
          Text(
            'Code Editor',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          const Spacer(),
          // Quick actions
          _buildToolbarButton(context, Icons.folder_open, 'Open File', () {}),
          _buildToolbarButton(context, Icons.save, 'Save All', () {
            for (int i = 0; i < _tabs.length; i++) {
              if (_tabs[i].tab.isModified) _saveTab(i);
            }
          }),
          const VerticalDivider(width: 16),
          _buildToolbarButton(context, Icons.undo, 'Undo', () {}),
          _buildToolbarButton(context, Icons.redo, 'Redo', () {}),
          const VerticalDivider(width: 16),
          _buildToolbarButton(context, Icons.format_indent_increase, 'Format', () {}),
          _buildToolbarButton(context, Icons.wrap_text, 'Toggle Wrap', () {
            ref.read(settingsProvider.notifier).updateSettings(
              (s) => s.copyWith(editorWordWrap: !(s.editorWordWrap)),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildToolbarButton(BuildContext context, IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      tooltip: tooltip,
      color: AppColors.textSecondaryThemed(context),
      splashRadius: 16,
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              itemBuilder: (context, index) {
                final tabData = _tabs[index];
                final isActive = index == _activeTabIndex;

                return _EditorTab(
                  fileName: tabData.tab.fileName,
                  isActive: isActive,
                  isModified: tabData.tab.isModified,
                  onTap: () => setState(() => _activeTabIndex = index),
                  onClose: () => _closeTab(index),
                );
              },
            ),
          ),
          IconButton(
            onPressed: _createNewTab,
            icon: const Icon(Icons.add, size: 18),
            tooltip: 'New file',
          ),
          IconButton(
            onPressed: _toggleFindReplace,
            icon: Icon(
              _showFindReplace ? Icons.search_off : Icons.search,
              size: 18,
            ),
            tooltip: 'Find & Replace (Ctrl+F)',
          ),
          if (_tabs.isNotEmpty && _tabs[_activeTabIndex].tab.filePath.isNotEmpty)
            IconButton(
              onPressed: () => _saveTab(_activeTabIndex),
              icon: const Icon(Icons.save, size: 18),
              tooltip: 'Save (Ctrl+S)',
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildFindReplaceBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _findController,
              decoration: InputDecoration(
                hintText: 'Find',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
              style: const TextStyle(fontSize: 13),
              onChanged: (_) => _performFind(),
              onSubmitted: (_) => _findNext(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _replaceController,
              decoration: InputDecoration(
                hintText: 'Replace',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          if (_searchResults.isNotEmpty)
            Text(
              '${_currentResultIndex + 1}/${_searchResults.length}',
              style: TextStyle(fontSize: 12, color: AppColors.textMutedThemed(context)),
            ),
          IconButton(
            onPressed: _findPrevious,
            icon: const Icon(Icons.arrow_upward, size: 16),
            tooltip: 'Previous',
          ),
          IconButton(
            onPressed: _findNext,
            icon: const Icon(Icons.arrow_downward, size: 16),
            tooltip: 'Next',
          ),
          IconButton(
            onPressed: _replaceNext,
            icon: const Icon(Icons.find_replace, size: 16),
            tooltip: 'Replace',
          ),
          IconButton(
            onPressed: _replaceAll,
            icon: const Icon(Icons.find_replace_outlined, size: 16),
            tooltip: 'Replace All',
          ),
          IconButton(
            onPressed: _toggleFindReplace,
            icon: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.code, size: 64, color: AppColors.textMutedThemed(context)),
          const SizedBox(height: 16),
          Text(
            'No files open',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _createNewTab,
            icon: const Icon(Icons.add),
            label: const Text('New File'),
          ),
        ],
      ),
    );
  }

  Widget _buildEditor(BuildContext context, int fontSize, bool showMinimap) {
    final tabData = _tabs[_activeTabIndex];

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        // Handle keyboard shortcuts
        if (event is KeyDownEvent) {
          final isCtrl = HardwareKeyboard.instance.isControlPressed;

          if (isCtrl && event.logicalKey == LogicalKeyboardKey.keyS) {
            _saveTab(_activeTabIndex);
            return KeyEventResult.handled;
          }
          if (isCtrl && event.logicalKey == LogicalKeyboardKey.keyF) {
            _toggleFindReplace();
            return KeyEventResult.handled;
          }
          if (isCtrl && event.logicalKey == LogicalKeyboardKey.keyN) {
            _createNewTab();
            return KeyEventResult.handled;
          }
          if (isCtrl && event.logicalKey == LogicalKeyboardKey.keyW) {
            _closeTab(_activeTabIndex);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: CodeEditor(
        controller: tabData.controller,
        style: CodeEditorStyle(
          fontSize: fontSize.toDouble(),
          fontFamily: 'JetBrains Mono',
          backgroundColor: AppColors.backgroundThemed(context),
          textColor: AppColors.textPrimaryThemed(context),
          cursorColor: AppColors.accentBlue,
          selectionColor: AppColors.accentBlue.withValues(alpha: 0.3),
        ),
        wordWrap: ref.watch(settingsProvider).valueOrNull?.editorWordWrap ?? true,
        onChanged: (code) => _onContentChanged(_activeTabIndex),
        indicatorBuilder: (ctx, editingController, chunkController, notifier) {
          return Row(
            children: [
              DefaultCodeLineNumber(
                controller: editingController,
                notifier: notifier,
              ),
              DefaultCodeChunkIndicator(
                width: 20,
                controller: chunkController,
                notifier: notifier,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context) {
    if (_tabs.isEmpty) return const SizedBox.shrink();

    final tabData = _tabs[_activeTabIndex];

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          top: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Text(
            tabData.tab.language ?? 'Plain Text',
            style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context)),
          ),
          const SizedBox(width: 16),
          Text(
            'UTF-8',
            style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context)),
          ),
          const Spacer(),
          if (tabData.tab.filePath.isNotEmpty)
            Text(
              tabData.tab.filePath,
              style: TextStyle(fontSize: 11, color: AppColors.textMutedThemed(context)),
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

/// Tab data holder
class _TabData {
  _TabData({
    required this.tab,
    required this.controller,
  });

  final EditorTab tab;
  final CodeLineEditingController controller;
}

/// Editor tab widget
class _EditorTab extends StatelessWidget {
  const _EditorTab({
    required this.fileName,
    required this.isActive,
    required this.isModified,
    required this.onTap,
    required this.onClose,
  });

  final String fileName;
  final bool isActive;
  final bool isModified;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.backgroundThemed(context) : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppColors.accentBlue : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 14,
              color: isActive ? AppColors.accentBlue : AppColors.textMutedThemed(context),
            ),
            const SizedBox(width: 6),
            Text(
              fileName,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? AppColors.textPrimaryThemed(context) : AppColors.textSecondaryThemed(context),
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            if (isModified) ...[
              const SizedBox(width: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  shape: BoxShape.circle,
                ),
              ),
            ],
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onClose,
              child: Icon(
                Icons.close,
                size: 14,
                color: AppColors.textMutedThemed(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
