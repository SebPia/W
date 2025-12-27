import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../features/files/file_entry.dart';
import '../features/files/file_icons.dart';
import '../features/files/file_service.dart';
import '../theme/colors.dart';

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({
    super.key,
    required this.fileService,
    this.initialRoot,
  });

  final FileService fileService;
  final String? initialRoot;

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  FileService get _fileService => widget.fileService;

  String _currentPath = '';
  List<FileEntry> _entries = const [];
  FileEntry? _focused;
  final Set<String> _selectedPaths = <String>{};
  String _preview = '';
  bool _loading = false;
  String? _error;
  bool _isGridView = false;

  static const _maxPreviewBytes = 512 * 1024; // 512 KB
  static const _hardPreviewLimit = 2 * 1024 * 1024; // 2 MB

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  @override
  void didUpdateWidget(covariant FileManagerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialRoot != widget.initialRoot &&
        widget.initialRoot != null) {
      _loadPath(widget.initialRoot!, resetSelection: true);
    }
  }

  Future<void> _loadHome() async {
    final home = widget.initialRoot ?? await _fileService.homeDir();
    await _loadPath(home, resetSelection: true);
  }

  Future<void> _loadPath(String path, {bool resetSelection = false}) async {
    setState(() {
      _loading = true;
      _error = null;
      _currentPath = path;
      if (resetSelection) {
        _focused = null;
        _selectedPaths.clear();
        _preview = '';
      }
    });

    try {
      final items = await _fileService.list(path);
      if (!mounted) return;
      setState(() => _entries = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _select(FileEntry entry) async {
    setState(() => _error = null);

    final multiMode = _selectedPaths.isNotEmpty;

    if (multiMode) {
      _toggleSelection(entry);
      if (_selectedPaths.contains(entry.path)) {
        _focused = entry;
        if (!entry.isDir) {
          await _loadPreview(entry);
        } else {
          setState(() => _preview = '');
        }
      } else if (_focused?.path == entry.path) {
        _focused = null;
        _preview = '';
      }
      return;
    }

    setState(() {
      _focused = entry;
      _selectedPaths
        ..clear()
        ..add(entry.path);
      if (entry.isDir) {
        _preview = '';
      }
    });

    if (!entry.isDir) {
      await _loadPreview(entry);
    }
  }

  Future<void> _openEntry(FileEntry entry) async {
    setState(() {
      _focused = entry;
      _selectedPaths
        ..clear()
        ..add(entry.path);
    });

    if (entry.isDir) {
      await _loadPath(entry.path, resetSelection: true);
    } else {
      await _loadPreview(entry);
    }
  }

  void _focusSingleEntry(FileEntry entry) {
    final alreadyFocused =
        _selectedPaths.length == 1 && _selectedPaths.contains(entry.path);
    if (alreadyFocused && _focused?.path == entry.path) {
      return;
    }
    setState(() {
      _selectedPaths
        ..clear()
        ..add(entry.path);
      _focused = entry;
      if (entry.isDir) {
        _preview = '';
      }
    });
  }

  Future<void> _showEntryContextMenu(
    BuildContext context,
    FileEntry entry,
    TapDownDetails details,
  ) async {
    final overlay = Overlay.of(context).context.findRenderObject();
    if (overlay is! RenderBox) return;

    final position = details.globalPosition;
    final rect = RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      overlay.size.width - position.dx,
      overlay.size.height - position.dy,
    );

    final selection = await showMenu<String>(
      context: context,
      position: rect,
      items: _buildEntryMenuItems(entry),
    );

    if (selection == null) return;
    await _handleEntryMenuSelection(selection, entry);
  }

  List<PopupMenuEntry<String>> _buildEntryMenuItems(FileEntry entry) {
    final openLabel = entry.isDir ? 'Open' : 'Open preview';
    final openIcon = entry.isDir ? Icons.folder_open : Icons.visibility;
    return [
      PopupMenuItem(
        value: 'open',
        child: ListTile(leading: Icon(openIcon), title: Text(openLabel)),
      ),
      PopupMenuItem(
        value: 'openExternal',
        child: const ListTile(
          leading: Icon(Icons.open_in_new),
          title: Text('Open externally'),
        ),
      ),
      PopupMenuItem(
        value: 'copyPath',
        child: const ListTile(
          leading: Icon(Icons.link),
          title: Text('Copy path'),
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'copyTo',
        child: const ListTile(
          leading: Icon(Icons.copy_all),
          title: Text('Copy to...'),
        ),
      ),
      PopupMenuItem(
        value: 'moveTo',
        child: const ListTile(
          leading: Icon(Icons.drive_file_move_outline),
          title: Text('Move to...'),
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'rename',
        child: const ListTile(
          leading: Icon(Icons.drive_file_rename_outline),
          title: Text('Rename'),
        ),
      ),
      PopupMenuItem(
        value: 'delete',
        child: const ListTile(
          leading: Icon(Icons.delete_outline),
          title: Text('Delete'),
        ),
      ),
    ];
  }

  Future<void> _handleEntryMenuSelection(String action, FileEntry entry) async {
    switch (action) {
      case 'open':
        await _openEntry(entry);
        break;
      case 'openExternal':
        await _openExternal(entry.path);
        break;
      case 'copyPath':
        await _copyPath(entry.path);
        break;
      case 'copyTo':
        await _copySelected();
        break;
      case 'moveTo':
        await _moveSelected();
        break;
      case 'rename':
        await _rename(entry);
        break;
      case 'delete':
        await _delete(entry);
        break;
    }
  }

  void _selectAll(List<FileEntry> entries) {
    setState(() {
      _selectedPaths
        ..clear()
        ..addAll(entries.map((e) => e.path));
      _focused = entries.isEmpty ? null : entries.first;
      _preview = '';
    });
  }

  void _toggleSelection(FileEntry entry) {
    setState(() {
      if (_selectedPaths.contains(entry.path)) {
        _selectedPaths.remove(entry.path);
        if (_focused?.path == entry.path) {
          _focused = null;
          _preview = '';
        }
      } else {
        _selectedPaths.add(entry.path);
      }
    });
  }

  Future<void> _loadPreview(FileEntry entry) async {
    if (entry.size > _hardPreviewLimit) {
      setState(() => _preview = 'File too large to preview (>2MB).');
      return;
    }
    final needsTruncate = entry.size > _maxPreviewBytes;

    try {
      var content = await _fileService.readFile(entry.path);
      if (needsTruncate && content.length > _maxPreviewBytes) {
        content =
            '${content.substring(0, _maxPreviewBytes)}\n...\n[truncated preview, file is ${(entry.size / 1024).toStringAsFixed(0)} KB]';
      }
      if (!mounted) return;
      setState(() => _preview = content);
    } catch (e) {
      if (!mounted) return;
      setState(() => _preview = 'Failed to read file: $e');
    }
  }

  Future<void> _createEntry({required bool isDir}) async {
    final name = await _promptName(
      title: isDir ? 'Create folder' : 'Create file',
      initial: isDir ? 'New Folder' : 'untitled.txt',
    );
    if (name == null || name.trim().isEmpty) return;

    final trimmed = name.trim();
    if (_entries.any((e) => e.name == trimmed)) {
      setState(() => _error = 'Name already exists in this folder.');
      return;
    }

    try {
      if (isDir) {
        await _fileService.createDirectory(_currentPath, trimmed);
      } else {
        await _fileService.createFile(_currentPath, trimmed);
      }
      await _loadPath(_currentPath, resetSelection: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to create: $e');
    }
  }

  List<FileEntry> _currentSelection() {
    if (_selectedPaths.isNotEmpty) {
      return _entries.where((e) => _selectedPaths.contains(e.path)).toList();
    }
    if (_focused != null) return <FileEntry>[_focused!];
    return const <FileEntry>[];
  }

  Future<void> _moveSelected() async {
    final targets = _currentSelection();
    if (targets.isEmpty) return;

    final dest = await _promptPath(
      title: 'Move to path',
      initial: _currentPath,
    );
    if (dest == null || dest.trim().isEmpty) return;
    final destDir = dest.trim();

    try {
      await Directory(destDir).create(recursive: true);

      final conflicts = await _conflictingTargets(targets, destDir);
      final strategy = await _resolveConflicts(conflicts, action: 'move');
      if (strategy == _ConflictStrategy.cancel) return;

      final filtered = strategy == _ConflictStrategy.skip
          ? targets.where((e) => !conflicts.contains(e)).toList()
          : targets;

      for (final entry in filtered) {
        await _fileService.moveEntry(
          entry,
          destDir,
          overwrite: strategy == _ConflictStrategy.overwrite,
        );
      }

      await _loadPath(destDir, resetSelection: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Move failed: $e');
    }
  }

  Future<void> _copySelected() async {
    final targets = _currentSelection();
    if (targets.isEmpty) return;

    final dest = await _promptPath(
      title: 'Copy to path',
      initial: _currentPath,
    );
    if (dest == null || dest.trim().isEmpty) return;
    final destDir = dest.trim();

    try {
      await Directory(destDir).create(recursive: true);

      final conflicts = await _conflictingTargets(targets, destDir);
      final strategy = await _resolveConflicts(conflicts, action: 'copy');
      if (strategy == _ConflictStrategy.cancel) return;

      final filtered = strategy == _ConflictStrategy.skip
          ? targets.where((e) => !conflicts.contains(e)).toList()
          : targets;

      for (final entry in filtered) {
        await _fileService.copyEntry(
          entry,
          destDir,
          overwrite: strategy == _ConflictStrategy.overwrite,
        );
      }

      await _loadPath(destDir, resetSelection: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Copy failed: $e');
    }
  }

  Future<List<FileEntry>> _conflictingTargets(
    List<FileEntry> targets,
    String destDir,
  ) async {
    final conflicts = <FileEntry>[];
    for (final entry in targets) {
      final targetPath = p.join(destDir, entry.name);
      final type = await FileSystemEntity.type(targetPath);
      if (type != FileSystemEntityType.notFound) {
        conflicts.add(entry);
      }
    }
    return conflicts;
  }

  Future<_ConflictStrategy> _resolveConflicts(
    List<FileEntry> conflicts, {
    required String action,
  }) async {
    if (conflicts.isEmpty) return _ConflictStrategy.overwrite;

    final names = conflicts.map((e) => e.name).join(', ');
    return (await showDialog<_ConflictStrategy>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Conflicts while trying to $action'),
            content: Text(
              'The following items already exist in the destination: $names',
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(_ConflictStrategy.cancel),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(_ConflictStrategy.skip),
                child: const Text('Skip'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(_ConflictStrategy.overwrite),
                child: const Text('Overwrite'),
              ),
            ],
          ),
        )) ??
        _ConflictStrategy.cancel;
  }

  Future<void> _rename(FileEntry entry) async {
    final name = await _promptName(title: 'Rename', initial: entry.name);
    if (name == null || name.trim().isEmpty || name == entry.name) return;

    final trimmed = name.trim();
    final parentEntries = _entries;
    final clashes = parentEntries
        .where((e) => e.name == trimmed && e.path != entry.path)
        .isNotEmpty;
    if (clashes) {
      setState(() => _error = 'Name already exists in this folder.');
      return;
    }

    try {
      await _fileService.renameEntry(entry, trimmed);
      await _loadPath(_currentPath, resetSelection: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to rename: $e');
    }
  }

  Future<void> _delete(FileEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete'),
        content: Text('Delete "${entry.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _fileService.deleteEntry(entry);
      final removedFocused = _focused?.path == entry.path;
      _selectedPaths.remove(entry.path);
      if (removedFocused) {
        setState(() {
          _focused = null;
          _preview = '';
        });
      }
      await _loadPath(_currentPath, resetSelection: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to delete: $e');
    }
  }

  Future<String?> _promptName({required String title, String? initial}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (_) => Navigator.of(context).pop(controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<String?> _promptPath({
    required String title,
    required String initial,
  }) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Destination path'),
          onSubmitted: (_) => Navigator.of(context).pop(controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _goUp() async {
    final parent = _parentPath(_currentPath);
    if (parent == _currentPath) return;
    await _loadPath(parent, resetSelection: true);
  }

  Future<void> _openExternal([String? path]) async {
    final targetPath = path ?? _focused?.path ?? _selectedPaths.firstOrNull;
    final target = targetPath ?? _currentPath;
    if (target.isEmpty) return;
    try {
      await _fileService.openExternal(target);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to open path: $e');
    }
  }

  Future<void> _copyPath([String? path]) async {
    final targetPath = path ?? _focused?.path ?? _selectedPaths.firstOrNull;
    final target = targetPath ?? _currentPath;
    if (target.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: target));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Path copied to clipboard')));
  }

  int _selectionSize(List<FileEntry> entries) {
    return entries.fold<int>(0, (acc, e) => acc + e.size);
  }

  String _parentPath(String path) {
    if (path.isEmpty || path == '/') return '/';
    final parts = path.split('/');
    if (parts.isNotEmpty) parts.removeLast();
    final parent = parts.join('/');
    return parent.isEmpty ? '/' : parent;
  }

  List<_Breadcrumb> get _breadcrumbs {
    final safePath = _currentPath.isEmpty ? '/' : _currentPath;
    final segments = safePath.split('/').where((s) => s.isNotEmpty).toList();
    final crumbs = <_Breadcrumb>[const _Breadcrumb(label: 'root', path: '/')];
    var acc = '';
    for (final seg in segments) {
      acc = '$acc/$seg';
      crumbs.add(_Breadcrumb(label: seg, path: acc));
    }
    return crumbs;
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.delete): const _DeleteIntent(),
        LogicalKeySet(LogicalKeyboardKey.backspace): const _DeleteIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyC):
            const _CopyIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.shift,
          LogicalKeyboardKey.keyC,
        ): const _CopyPathIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyX):
            const _MoveIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyA):
            const _SelectAllIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              final focus = _focused ?? _entries.firstOrNull;
              if (focus != null) {
                _openEntry(focus);
              }
              return null;
            },
          ),
          _DeleteIntent: CallbackAction<_DeleteIntent>(
            onInvoke: (_) async {
              final targets = _selectedPaths.isNotEmpty
                  ? _entries
                        .where((e) => _selectedPaths.contains(e.path))
                        .toList()
                  : (_focused != null ? <FileEntry>[_focused!] : <FileEntry>[]);
              if (targets.isEmpty) return null;
              for (final t in targets) {
                await _delete(t);
              }
              return null;
            },
          ),
          _CopyPathIntent: CallbackAction<_CopyPathIntent>(
            onInvoke: (_) {
              _copyPath();
              return null;
            },
          ),
          _CopyIntent: CallbackAction<_CopyIntent>(
            onInvoke: (_) {
              _copySelected();
              return null;
            },
          ),
          _MoveIntent: CallbackAction<_MoveIntent>(
            onInvoke: (_) {
              _moveSelected();
              return null;
            },
          ),
          _SelectAllIntent: CallbackAction<_SelectAllIntent>(
            onInvoke: (_) {
              _selectAll(_entries);
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: _buildScaffold(context)),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final entries = _entries;
    final focused = _focused;
    final multiMode = _selectedPaths.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('File Manager'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _goUp,
            tooltip: 'Up',
            icon: const Icon(Icons.arrow_upward),
          ),
          IconButton(
            onPressed: _loading ? null : () => _loadPath(_currentPath),
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _loading ? null : () => _createEntry(isDir: false),
            tooltip: 'New file',
            icon: const Icon(Icons.note_add),
          ),
          IconButton(
            onPressed: _loading ? null : () => _createEntry(isDir: true),
            tooltip: 'New folder',
            icon: const Icon(Icons.create_new_folder),
          ),
          IconButton(
            onPressed: _selectedPaths.isEmpty ? null : _copySelected,
            tooltip: 'Copy to...',
            icon: const Icon(Icons.copy_all),
          ),
          IconButton(
            onPressed: _selectedPaths.isEmpty ? null : _moveSelected,
            tooltip: 'Move to...',
            icon: const Icon(Icons.drive_file_move_outline),
          ),
          IconButton(
            onPressed: _openExternal,
            tooltip: 'Open externally',
            icon: const Icon(Icons.open_in_new),
          ),
          IconButton(
            onPressed: _copyPath,
            tooltip: 'Copy path',
            icon: const Icon(Icons.copy),
          ),
          // View mode toggle
          IconButton(
            onPressed: () => setState(() => _isGridView = !_isGridView),
            tooltip: _isGridView ? 'List view' : 'Grid view',
            icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
          ),
          if (entries.isNotEmpty)
            IconButton(
              onPressed: () => _selectAll(entries),
              tooltip: 'Select all',
              icon: const Icon(Icons.select_all),
            ),
          if (multiMode) ...[
            IconButton(
              onPressed: _selectedPaths.isEmpty
                  ? null
                  : () async {
                      for (final entry in entries.where(
                        (e) => _selectedPaths.contains(e.path),
                      )) {
                        await _delete(entry);
                      }
                    },
              tooltip: 'Delete selected',
              icon: const Icon(Icons.delete_outline),
            ),
            IconButton(
              onPressed: () => setState(() {
                _selectedPaths.clear();
                _focused = null;
                _preview = '';
              }),
              tooltip: 'Clear selection',
              icon: const Icon(Icons.close),
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity,
              color: Colors.red.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_error!)),
                  IconButton(
                    onPressed: () => setState(() => _error = null),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          _BreadcrumbBar(
            crumbs: _breadcrumbs,
            onSelect: (path) => _loadPath(path, resetSelection: true),
          ),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  flex: 2,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${entries.length} items'),
                            if (_selectedPaths.isNotEmpty)
                              Text(
                                '${_selectedPaths.length} selected',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            if (_loading)
                              const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _isGridView
                            ? _buildGridView(entries)
                            : _buildListView(entries),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Flexible(
                  flex: 3,
                  child: _PreviewPane(entry: focused, preview: _preview),
                ),
              ],
            ),
          ),
          _StatusBar(
            currentPath: _currentPath.isEmpty ? '/' : _currentPath,
            selectionCount: _selectedPaths.length,
            selectionSize: _formatSize(_selectionSize(_currentSelection())),
            onClearSelection: _selectedPaths.isEmpty
                ? null
                : () => setState(() {
                    _selectedPaths.clear();
                    _focused = null;
                    _preview = '';
                  }),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<FileEntry> entries) {
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final item = entries[index];
        final isSelected = _selectedPaths.contains(item.path);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapDown: (details) {
            _focusSingleEntry(item);
            _showEntryContextMenu(context, item, details);
          },
          onDoubleTap: item.isDir ? () => _openEntry(item) : null,
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => _toggleSelection(item),
                ),
                FileIconWidget(
                  fileName: item.name,
                  isDir: item.isDir,
                  size: 24,
                ),
              ],
            ),
            title: Text(item.name),
            subtitle: item.isDir
                ? Text(
                    'Folder',
                    style: TextStyle(color: AppColors.textMuted),
                  )
                : Text(
                    '${FileIcons.getTypeLabel(item.name)} • ${_formatSize(item.size)}',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
            selected: isSelected,
            onTap: () => _select(item),
            onLongPress: () => _rename(item),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                _focusSingleEntry(item);
                await _handleEntryMenuSelection(value, item);
              },
              itemBuilder: (context) => _buildEntryMenuItems(item),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView(List<FileEntry> entries) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final item = entries[index];
        final isSelected = _selectedPaths.contains(item.path);

        return GestureDetector(
          onTap: () => _select(item),
          onDoubleTap: () => _openEntry(item),
          onSecondaryTapDown: (details) {
            _focusSingleEntry(item);
            _showEntryContextMenu(context, item, details);
          },
          onLongPress: () => _rename(item),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accentBlue.withValues(alpha: 0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.accentBlue
                    : AppColors.border.withValues(alpha: 0.3),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Stack(
              children: [
                // Content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon
                      FileIconWidget(
                        fileName: item.name,
                        isDir: item.isDir,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      // Name
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      // Size/type
                      Text(
                        item.isDir ? 'Folder' : _formatSize(item.size),
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Selection checkbox
                Positioned(
                  top: 4,
                  left: 4,
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (_) => _toggleSelection(item),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _DeleteIntent extends Intent {
  const _DeleteIntent();
}

class _CopyPathIntent extends Intent {
  const _CopyPathIntent();
}

class _CopyIntent extends Intent {
  const _CopyIntent();
}

class _MoveIntent extends Intent {
  const _MoveIntent();
}

class _SelectAllIntent extends Intent {
  const _SelectAllIntent();
}

class _PreviewPane extends StatelessWidget {
  const _PreviewPane({required this.entry, required this.preview});

  final FileEntry? entry;
  final String preview;

  @override
  Widget build(BuildContext context) {
    if (entry == null) {
      return const Center(child: Text('Select a file to preview'));
    }

    if (entry!.isDir) {
      return Center(child: Text('Folder: ${entry!.name}'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            entry!.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Text(
              preview.isEmpty ? 'Empty file or failed to load' : preview,
            ),
          ),
        ),
      ],
    );
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _Breadcrumb {
  const _Breadcrumb({required this.label, required this.path});

  final String label;
  final String path;
}

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({required this.crumbs, required this.onSelect});

  final List<_Breadcrumb> crumbs;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < crumbs.length; i++) ...[
            ActionChip(
              label: Text(crumbs[i].label),
              onPressed: () => onSelect(crumbs[i].path),
            ),
            if (i != crumbs.length - 1)
              const Icon(Icons.chevron_right, size: 16),
          ],
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.currentPath,
    required this.selectionCount,
    required this.selectionSize,
    required this.onClearSelection,
  });

  final String currentPath;
  final int selectionCount;
  final String selectionSize;
  final VoidCallback? onClearSelection;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text('Path: $currentPath', overflow: TextOverflow.ellipsis),
          ),
          if (selectionCount > 0)
            Text('Selected: $selectionCount • $selectionSize'),
          if (onClearSelection != null) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: onClearSelection,
              icon: const Icon(Icons.close),
              label: const Text('Clear selection'),
            ),
          ],
        ],
      ),
    );
  }
}

enum _ConflictStrategy { overwrite, skip, cancel }
