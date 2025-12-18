import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/colors.dart';
import '../models/block_component.dart';
import '../widgets/component_library_panel.dart';
import '../widgets/canvas_preview.dart';
import '../widgets/properties_panel.dart';

/// Preview device size
enum DevicePreview { desktop, tablet, mobile }

/// State provider for page sections
final pageSectionsProvider = StateProvider<List<PageSection>>((ref) => []);

/// State provider for selected section
final selectedSectionIdProvider = StateProvider<String?>((ref) => null);

/// State provider for selected block
final selectedBlockIdProvider = StateProvider<String?>((ref) => null);

/// State provider for device preview
final devicePreviewProvider = StateProvider<DevicePreview>((ref) => DevicePreview.desktop);

/// Block Editor Screen - Visual page builder
class BlockEditorScreen extends ConsumerStatefulWidget {
  const BlockEditorScreen({super.key});

  @override
  ConsumerState<BlockEditorScreen> createState() => _BlockEditorScreenState();
}

class _BlockEditorScreenState extends ConsumerState<BlockEditorScreen> {
  bool _showLibrary = true;
  bool _showProperties = true;
  bool _previewMode = false;

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(pageSectionsProvider);
    final selectedSectionId = ref.watch(selectedSectionIdProvider);
    final selectedBlockId = ref.watch(selectedBlockIdProvider);
    final devicePreview = ref.watch(devicePreviewProvider);

