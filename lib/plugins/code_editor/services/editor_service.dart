import 'dart:io';

/// Editor tab model
class EditorTab {
  EditorTab({
    required this.id,
    required this.filePath,
    required this.fileName,
    this.content = '',
    this.isModified = false,
    this.language,
  });

  final String id;
  final String filePath;
  final String fileName;
  String content;
  bool isModified;
  String? language;

  /// Detect language from file extension
  static String? detectLanguage(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    return _extensionToLanguage[ext];
  }

  static const Map<String, String> _extensionToLanguage = {
    'dart': 'dart',
    'js': 'javascript',
    'jsx': 'javascript',
    'ts': 'typescript',
    'tsx': 'typescript',
    'py': 'python',
    'rb': 'ruby',
    'java': 'java',
    'kt': 'kotlin',
    'swift': 'swift',
    'go': 'go',
    'rs': 'rust',
    'c': 'c',
    'cpp': 'cpp',
    'h': 'c',
    'hpp': 'cpp',
    'cs': 'csharp',
    'php': 'php',
    'html': 'html',
    'htm': 'html',
    'css': 'css',
    'scss': 'scss',
    'sass': 'sass',
    'less': 'less',
    'json': 'json',
    'xml': 'xml',
    'yaml': 'yaml',
    'yml': 'yaml',
    'md': 'markdown',
    'sql': 'sql',
    'sh': 'shell',
    'bash': 'shell',
    'zsh': 'shell',
    'ps1': 'powershell',
    'dockerfile': 'dockerfile',
    'makefile': 'makefile',
    'gradle': 'groovy',
    'groovy': 'groovy',
    'lua': 'lua',
    'r': 'r',
    'vue': 'vue',
    'svelte': 'svelte',
  };

  EditorTab copyWith({
    String? id,
    String? filePath,
    String? fileName,
    String? content,
    bool? isModified,
    String? language,
  }) {
    return EditorTab(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      content: content ?? this.content,
      isModified: isModified ?? this.isModified,
      language: language ?? this.language,
    );
  }
}

/// Editor service for managing tabs and file operations
class EditorService {
  EditorService._();
  static final instance = EditorService._();

  final List<EditorTab> _tabs = [];
  int _tabCounter = 0;

  List<EditorTab> get tabs => List.unmodifiable(_tabs);

  /// Open a file in a new tab
  Future<EditorTab> openFile(String filePath) async {
    // Check if already open
    final existing = _tabs.where((t) => t.filePath == filePath).firstOrNull;
    if (existing != null) {
      return existing;
    }

    final file = File(filePath);
    final fileName = filePath.split('/').last;
    String content = '';

    if (await file.exists()) {
      content = await file.readAsString();
    }

    final tab = EditorTab(
      id: 'tab-${++_tabCounter}',
      filePath: filePath,
      fileName: fileName,
      content: content,
      language: EditorTab.detectLanguage(fileName),
    );

    _tabs.add(tab);
    return tab;
  }

  /// Create a new untitled tab
  EditorTab createNew({String? language}) {
    final tab = EditorTab(
      id: 'tab-${++_tabCounter}',
      filePath: '',
      fileName: 'Untitled-$_tabCounter',
      content: '',
      language: language,
    );
    _tabs.add(tab);
    return tab;
  }

  /// Close a tab
  void closeTab(String tabId) {
    _tabs.removeWhere((t) => t.id == tabId);
  }

  /// Save a tab to file
  Future<bool> saveTab(EditorTab tab) async {
    if (tab.filePath.isEmpty) {
      return false; // Need save-as dialog
    }

    try {
      final file = File(tab.filePath);
      await file.writeAsString(tab.content);
      tab.isModified = false;
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Save tab with new path
  Future<bool> saveTabAs(EditorTab tab, String newPath) async {
    try {
      final file = File(newPath);
      await file.writeAsString(tab.content);

      // Update tab info
      final index = _tabs.indexWhere((t) => t.id == tab.id);
      if (index != -1) {
        _tabs[index] = tab.copyWith(
          filePath: newPath,
          fileName: newPath.split('/').last,
          isModified: false,
          language: EditorTab.detectLanguage(newPath.split('/').last),
        );
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Update tab content
  void updateContent(String tabId, String content) {
    final tab = _tabs.where((t) => t.id == tabId).firstOrNull;
    if (tab != null) {
      tab.content = content;
      tab.isModified = true;
    }
  }

  /// Check if any tabs have unsaved changes
  bool get hasUnsavedChanges => _tabs.any((t) => t.isModified);

  /// Get tabs with unsaved changes
  List<EditorTab> get unsavedTabs => _tabs.where((t) => t.isModified).toList();

  /// Close all tabs
  void closeAll() {
    _tabs.clear();
  }
}

/// Find and replace result
class SearchResult {
  const SearchResult({
    required this.line,
    required this.column,
    required this.length,
    required this.text,
  });

  final int line;
  final int column;
  final int length;
  final String text;
}

/// Find in content
List<SearchResult> findInContent(String content, String query, {bool caseSensitive = false, bool regex = false}) {
  final results = <SearchResult>[];
  if (query.isEmpty) return results;

  final lines = content.split('\n');
  Pattern pattern;

  if (regex) {
    try {
      pattern = RegExp(query, caseSensitive: caseSensitive);
    } catch (e) {
      return results;
    }
  } else {
    pattern = caseSensitive ? query : RegExp(RegExp.escape(query), caseSensitive: false);
  }

  for (var lineNum = 0; lineNum < lines.length; lineNum++) {
    final line = lines[lineNum];
    final matches = pattern.allMatches(line);

    for (final match in matches) {
      results.add(SearchResult(
        line: lineNum + 1,
        column: match.start + 1,
        length: match.end - match.start,
        text: line,
      ));
    }
  }

  return results;
}

/// Replace in content
String replaceInContent(
  String content,
  String query,
  String replacement, {
  bool caseSensitive = false,
  bool regex = false,
  bool replaceAll = true,
}) {
  if (query.isEmpty) return content;

  Pattern pattern;

  if (regex) {
    try {
      pattern = RegExp(query, caseSensitive: caseSensitive);
    } catch (e) {
      return content;
    }
  } else {
    pattern = caseSensitive ? query : RegExp(RegExp.escape(query), caseSensitive: false);
  }

  if (replaceAll) {
    return content.replaceAll(pattern, replacement);
  } else {
    return content.replaceFirst(pattern, replacement);
  }
}
