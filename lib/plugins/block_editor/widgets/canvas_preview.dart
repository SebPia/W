import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../models/block_component.dart';
import '../screens/block_editor_screen.dart';

/// Center panel - Canvas preview with sections and blocks
class CanvasPreview extends StatelessWidget {
  const CanvasPreview({
    super.key,
    required this.sections,
    required this.selectedSectionId,
    required this.selectedBlockId,
    required this.devicePreview,
    required this.previewMode,
    required this.onSectionSelect,
    required this.onBlockSelect,
    required this.onBlockDelete,
    required this.onBlockMove,
    required this.onSectionDelete,
    required this.onSectionMove,
  });

  final List<PageSection> sections;
  final String? selectedSectionId;
  final String? selectedBlockId;
  final DevicePreview devicePreview;
  final bool previewMode;
  final void Function(String sectionId) onSectionSelect;
  final void Function(String sectionId, String blockId) onBlockSelect;
  final void Function(String sectionId, String blockId) onBlockDelete;
  final void Function(String sectionId, String blockId, int direction) onBlockMove;
  final void Function(String sectionId) onSectionDelete;
  final void Function(String sectionId, int direction) onSectionMove;

  double get _canvasWidth {
    switch (devicePreview) {
      case DevicePreview.mobile:
        return 375;
      case DevicePreview.tablet:
        return 768;
      case DevicePreview.desktop:
        return double.infinity;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundThemed(context).withValues(alpha: 0.5),
      child: Column(
        children: [
          // Toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceThemed(context),
              border: Border(
                bottom: BorderSide(color: AppColors.borderThemed(context)),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.layers, size: 16, color: AppColors.textMutedThemed(context)),
                const SizedBox(width: 8),
                Text(
                  '${sections.length} section${sections.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryThemed(context),
                  ),
                ),
                const Spacer(),
                Text(
                  devicePreview.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMutedThemed(context),
                  ),
                ),
              ],
            ),
          ),

          // Canvas
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Container(
                  width: _canvasWidth == double.infinity ? null : _canvasWidth,
                  constraints: BoxConstraints(
                    maxWidth: _canvasWidth == double.infinity ? 1200 : _canvasWidth,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceThemed(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderThemed(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: sections.isEmpty
                        ? _buildEmptyState(context)
                        : _buildSections(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 64,
            color: AppColors.textMutedThemed(context),
          ),
          const SizedBox(height: 16),
          Text(
            'Empty Page',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a section to start building your page',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMutedThemed(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSections(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections.asMap().entries.map((entry) {
        final index = entry.key;
        final section = entry.value;
        final isSelected = section.id == selectedSectionId;

        return _SectionWidget(
          section: section,
          index: index,
          isSelected: isSelected,
          selectedBlockId: selectedBlockId,
          previewMode: previewMode,
          isFirst: index == 0,
          isLast: index == sections.length - 1,
          onSelect: () => onSectionSelect(section.id),
          onBlockSelect: (blockId) => onBlockSelect(section.id, blockId),
          onBlockDelete: (blockId) => onBlockDelete(section.id, blockId),
          onBlockMove: (blockId, dir) => onBlockMove(section.id, blockId, dir),
          onDelete: () => onSectionDelete(section.id),
          onMoveUp: () => onSectionMove(section.id, -1),
          onMoveDown: () => onSectionMove(section.id, 1),
        );
      }).toList(),
    );
  }
}

