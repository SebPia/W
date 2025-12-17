import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/recent_projects_service.dart';
import '../../../providers/persistent_storage_providers.dart';
import '../../../plugins/git/services/git_service.dart';

/// Provider for RecentProjectsService singleton
final recentProjectsServiceProvider = Provider<RecentProjectsService>((ref) {
  return RecentProjectsService.instance;
});

/// Provider for initialization state
final recentProjectsInitProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(recentProjectsServiceProvider);
  await service.initialize();
});

/// Provider for all projects with persistent storage
final allProjectsProvider = FutureProvider<List<ProjectEntry>>((ref) async {
  final persistentProjects = await ref.watch(persistentProjectsProvider.future);
  return persistentProjects.map((map) => ProjectEntry.fromMap(map)).toList();
});

/// Provider for favorite projects with persistent storage
final favoriteProjectsProvider = FutureProvider<List<ProjectEntry>>((
  ref,
) async {
  final allProjects = await ref.watch(allProjectsProvider.future);
  return allProjects.where((p) => p.isFavorite).toList();
});

/// Provider for recent projects with persistent storage
final recentProjectsProvider = FutureProvider<List<ProjectEntry>>((ref) async {
  final allProjects = await ref.watch(allProjectsProvider.future);
  // Sort by last opened, most recent first
  final sorted = List<ProjectEntry>.from(allProjects);
  sorted.sort(
    (a, b) => (b.lastOpened ?? DateTime(2000)).compareTo(
      a.lastOpened ?? DateTime(2000),
    ),
  );
  return sorted;
});

/// Filter mode for projects list
enum ProjectFilterMode { all, favorites, recent }

/// Provider for current filter mode
final projectFilterModeProvider = StateProvider<ProjectFilterMode>((ref) {
  return ProjectFilterMode.all;
});

/// Provider for currently selected project (for topbar switcher)
final selectedProjectProvider = StateProvider<ProjectEntry?>((ref) => null);

/// Provider for search query
final projectSearchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for filtered projects based on mode and search
final filteredProjectsProvider = FutureProvider<List<ProjectEntry>>((
  ref,
) async {
  final filterMode = ref.watch(projectFilterModeProvider);
  final searchQuery = ref.watch(projectSearchQueryProvider);

  List<ProjectEntry> projects;

  switch (filterMode) {
    case ProjectFilterMode.favorites:
      final all = await ref.watch(allProjectsProvider.future);
      projects = all.where((p) => p.isFavorite).toList();
    case ProjectFilterMode.recent:
      projects = await ref.watch(recentProjectsProvider.future);
    case ProjectFilterMode.all:
      projects = await ref.watch(allProjectsProvider.future);
  }

  // Apply search filter
  if (searchQuery.isNotEmpty) {
    final lowerQuery = searchQuery.toLowerCase();
    projects = projects.where((p) {
      return p.name.toLowerCase().contains(lowerQuery) ||
          p.path.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  return projects;
});

/// Actions for managing projects
class ProjectActions {
  ProjectActions(this.ref);
  final Ref ref;

  Future<void> addProject(ProjectEntry project) async {
    final projects = await ref.read(allProjectsProvider.future);
    projects.add(project);
    final projectMaps = projects.map((p) => p.toMap()).toList();
    await savePersistentProjects(ref, projectMaps);
  }

  Future<void> openProject(String path, {String? name}) async {
    final projects = await ref.read(allProjectsProvider.future);
    final index = projects.indexWhere((p) => p.path == path);
    if (index >= 0) {
      projects[index] = projects[index].copyWith(lastOpened: DateTime.now());
      final projectMaps = projects.map((p) => p.toMap()).toList();
      await savePersistentProjects(ref, projectMaps);
    }
  }

  Future<void> toggleFavorite(String path) async {
    final projects = await ref.read(allProjectsProvider.future);
    final index = projects.indexWhere((p) => p.path == path);
    if (index >= 0) {
      projects[index] = projects[index].copyWith(
        isFavorite: !projects[index].isFavorite,
      );
      final projectMaps = projects.map((p) => p.toMap()).toList();
      await savePersistentProjects(ref, projectMaps);
    }
  }

  Future<void> removeProject(String path) async {
    final projects = await ref.read(allProjectsProvider.future);
    projects.removeWhere((p) => p.path == path);
    final projectMaps = projects.map((p) => p.toMap()).toList();
    await savePersistentProjects(ref, projectMaps);
  }

  Future<void> clearRecent() async {
    final projects = await ref.read(allProjectsProvider.future);
    for (int i = 0; i < projects.length; i++) {
      projects[i] = projects[i].copyWith(lastOpened: null);
    }
    final projectMaps = projects.map((p) => p.toMap()).toList();
    await savePersistentProjects(ref, projectMaps);
  }
}

/// Provider for project actions
final projectActionsProvider = Provider<ProjectActions>((ref) {
  return ProjectActions(ref);
});

/// Provider for git status of a project
final projectGitStatusProvider = FutureProvider.family<GitStatus?, String>((
  ref,
  projectPath,
) async {
  final gitService = GitService.instance;

  // Check if it's a git repository
  final isRepo = await gitService.isRepository(projectPath);
  if (!isRepo) return null;

  // Get status
  return gitService.getStatus(projectPath);
});
