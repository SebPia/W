import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/colors.dart';
import '../models/learning_prompt.dart';
import '../services/dev_ai_learner_service.dart';

/// Dev AI Learner toolbox widget
class DevAILearnerWidget extends StatefulWidget {
  const DevAILearnerWidget({super.key});

  @override
  State<DevAILearnerWidget> createState() => _DevAILearnerWidgetState();
}

class _DevAILearnerWidgetState extends State<DevAILearnerWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = DevAILearnerService.instance;
  bool _isLoading = true;
  LearningCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initialize();
  }

  Future<void> _initialize() async {
    await _service.initialize();
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        _buildHeader(),
        const SizedBox(height: 16),

        // Tabs
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.accentPink,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textMuted,
            tabs: const [
              Tab(text: 'My Prompts'),
              Tab(text: 'Templates'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_buildMyPromptsTab(), _buildTemplatesTab()],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final stats = _service.getStatistics();

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.psychology_rounded,
            color: AppColors.onGradient(context),
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dev AI Learner',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${stats['active']} active prompts • ${stats['total']} total',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        // Actions
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.download_rounded, size: 18),
                  SizedBox(width: 12),
                  Text('Export'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'import',
              child: Row(
                children: [
                  Icon(Icons.upload_rounded, size: 18),
                  SizedBox(width: 12),
                  Text('Import'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMyPromptsTab() {
    final prompts = _selectedCategory != null
        ? _service.getByCategory(_selectedCategory!)
        : _service.allPrompts;

    return Column(
      children: [
        // Category filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(null, 'All'),
              ...LearningCategory.values.map(
                (c) => _buildFilterChip(c, c.label),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Prompts list
        Expanded(
          child: prompts.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: prompts.length,
                  itemBuilder: (context, index) {
                    return _buildPromptCard(prompts[index]);
                  },
                ),
        ),

        // Add button
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _showAddPromptDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Custom Prompt'),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplatesTab() {
    final templates = LearningPromptTemplate.templates;
    final grouped = <LearningCategory, List<LearningPromptTemplate>>{};

    for (final template in templates) {
      grouped.putIfAbsent(template.category, () => []).add(template);
    }

    return ListView(
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Row(
              children: [
                Icon(entry.key.icon, size: 18, color: entry.key.color),
                const SizedBox(width: 8),
                Text(
                  entry.key.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Templates
            ...entry.value.map((t) => _buildTemplateCard(t)),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildFilterChip(LearningCategory? category, String label) {
    final isSelected = _selectedCategory == category;
    final color = category?.color ?? AppColors.accentBlue;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        selected: isSelected,
        selectedColor: color,
        backgroundColor: AppColors.surface,
        checkmarkColor: Colors.white,
        side: BorderSide(color: isSelected ? color : AppColors.border),
        onSelected: (_) {
          setState(() => _selectedCategory = category);
        },
      ),
    );
  }

  Widget _buildPromptCard(LearningPrompt prompt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: prompt.isActive
              ? prompt.category.color.withValues(alpha: 0.5)
              : AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: prompt.category.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    prompt.category.icon,
                    size: 16,
                    color: prompt.category.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prompt.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        prompt.category.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Priority indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(
                      prompt.priority,
                    ).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'P${prompt.priority}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getPriorityColor(prompt.priority),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Active toggle
                Switch(
                  value: prompt.isActive,
                  activeColor: prompt.category.color,
                  onChanged: (_) async {
                    await _service.toggleActive(prompt.id);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          // Content preview
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              prompt.content,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () => _showEditPromptDialog(prompt),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  color: AppColors.textMuted,
                  tooltip: 'Edit',
                ),
                IconButton(
                  onPressed: () => _showDeleteConfirmation(prompt),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: AppColors.error,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(LearningPromptTemplate template) {
    final isAdded = _service.allPrompts.any((p) => p.title == template.title);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  template.description,
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (isAdded)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Added',
                style: TextStyle(fontSize: 11, color: AppColors.success),
              ),
            )
          else
            TextButton(
              onPressed: () async {
                await _service.addFromTemplate(template);
                setState(() {});
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added "${template.title}"'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Add'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'No learning prompts yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add custom prompts or use templates',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(int priority) {
    if (priority >= 8) return AppColors.error;
    if (priority >= 5) return AppColors.warning;
    return AppColors.success;
  }

  void _handleMenuAction(String action) async {
    switch (action) {
      case 'export':
        final json = await _service.exportToJson();
        await Clipboard.setData(ClipboardData(text: json));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Exported to clipboard')),
          );
        }
        break;
      case 'import':
        _showImportDialog();
        break;
    }
  }

  void _showAddPromptDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    var selectedCategory = LearningCategory.custom;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Add Learning Prompt',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category dropdown
                DropdownButtonFormField<LearningCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  dropdownColor: AppColors.surface,
                  items: LearningCategory.values.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 16, color: c.color),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                const SizedBox(height: 16),
                // Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g., "Prefer Functional Style"',
                  ),
                ),
                const SizedBox(height: 16),
                // Content
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    hintText: 'The instruction for the AI...',
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    contentController.text.isEmpty) {
                  return;
                }
                await _service.addPrompt(
                  LearningPrompt(
                    title: titleController.text,
                    content: contentController.text,
                    category: selectedCategory,
                  ),
                );
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPromptDialog(LearningPrompt prompt) {
    final titleController = TextEditingController(text: prompt.title);
    final contentController = TextEditingController(text: prompt.content);
    var selectedCategory = prompt.category;
    var priority = prompt.priority;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Edit Learning Prompt',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category dropdown
                DropdownButtonFormField<LearningCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  dropdownColor: AppColors.surface,
                  items: LearningCategory.values.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 16, color: c.color),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                const SizedBox(height: 16),
                // Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 16),
                // Content
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(labelText: 'Content'),
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                // Priority slider
                Row(
                  children: [
                    Text(
                      'Priority: $priority',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Expanded(
                      child: Slider(
                        value: priority.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        activeColor: _getPriorityColor(priority),
                        onChanged: (v) =>
                            setDialogState(() => priority = v.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    contentController.text.isEmpty) {
                  return;
                }
                await _service.updatePrompt(
                  prompt.id,
                  prompt.copyWith(
                    title: titleController.text,
                    content: contentController.text,
                    category: selectedCategory,
                    priority: priority,
                  ),
                );
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(LearningPrompt prompt) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Delete Prompt',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "${prompt.title}"?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              await _service.deletePrompt(prompt.id);
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Import Prompts',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Paste JSON',
              hintText: 'Paste exported JSON here...',
            ),
            maxLines: 8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final count = await _service.importFromJson(controller.text);
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Imported $count prompts')),
                );
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}
