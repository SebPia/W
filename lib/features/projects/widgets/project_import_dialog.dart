import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import '../../../theme/colors.dart';
import '../../../theme/app_theme.dart';
import '../models/detected_project.dart';
import '../providers/detection_providers.dart';
import '../providers/projects_providers.dart';
import '../services/recent_projects_service.dart';

class ProjectImportDialog extends ConsumerStatefulWidget {
  const ProjectImportDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surfaceThemed(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.borderThemed(ctx).withValues(alpha: 0.3)),
        ),
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.85,
          height: MediaQuery.of(ctx).size.height * 0.85,
          constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 800),
          child: const ProjectImportDialog(),
        ),
      ),
    );
  }

  @override
  ConsumerState<ProjectImportDialog> createState() =>
      _ProjectImportDialogState();
}

class _ProjectImportDialogState extends ConsumerState<ProjectImportDialog> {
  final _rootPathController = TextEditingController(
    text: '/home/sebzu/Projekty',
  );
  String? _selectedPath;
  final _selected = <String, DetectedProject>{};

  @override
  void dispose() {
    _rootPathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final root = _selectedPath ?? _rootPathController.text.trim();
    final asyncDetected = ref.watch(detectedProjectsProvider(root));

    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: asyncDetected.when(
            data: (projects) => _buildResults(projects),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
        ),
        _buildFooter(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.folder_copy_rounded, color: AppColors.accentBlue),
          const SizedBox(width: 12),
          Text(
            'Import Projects from Folder',
            style: TextStyle(
              color: AppColors.textPrimaryThemed(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 420,
            child: TextField(
              controller: _rootPathController,
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Root Path',
                suffixIcon: IconButton(
                  tooltip: 'Pick Folder',
                  icon: const Icon(Icons.folder_open),
                  onPressed: () async {
                    final picked = await FilePicker.platform.getDirectoryPath();
                    if (picked != null && mounted) {
                      setState(() {
                        _rootPathController.text = picked;
                        _selectedPath = picked;
                      });
                    }
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => setState(() {
                _selectedPath = _rootPathController.text.trim();
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<DetectedProject> projects) {
    if (projects.isEmpty) {
      return Builder(
        builder: (context) => Center(
          child: Text(
            'No projects detected in this folder.',
            style: TextStyle(color: AppColors.textSecondaryThemed(context)),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: projects.length,
      separatorBuilder: (_, __) => Builder(
        builder: (context) =>
            Divider(color: AppColors.borderThemed(context).withValues(alpha: 0.2)),
      ),
      itemBuilder: (ctx, i) {
        final p = projects[i];
        final selected = _selected.containsKey(p.path);
        return InkWell(
          onTap: () {
            setState(() {
              if (selected) {
                _selected.remove(p.path);
              } else {
                _selected[p.path] = p;
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.surfaceThemed(ctx).withValues(alpha: 0.6)
                  : AppColors.backgroundThemed(ctx),
              border: Border.all(
                color: selected
                    ? AppColors.borderThemed(ctx).withValues(alpha: 0.4)
                    : AppColors.borderThemed(ctx).withValues(alpha: 0.1),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selected[p.path] = p;
                    } else {
                      _selected.remove(p.path);
                    }
                  }),
                ),
                Expanded(child: _buildProjectMeta(p)),
                const SizedBox(width: 12),
                _buildOptions(p),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProjectMeta(DetectedProject p) {
    final chips = <Widget>[];
    if (p.hasGit) chips.add(const Chip(label: Text('Git')));
    for (final pm in p.packageManagers) {
      chips.add(Chip(label: Text(pm.name)));
    }
    for (final f in p.frameworks) {
      chips.add(Chip(label: Text(f)));
    }
    for (final db in p.databases) {
      chips.add(Chip(label: Text(db)));
    }
    if (p.dockerFiles.isNotEmpty) chips.add(const Chip(label: Text('Docker')));

    return Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            style: TextStyle(
              color: AppColors.textPrimaryThemed(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p.path,
            style: TextStyle(color: AppColors.textSecondaryThemed(context), fontSize: 12),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: -6, children: chips),
        ],
      ),
    );
  }

  Widget _buildOptions(DetectedProject p) {
    final selected = _selected[p.path] ?? p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _switch(
          'Git',
          selected.options.enableGit,
          (v) => _updateOptions(p, selected.options.copyWith(enableGit: v)),
        ),
        _switch(
          'File Manager',
          selected.options.enableFileManager,
          (v) => _updateOptions(
            p,
            selected.options.copyWith(enableFileManager: v),
          ),
        ),
        _switch(
          'Notes',
          selected.options.enableNotes,
          (v) => _updateOptions(p, selected.options.copyWith(enableNotes: v)),
        ),
        _switch(
          'AI Knowledge',
          selected.options.enableAiKnowledge,
          (v) => _updateOptions(
            p,
            selected.options.copyWith(enableAiKnowledge: v),
          ),
        ),
        _switch(
          'Package Detection',
          selected.options.enablePackageDetection,
          (v) => _updateOptions(
            p,
            selected.options.copyWith(enablePackageDetection: v),
          ),
        ),
        _switch(
          'Database Management',
          selected.options.enableDatabaseManagement,
          (v) => _updateOptions(
            p,
            selected.options.copyWith(enableDatabaseManagement: v),
          ),
        ),
      ],
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(value: value, onChanged: onChanged),
        Text(label),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${_selected.length} selected',
            style: TextStyle(color: AppColors.textSecondaryThemed(context)),
          ),
          const Spacer(),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _selected.isEmpty ? null : _importSelected,
            icon: const Icon(Icons.download_done, size: 16),
            label: const Text('Import Selected'),
          ),
        ],
      ),
    );
  }

  Future<void> _importSelected() async {
    final actions = ref.read(projectActionsProvider);
    for (final p in _selected.values) {
      await actions.addProject(
        ProjectEntry(
          path: p.path,
          name: p.name,
          description: _describe(p),
          framework: p.frameworks.isNotEmpty ? p.frameworks.first : null,
          iconName: null,
          options: p.options,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _describe(DetectedProject p) {
    final parts = <String>[];
    if (p.packageManagers.isNotEmpty) {
      parts.add('Packages: ${p.packageManagers.map((e) => e.name).join(', ')}');
    }
    if (p.frameworks.isNotEmpty) {
      parts.add('Frameworks: ${p.frameworks.join(', ')}');
    }
    if (p.databases.isNotEmpty) {
      parts.add('DB: ${p.databases.join(', ')}');
    }
    if (p.dockerFiles.isNotEmpty) parts.add('Docker');
    if (p.hasGit) parts.add('Git');
    return parts.join(' • ');
  }

  void _updateOptions(DetectedProject p, ProjectOptions copyWith) {}
}
