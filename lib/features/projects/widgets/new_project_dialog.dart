import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../models/project_template.dart';
import '../services/project_service.dart';
import '../../settings/providers/settings_providers.dart';

/// Dialog for creating a new project from a template
class NewProjectDialog extends ConsumerStatefulWidget {
  const NewProjectDialog({super.key});

  static Future<ProjectResult?> show(BuildContext context) {
    return showDialog<ProjectResult>(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => const NewProjectDialog(),
    );
  }

  @override
  ConsumerState<NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends ConsumerState<NewProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pathController = TextEditingController();

  TemplateCategory? _selectedCategory;
  ProjectTemplate? _selectedTemplate;
  bool _useAi = false;
  final _aiPromptController = TextEditingController();

  bool _isCreating = false;
  String _progressMessage = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider).valueOrNull;
    _pathController.text = settings?.projectsPath ?? '/home/sebzu/Projekty';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _pathController.dispose();
    _aiPromptController.dispose();
    super.dispose();
  }

  Future<void> _createProject() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTemplate == null) {
      setState(() {
        _errorMessage = 'Please select a template';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _progressMessage = 'Starting...';
      _errorMessage = null;
    });

    final config = ProjectConfig(
      name: _nameController.text.trim(),
      path: _pathController.text.trim(),
      template: _selectedTemplate!,
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      useAi: _useAi,
      aiPrompt: _aiPromptController.text.trim().isNotEmpty
          ? _aiPromptController.text.trim()
          : null,
    );

    final result = await ProjectService.instance.createProject(
      config,
      onProgress: (message) {
        setState(() {
          _progressMessage = message;
        });
      },
    );

    if (mounted) {
      if (result.success) {
        Navigator.of(context).pop(result);
      } else {
        setState(() {
          _isCreating = false;
          _errorMessage = result.error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.75,
        height: MediaQuery.of(context).size.height * 0.8,
        constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
        decoration: BoxDecoration(
          color: AppColors.surfaceThemed(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
        child: _isCreating ? _buildCreatingView() : _buildFormView(),
      ),
    );
  }

  Widget _buildCreatingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            'Creating Project...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _progressMessage,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView() {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.create_new_folder_rounded, color: AppColors.accentBlue),
              const SizedBox(width: 12),
              Text(
                'New Project',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryThemed(context),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        // Error message
        if (_errorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: AppColors.error.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _errorMessage = null),
                  icon: const Icon(Icons.close, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        // Content
        Expanded(
          child: Row(
            children: [
              // Template selection
              Expanded(
                flex: 2,
                child: _buildTemplateSelection(),
              ),
              Container(
                width: 1,
                color: AppColors.borderThemed(context).withValues(alpha: 0.3),
              ),
              // Project details
              Expanded(
                flex: 3,
                child: _buildProjectDetails(),
              ),
            ],
          ),
        ),
        // Footer
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _selectedTemplate != null ? _createProject : null,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Project'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category tabs
        Container(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TemplateCategory.values.map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(category.label),
                    avatar: Icon(category.icon, size: 16),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? category : null;
                        if (!selected) _selectedTemplate = null;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        // Templates list
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: _getFilteredTemplates().map((template) {
              final isSelected = _selectedTemplate?.id == template.id;
              return _TemplateCard(
                template: template,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    _selectedTemplate = template;
                    _selectedCategory = template.category;
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<ProjectTemplate> _getFilteredTemplates() {
    if (_selectedCategory == null) {
      return BuiltInTemplates.all;
    }
    return BuiltInTemplates.getByCategory(_selectedCategory!);
  }

  Widget _buildProjectDetails() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_selectedTemplate != null) ...[
            // Selected template info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _selectedTemplate!.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedTemplate!.color.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _selectedTemplate!.icon,
                    size: 32,
                    color: _selectedTemplate!.color,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedTemplate!.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                        ),
                        Text(
                          _selectedTemplate!.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondaryThemed(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          // Project name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Project Name',
              hintText: 'my-awesome-project',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a project name';
              }
              if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(value)) {
                return 'Use only letters, numbers, underscores, and hyphens';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Project path
          TextFormField(
            controller: _pathController,
            decoration: InputDecoration(
              labelText: 'Location',
              hintText: '~/Projects',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.folder_open),
                onPressed: () {
                  // TODO: Open directory picker
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a location';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Description
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'A brief description of your project',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 24),
          // AI Enhancement
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accentPink.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.accentPink.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.accentPink,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'AI-Enhanced Generation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _useAi,
                      onChanged: (v) => setState(() => _useAi = v),
                    ),
                  ],
                ),
                if (_useAi) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _aiPromptController,
                    decoration: const InputDecoration(
                      labelText: 'What should the AI help create?',
                      hintText: 'e.g., A REST API with user authentication and CRUD operations',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Template card widget
class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  final ProjectTemplate template;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected
          ? template.color.withValues(alpha: 0.1)
          : AppColors.surfaceThemed(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? template.color.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: template.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  template.icon,
                  size: 20,
                  color: template.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    Text(
                      template.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryThemed(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: template.color,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
