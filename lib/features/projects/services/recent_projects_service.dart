import '../../../services/persistent_storage_service.dart';
import '../models/detected_project.dart';

/// Represents a project entry for recent/favorites list
class ProjectEntry {
  const ProjectEntry({
    required this.path,
    required this.name,
    this.description,
    this.lastOpened,
    this.isFavorite = false,
    this.framework,
    this.iconName,
    this.options,
  });

  final String path;
  final String name;
  final String? description;
  final DateTime? lastOpened;
  final bool isFavorite;
  final String? framework;
  final String? iconName;
  final ProjectOptions? options;

  ProjectEntry copyWith({
    String? path,
    String? name,
    String? description,
    DateTime? lastOpened,
    bool? isFavorite,
    String? framework,
    String? iconName,
    ProjectOptions? options,
  }) {
    return ProjectEntry(
      path: path ?? this.path,
      name: name ?? this.name,
      description: description ?? this.description,
      lastOpened: lastOpened ?? this.lastOpened,
      isFavorite: isFavorite ?? this.isFavorite,
      framework: framework ?? this.framework,
      iconName: iconName ?? this.iconName,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'name': name,
      'description': description,
      'lastOpened': lastOpened?.toIso8601String(),
      'isFavorite': isFavorite,
      'framework': framework,
      'iconName': iconName,
      'options': options?.toJson(),
    };
  }

  factory ProjectEntry.fromJson(Map<String, dynamic> json) {
    return ProjectEntry(
      path: json['path'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      lastOpened: json['lastOpened'] != null
          ? DateTime.parse(json['lastOpened'] as String)
          : null,
      isFavorite: json['isFavorite'] as bool? ?? false,
      framework: json['framework'] as String?,
      iconName: json['iconName'] as String?,
      options: (json['options'] is Map<String, dynamic>)
          ? ProjectOptions.fromJson(json['options'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Convert to Map for persistent storage
  Map<String, dynamic> toMap() {
    return toJson();
  }

  /// Create from Map for persistent storage
  factory ProjectEntry.fromMap(Map<String, dynamic> map) {
    return ProjectEntry.fromJson(map);
  }
}

/// Service for managing recent and favorite projects.
///
/// Data is stored in user config directory:
/// - Linux: ~/.config/pmstack/projects.json
/// - macOS: ~/Library/Application Support/pmstack/projects.json
/// - Windows: %APPDATA%\pmstack\projects.json
class RecentProjectsService {
  RecentProjectsService._();
  static final instance = RecentProjectsService._();

  static const _fileName = 'projects.json';
  static const _maxRecentProjects = 20;
  final _storage = PersistentStorageService.instance;

  final List<ProjectEntry> _projects = [];
  bool _initialized = false;

  /// Initialize the service
  Future<void> initialize() async {
    if (_initialized) return;
    await _loadProjects();
    _initialized = true;
  }

  /// Get all projects
  List<ProjectEntry> get allProjects => List.unmodifiable(_projects);

  /// Get favorite projects
  List<ProjectEntry> get favoriteProjects =>
      _projects.where((p) => p.isFavorite).toList();

  /// Get recent projects (sorted by lastOpened)
  List<ProjectEntry> get recentProjects {
    final sorted = _projects.toList()
      ..sort((a, b) {
        final aTime = a.lastOpened ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastOpened ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
    return sorted.take(10).toList();
  }

  /// Add or update a project
  Future<void> addProject(ProjectEntry project) async {
    final existingIndex = _projects.indexWhere((p) => p.path == project.path);

    if (existingIndex != -1) {
      // Update existing
      _projects[existingIndex] = project;
    } else {
      // Add new
      _projects.insert(0, project);

      // Limit to max size (keep favorites)
      if (_projects.length > _maxRecentProjects) {
        final nonFavorites = _projects.where((p) => !p.isFavorite).toList();
        if (nonFavorites.length > _maxRecentProjects - 5) {
          // Remove oldest non-favorite
          final oldest = nonFavorites.last;
          _projects.remove(oldest);
        }
      }
    }

    await _saveProjects();
  }

  /// Record project opening (updates lastOpened)
  Future<void> recordProjectOpen(String path, {String? name}) async {
    final existingIndex = _projects.indexWhere((p) => p.path == path);

    if (existingIndex != -1) {
      _projects[existingIndex] = _projects[existingIndex].copyWith(
        lastOpened: DateTime.now(),
      );
    } else {
      _projects.insert(
        0,
        ProjectEntry(
          path: path,
          name: name ?? _extractProjectName(path),
          lastOpened: DateTime.now(),
        ),
      );
    }

    await _saveProjects();
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String path) async {
    final index = _projects.indexWhere((p) => p.path == path);
    if (index == -1) return;

    _projects[index] = _projects[index].copyWith(
      isFavorite: !_projects[index].isFavorite,
    );

    await _saveProjects();
  }

  /// Set favorite status
  Future<void> setFavorite(String path, bool isFavorite) async {
    final index = _projects.indexWhere((p) => p.path == path);
    if (index == -1) return;

    _projects[index] = _projects[index].copyWith(isFavorite: isFavorite);
    await _saveProjects();
  }

  /// Remove a project from the list
  Future<void> removeProject(String path) async {
    _projects.removeWhere((p) => p.path == path);
    await _saveProjects();
  }

  /// Update project info
  Future<void> updateProject(
    String path, {
    String? name,
    String? description,
    String? framework,
  }) async {
    final index = _projects.indexWhere((p) => p.path == path);
    if (index == -1) return;

    _projects[index] = _projects[index].copyWith(
      name: name,
      description: description,
      framework: framework,
    );

    await _saveProjects();
  }

  /// Clear all recent projects (keep favorites)
  Future<void> clearRecent() async {
    _projects.removeWhere((p) => !p.isFavorite);
    await _saveProjects();
  }

  /// Clear all projects
  Future<void> clearAll() async {
    _projects.clear();
    await _saveProjects();
  }

  /// Search projects by name or path
  List<ProjectEntry> search(String query) {
    final lowerQuery = query.toLowerCase();
    return _projects.where((p) {
      return p.name.toLowerCase().contains(lowerQuery) ||
          p.path.toLowerCase().contains(lowerQuery) ||
          (p.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  String _extractProjectName(String path) {
    final segments = path.split('/');
    return segments.isNotEmpty ? segments.last : path;
  }

  Future<void> _loadProjects() async {
    try {
      final data = await _storage.loadJson(_fileName);
      if (data != null) {
        final items = data['projects'] as List<dynamic>?;
        if (items != null) {
          _projects.clear();
          _projects.addAll(
            items.map((e) => ProjectEntry.fromJson(e as Map<String, dynamic>)),
          );
        }
      }
    } catch (e) {
      // Ignore errors, start fresh
    }
  }

  Future<void> _saveProjects() async {
    try {
      final data = {'projects': _projects.map((p) => p.toJson()).toList()};
      await _storage.saveJson(_fileName, data);
    } catch (e) {
      // Ignore errors
    }
  }
}