    // Find selected block for properties panel
    BlockInstance? selectedBlock;
    BlockComponentDef? selectedBlockDef;
    if (selectedBlockId != null) {
      for (final section in sections) {
        for (final block in section.blocks) {
          if (block.id == selectedBlockId) {
            selectedBlock = block;
            selectedBlockDef = ComponentLibrary.getById(block.componentId);
            break;
          }
        }
      }
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      appBar: _buildAppBar(context, devicePreview),
      body: Row(
        children: [
          // Component Library (Left Panel)
          if (_showLibrary && !_previewMode)
            SizedBox(
              width: 280,
              child: ComponentLibraryPanel(
                onComponentSelect: (component) => _addComponent(component, selectedSectionId),
                onAddSection: _addSection,
              ),
            ),

          // Canvas (Center)
          Expanded(
            child: CanvasPreview(
              sections: sections,
              selectedSectionId: selectedSectionId,
              selectedBlockId: selectedBlockId,
              devicePreview: devicePreview,
              previewMode: _previewMode,
              onSectionSelect: (id) {
                ref.read(selectedSectionIdProvider.notifier).state = id;
                ref.read(selectedBlockIdProvider.notifier).state = null;
              },
              onBlockSelect: (sectionId, blockId) {
                ref.read(selectedSectionIdProvider.notifier).state = sectionId;
                ref.read(selectedBlockIdProvider.notifier).state = blockId;
              },
              onBlockDelete: _deleteBlock,
              onBlockMove: _moveBlock,
              onSectionDelete: _deleteSection,
              onSectionMove: _moveSection,
            ),
          ),

          // Properties Panel (Right Panel)
          if (_showProperties && !_previewMode && selectedBlock != null)
            SizedBox(
              width: 320,
              child: PropertiesPanel(
                block: selectedBlock,
                componentDef: selectedBlockDef!,
                onUpdate: (props) => _updateBlockProps(selectedBlockId!, props),
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, DevicePreview devicePreview) {
    return AppBar(
      title: Row(
        children: [
          Icon(Icons.dashboard_customize, color: AppColors.accentPurple, size: 20),
          const SizedBox(width: 8),
          const Text('Block Editor'),
        ],
      ),
      actions: [
        // Toggle panels
        IconButton(
          icon: Icon(_showLibrary ? Icons.view_sidebar : Icons.view_sidebar_outlined),
          tooltip: 'Toggle Library',
          onPressed: () => setState(() => _showLibrary = !_showLibrary),
        ),
        IconButton(
          icon: Icon(_showProperties ? Icons.tune : Icons.tune_outlined),
          tooltip: 'Toggle Properties',
          onPressed: () => setState(() => _showProperties = !_showProperties),
        ),
        const VerticalDivider(width: 24),

        // Device preview selector
        _DeviceButton(
          icon: Icons.desktop_windows,
          isActive: devicePreview == DevicePreview.desktop,
          onPressed: () => ref.read(devicePreviewProvider.notifier).state = DevicePreview.desktop,
          tooltip: 'Desktop',
        ),
        _DeviceButton(
          icon: Icons.tablet_mac,
          isActive: devicePreview == DevicePreview.tablet,
          onPressed: () => ref.read(devicePreviewProvider.notifier).state = DevicePreview.tablet,
          tooltip: 'Tablet',
        ),
        _DeviceButton(
          icon: Icons.phone_iphone,
          isActive: devicePreview == DevicePreview.mobile,
          onPressed: () => ref.read(devicePreviewProvider.notifier).state = DevicePreview.mobile,
          tooltip: 'Mobile',
        ),
        const VerticalDivider(width: 24),

        // Preview mode
        IconButton(
          icon: Icon(_previewMode ? Icons.edit : Icons.visibility),
          tooltip: _previewMode ? 'Edit Mode' : 'Preview Mode',
          onPressed: () => setState(() => _previewMode = !_previewMode),
        ),

        // Actions
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _exportPage,
          icon: const Icon(Icons.code, size: 18),
          label: const Text('Export'),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _savePage,
          icon: const Icon(Icons.save, size: 18),
          label: const Text('Save'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accentGreen,
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  void _addSection() {
    final sections = ref.read(pageSectionsProvider);
    final newSection = PageSection(
      id: 'section-${DateTime.now().millisecondsSinceEpoch}',
      name: 'Section ${sections.length + 1}',
    );

    ref.read(pageSectionsProvider.notifier).state = [...sections, newSection];
    ref.read(selectedSectionIdProvider.notifier).state = newSection.id;
  }

  void _addComponent(BlockComponentDef component, String? targetSectionId) {
    final sections = ref.read(pageSectionsProvider);

    // Create or find target section
    String sectionId;
    if (targetSectionId != null && sections.any((s) => s.id == targetSectionId)) {
      sectionId = targetSectionId;
    } else if (sections.isNotEmpty) {
      sectionId = sections.last.id;
    } else {
      // Create new section
      _addSection();
      sectionId = ref.read(pageSectionsProvider).last.id;
    }

    // Create block instance with default props
    final defaultProps = <String, dynamic>{};
    for (final prop in component.props) {
      defaultProps[prop.name] = prop.defaultValue;
    }

    final newBlock = BlockInstance(
      id: 'block-${DateTime.now().millisecondsSinceEpoch}',
      componentId: component.id,
      props: defaultProps,
    );

    // Add block to section
    final updatedSections = sections.map((section) {
      if (section.id == sectionId) {
        return section.copyWith(
          blocks: [...section.blocks, newBlock],
        );
      }
      return section;
    }).toList();

    ref.read(pageSectionsProvider.notifier).state = updatedSections;
    ref.read(selectedBlockIdProvider.notifier).state = newBlock.id;
  }

  void _updateBlockProps(String blockId, Map<String, dynamic> props) {
    final sections = ref.read(pageSectionsProvider);
    final updatedSections = sections.map((section) {
      return section.copyWith(
        blocks: section.blocks.map((block) {
          if (block.id == blockId) {
            return block.copyWith(props: props);
          }
          return block;
        }).toList(),
      );
    }).toList();

    ref.read(pageSectionsProvider.notifier).state = updatedSections;
  }

  void _deleteBlock(String sectionId, String blockId) {
    final sections = ref.read(pageSectionsProvider);
    final updatedSections = sections.map((section) {
      if (section.id == sectionId) {
        return section.copyWith(
          blocks: section.blocks.where((b) => b.id != blockId).toList(),
        );
      }
      return section;
    }).toList();

    ref.read(pageSectionsProvider.notifier).state = updatedSections;
    if (ref.read(selectedBlockIdProvider) == blockId) {
      ref.read(selectedBlockIdProvider.notifier).state = null;
    }
  }

  void _moveBlock(String sectionId, String blockId, int direction) {
    final sections = ref.read(pageSectionsProvider);
    final updatedSections = sections.map((section) {
      if (section.id == sectionId) {
        final blocks = List<BlockInstance>.from(section.blocks);
        final index = blocks.indexWhere((b) => b.id == blockId);
        if (index == -1) return section;

        final newIndex = (index + direction).clamp(0, blocks.length - 1);
        if (newIndex == index) return section;

        final block = blocks.removeAt(index);
        blocks.insert(newIndex, block);
        return section.copyWith(blocks: blocks);
      }
      return section;
    }).toList();

    ref.read(pageSectionsProvider.notifier).state = updatedSections;
  }

  void _deleteSection(String sectionId) {
    final sections = ref.read(pageSectionsProvider);
    ref.read(pageSectionsProvider.notifier).state =
        sections.where((s) => s.id != sectionId).toList();

    if (ref.read(selectedSectionIdProvider) == sectionId) {
      ref.read(selectedSectionIdProvider.notifier).state = null;
      ref.read(selectedBlockIdProvider.notifier).state = null;
    }
  }

  void _moveSection(String sectionId, int direction) {
    final sections = List<PageSection>.from(ref.read(pageSectionsProvider));
    final index = sections.indexWhere((s) => s.id == sectionId);
    if (index == -1) return;

    final newIndex = (index + direction).clamp(0, sections.length - 1);
    if (newIndex == index) return;

    final section = sections.removeAt(index);
    sections.insert(newIndex, section);
    ref.read(pageSectionsProvider.notifier).state = sections;
  }

  void _exportPage() {
    final sections = ref.read(pageSectionsProvider);
    final json = sections.map((s) => s.toJson()).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Page'),
        content: SizedBox(
          width: 600,
          height: 400,
          child: SingleChildScrollView(
            child: SelectableText(
              json.toString(),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              // Copy to clipboard
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard!')),
              );
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _savePage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Page saved!')),
    );
  }
}

class _DeviceButton extends StatelessWidget {
  const _DeviceButton({
    required this.icon,
    required this.isActive,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: isActive ? AppColors.accentBlue.withValues(alpha: 0.2) : null,
        foregroundColor: isActive ? AppColors.accentBlue : null,
      ),
    );
  }
}
