import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../models/block_component.dart';

/// Left panel - Component library with categories
class ComponentLibraryPanel extends StatefulWidget {
  const ComponentLibraryPanel({
    super.key,
    required this.onComponentSelect,
    required this.onAddSection,
  });

  final void Function(BlockComponentDef component) onComponentSelect;
  final VoidCallback onAddSection;

  @override
  State<ComponentLibraryPanel> createState() => _ComponentLibraryPanelState();
}

class _ComponentLibraryPanelState extends State<ComponentLibraryPanel> {
  final Set<BlockCategory> _expandedCategories = {BlockCategory.atoms};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredComponents = _searchQuery.isEmpty
        ? ComponentLibrary.components
        : ComponentLibrary.components.where((c) =>
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.description?.toLowerCase().contains(_searchQuery.toLowerCase()) == true
          ).toList();

    // Group by category
    final grouped = <BlockCategory, List<BlockComponentDef>>{};
    for (final component in filteredComponents) {
      grouped.putIfAbsent(component.category, () => []).add(component);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          right: BorderSide(color: AppColors.borderThemed(context)),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderThemed(context)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.widgets, size: 18, color: AppColors.accentPurple),
                    const SizedBox(width: 8),
                    Text(
                      'Components',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${ComponentLibrary.components.length} available',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMutedThemed(context),
                  ),
                ),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search components...',
                prefixIcon: const Icon(Icons.search, size: 18),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.borderThemed(context)),
                ),
              ),
            ),
          ),

          // Categories
          Expanded(
            child: ListView(
              children: BlockCategory.values.map((category) {
                final components = grouped[category] ?? [];
                if (components.isEmpty) return const SizedBox.shrink();

                final isExpanded = _expandedCategories.contains(category);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Category header
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedCategories.remove(category);
                          } else {
                            _expandedCategories.add(category);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.borderThemed(context).withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: category.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(category.icon, size: 16, color: AppColors.textSecondaryThemed(context)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimaryThemed(context),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundThemed(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${components.length}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMutedThemed(context),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isExpanded ? Icons.expand_less : Icons.expand_more,
                              size: 18,
                              color: AppColors.textMutedThemed(context),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Components grid
                    if (isExpanded)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: components.map((component) {
                            return _ComponentCard(
                              component: component,
                              onTap: () => widget.onComponentSelect(component),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),

          // Add Section button
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.borderThemed(context)),
              ),
            ),
            child: OutlinedButton.icon(
              onPressed: widget.onAddSection,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Section'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  const _ComponentCard({
    required this.component,
    required this.onTap,
  });

  final BlockComponentDef component;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: component.description ?? component.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 80,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.backgroundThemed(context),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.borderThemed(context),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                component.icon,
                size: 20,
                color: component.category.color,
              ),
              const SizedBox(height: 4),
              Text(
                component.name,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondaryThemed(context),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