class _SectionWidget extends StatelessWidget {
  const _SectionWidget({
    required this.section,
    required this.index,
    required this.isSelected,
    required this.selectedBlockId,
    required this.previewMode,
    required this.isFirst,
    required this.isLast,
    required this.onSelect,
    required this.onBlockSelect,
    required this.onBlockDelete,
    required this.onBlockMove,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final PageSection section;
  final int index;
  final bool isSelected;
  final String? selectedBlockId;
  final bool previewMode;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onSelect;
  final void Function(String blockId) onBlockSelect;
  final void Function(String blockId) onBlockDelete;
  final void Function(String blockId, int direction) onBlockMove;
  final VoidCallback onDelete;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: previewMode ? null : onSelect,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected && !previewMode
                ? AppColors.accentBlue
                : AppColors.borderThemed(context),
            width: isSelected && !previewMode ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section header
            if (!previewMode)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentBlue.withValues(alpha: 0.1)
                      : AppColors.backgroundThemed(context),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.drag_indicator,
                      size: 16,
                      color: AppColors.textMutedThemed(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        section.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondaryThemed(context),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_upward, size: 16),
                      onPressed: isFirst ? null : onMoveUp,
                      tooltip: 'Move up',
                      iconSize: 16,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_downward, size: 16),
                      onPressed: isLast ? null : onMoveDown,
                      tooltip: 'Move down',
                      iconSize: 16,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 16),
                      onPressed: onDelete,
                      tooltip: 'Delete section',
                      iconSize: 16,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      color: AppColors.error,
                    ),
                  ],
                ),
              ),

            // Blocks
            Container(
              padding: EdgeInsets.all(section.gap),
              child: section.blocks.isEmpty
                  ? _buildEmptySection(context)
                  : Wrap(
                      spacing: section.gap,
                      runSpacing: section.gap,
                      children: section.blocks.asMap().entries.map((entry) {
                        final blockIndex = entry.key;
                        final block = entry.value;
                        final componentDef = ComponentLibrary.getById(block.componentId);

                        return _BlockWidget(
                          block: block,
                          componentDef: componentDef,
                          isSelected: block.id == selectedBlockId,
                          previewMode: previewMode,
                          isFirst: blockIndex == 0,
                          isLast: blockIndex == section.blocks.length - 1,
                          onSelect: () => onBlockSelect(block.id),
                          onDelete: () => onBlockDelete(block.id),
                          onMoveUp: () => onBlockMove(block.id, -1),
                          onMoveDown: () => onBlockMove(block.id, 1),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          'Drop components here',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textMutedThemed(context),
          ),
        ),
      ),
    );
  }
}

class _BlockWidget extends StatelessWidget {
  const _BlockWidget({
    required this.block,
    required this.componentDef,
    required this.isSelected,
    required this.previewMode,
    required this.isFirst,
    required this.isLast,
    required this.onSelect,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final BlockInstance block;
  final BlockComponentDef? componentDef;
  final bool isSelected;
  final bool previewMode;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onSelect;
  final VoidCallback onDelete;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    if (componentDef == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('Unknown component: ${block.componentId}'),
      );
    }

    return GestureDetector(
      onTap: previewMode ? null : onSelect,
      child: Container(
        constraints: const BoxConstraints(minWidth: 100),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected && !previewMode
                ? AppColors.accentGreen
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            // Block preview
            _buildBlockPreview(context),

            // Controls overlay
            if (!previewMode && isSelected)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceThemed(context),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_upward, size: 14),
                        onPressed: isFirst ? null : onMoveUp,
                        iconSize: 14,
                        constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_downward, size: 14),
                        onPressed: isLast ? null : onMoveDown,
                        iconSize: 14,
                        constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 14),
                        onPressed: onDelete,
                        iconSize: 14,
                        constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                        color: AppColors.error,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockPreview(BuildContext context) {
    // Simplified preview based on component type
    final props = block.props;

    switch (componentDef!.id) {
      case 'heading':
        final level = props['level'] ?? 'h2';
        final fontSize = level == 'h1' ? 28.0 : level == 'h2' ? 24.0 : level == 'h3' ? 20.0 : 16.0;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            props['text'] ?? 'Heading',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryThemed(context),
            ),
            textAlign: TextAlign.values.firstWhere(
              (a) => a.name == (props['align'] ?? 'left'),
              orElse: () => TextAlign.left,
            ),
          ),
        );

      case 'paragraph':
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            props['text'] ?? 'Paragraph text...',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
        );

      case 'button':
        return Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () {},
            child: Text(props['label'] ?? 'Button'),
          ),
        );

      case 'image':
        return Container(
          height: 150,
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.backgroundThemed(context),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.image, size: 32, color: AppColors.textMutedThemed(context)),
                const SizedBox(height: 8),
                Text(
                  props['alt'] ?? 'Image',
                  style: TextStyle(fontSize: 12, color: AppColors.textMutedThemed(context)),
                ),
              ],
            ),
          ),
        );

      case 'divider':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Divider(color: AppColors.borderThemed(context)),
        );

      case 'spacer':
        return SizedBox(height: (props['height'] as num?)?.toDouble() ?? 32);

      case 'card':
        return Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  props['title'] ?? 'Card Title',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(props['description'] ?? 'Card description'),
              ],
            ),
          ),
        );

      default:
        // Generic preview
        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                componentDef!.icon,
                size: 20,
                color: componentDef!.category.color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      componentDef!.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    Text(
                      block.componentId,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMutedThemed(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}
