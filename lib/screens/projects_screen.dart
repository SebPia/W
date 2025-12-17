import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';
import '../features/projects/providers/projects_providers.dart';
import '../features/projects/services/recent_projects_service.dart';
import '../features/projects/widgets/new_project_dialog.dart';
import '../features/projects/widgets/project_import_dialog.dart';
import '../plugins/git/services/git_service.dart';

/// Projects screen - manages project list and creation
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterMode = ref.watch(projectFilterModeProvider);
    final projectsAsync = ref.watch(filteredProjectsProvider);
    final actions = ref.watch(projectActionsProvider);

    return Container(
      color: AppColors.backgroundThemed(context),
      padding: const EdgeInsets.all(24),
      child: projectsAsync.when(
        data: (projects) =>
            _buildProjectsView(context, filterMode, projects, actions),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Error loading projects: $err')),
      ),
    );
  }

  Widget _buildProjectsView(
    BuildContext context,
    ProjectFilterMode filterMode,
    List<ProjectEntry> projects,
    ProjectActions actions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Projects',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryThemed(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your development projects',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondaryThemed(context),
                    ),
                  ),
                ],
              ),
            ),
            // Actions
            FilledButton.icon(
              onPressed: () => _showNewProjectDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Project'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _importProject(context, actions),
              icon: const Icon(Icons.folder_open, size: 18),
              label: const Text('Import'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Search and filters
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search projects...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                    .read(projectSearchQueryProvider.notifier)
                                    .state =
                                '';
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  ref.read(projectSearchQueryProvider.notifier).state = value;
                },
              ),
            ),
            const SizedBox(width: 12),
            SegmentedButton<ProjectFilterMode>(
              segments: const [
                ButtonSegment(value: ProjectFilterMode.all, label: Text('All')),
                ButtonSegment(
                  value: ProjectFilterMode.favorites,
                  label: Text('Favorites'),
                ),
                ButtonSegment(
                  value: ProjectFilterMode.recent,
                  label: Text('Recent'),
                ),
              ],
              selected: {filterMode},
              onSelectionChanged: (value) {
                ref.read(projectFilterModeProvider.notifier).state =
                    value.first;
              },
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Projects list or empty state
        Expanded(
          child: projects.isEmpty
              ? _buildEmptyState(context, filterMode)
              : _buildProjectsList(context, projects, actions),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, ProjectFilterMode filterMode) {
    final (icon, title, subtitle) = switch (filterMode) {
      ProjectFilterMode.favorites => (
        Icons.star_outline,
        'No favorite projects',
        'Star projects to add them to your favorites',
      ),
      ProjectFilterMode.recent => (
        Icons.history,
        'No recent projects',
        'Open a project to see it here',
      ),
      ProjectFilterMode.all => (
        Icons.folder_special_outlined,
        'No projects yet',
        'Create a new project or import an existing one',
      ),
    };

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textMutedThemed(context)),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: AppColors.textMutedThemed(context)),
          ),
          if (filterMode == ProjectFilterMode.all) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _showNewProjectDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Create Project'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProjectsList(
    BuildContext context,
    List<ProjectEntry> projects,
    ProjectActions actions,
  ) {
    return ListView.builder(
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return _ProjectCard(
          project: project,
          onOpen: () async {
            await actions.openProject(project.path, name: project.name);
            if (context.mounted) {
              context.go('/files', extra: {'path': project.path});
            }
          },
          onToggleFavorite: () => actions.toggleFavorite(project.path),
          onRemove: () => actions.removeProject(project.path),
        );
      },
    );
  }

  void _showNewProjectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const NewProjectDialog(),
    );
  }

  Future<void> _importProject(
    BuildContext context,
    ProjectActions actions,
  ) async {
    await ProjectImportDialog.show(context);
  }
}

/// Card widget for displaying a project with git status
class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({
    required this.project,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onRemove,
  });

  final ProjectEntry project;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gitStatusAsync = ref.watch(projectGitStatusProvider(project.path));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surfaceThemed(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getFrameworkColor(
                    project.framework,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getFrameworkIcon(project.framework),
                  color: _getFrameworkColor(project.framework),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                        ),
                        if (project.framework != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getFrameworkColor(
                                project.framework,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              project.framework!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _getFrameworkColor(project.framework),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.path,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMutedThemed(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Git status badges
                    gitStatusAsync.when(
                      data: (gitStatus) {
                        if (gitStatus == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              // Branch badge
                              _GitBadge(
                                icon: Icons.alt_route_rounded,
                                label: gitStatus.branch,
                                color: AppColors.accentCyan,
                              ),
                              // Changes badge
                              if (gitStatus.totalChanges > 0)
                                _GitBadge(
                                  icon: Icons.edit_note_rounded,
                                  label: '${gitStatus.totalChanges} changes',
                                  color: AppColors.accentOrange,
                                ),
                              // Ahead badge
                              if (gitStatus.ahead > 0)
                                _GitBadge(
                                  icon: Icons.arrow_upward_rounded,
                                  label: '${gitStatus.ahead} ahead',
                                  color: AppColors.accentGreen,
                                ),
                              // Behind badge
                              if (gitStatus.behind > 0)
                                _GitBadge(
                                  icon: Icons.arrow_downward_rounded,
                                  label: '${gitStatus.behind} behind',
                                  color: AppColors.accentPink,
                                ),
                              // Clean badge
                              if (gitStatus.isClean)
                                _GitBadge(
                                  icon: Icons.check_circle_outline,
                                  label: 'Clean',
                                  color: AppColors.success,
                                ),
                            ],
                          ),
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    if (project.lastOpened != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Last opened: ${_formatDate(project.lastOpened!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMutedThemed(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Actions
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(
                  project.isFavorite ? Icons.star : Icons.star_outline,
                  color: project.isFavorite
                      ? AppColors.accentOrange
                      : AppColors.textMutedThemed(context),
                ),
                tooltip: project.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'remove') onRemove();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'remove',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Remove'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getFrameworkIcon(String? framework) {
    if (framework == null) return Icons.folder_rounded;

    return switch (framework.toLowerCase()) {
      'flutter' => Icons.flutter_dash,
      'react' => Icons.code,
      'vue' => Icons.code,
      'angular' => Icons.code,
      'laravel' => Icons.code,
      'django' => Icons.code,
      'node' || 'nodejs' => Icons.javascript,
      _ => Icons.folder_rounded,
    };
  }

  Color _getFrameworkColor(String? framework) {
    if (framework == null) return AppColors.accentBlue;

    return switch (framework.toLowerCase()) {
      'flutter' => const Color(0xFF0175C2),
      'react' => const Color(0xFF61DAFB),
      'vue' => const Color(0xFF4FC08D),
      'angular' => const Color(0xFFDD0031),
      'laravel' => const Color(0xFFFF2D20),
      'django' => const Color(0xFF092E20),
      'node' || 'nodejs' => const Color(0xFF339933),
      _ => AppColors.accentBlue,
    };
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes} min ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// Git status badge widget
class _GitBadge extends StatelessWidget {
  const _GitBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
