import 'package:flutter/material.dart';

/// Category for block components
enum BlockCategory {
  atoms('Atoms', Icons.circle, Color(0xFF22C55E)),
  molecules('Molecules', Icons.blur_circular, Color(0xFF3B82F6)),
  organisms('Organisms', Icons.grid_3x3, Color(0xFFA855F7)),
  layout('Layout', Icons.view_quilt, Color(0xFFF59E0B));

  const BlockCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

/// Property type for component configuration
enum PropType {
  text,
  textarea,
  number,
  select,
  checkbox,
  color,
  image,
  json,
}

/// Property definition for a component
class PropDefinition {
  const PropDefinition({
    required this.name,
    required this.type,
    required this.defaultValue,
    this.options,
    this.label,
    this.required = false,
  });

  final String name;
  final PropType type;
  final dynamic defaultValue;
  final Map<String, String>? options;
  final String? label;
  final bool required;
}

/// Definition of a block component
class BlockComponentDef {
  const BlockComponentDef({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.props,
    this.description,
  });

  final String id;
  final String name;
  final BlockCategory category;
  final IconData icon;
  final List<PropDefinition> props;
  final String? description;
}

/// Instance of a component with actual values
class BlockInstance {
  BlockInstance({
    required this.id,
    required this.componentId,
    Map<String, dynamic>? props,
  }) : props = props ?? {};

  final String id;
  final String componentId;
  final Map<String, dynamic> props;

  BlockInstance copyWith({
    String? id,
    String? componentId,
    Map<String, dynamic>? props,
  }) {
    return BlockInstance(
      id: id ?? this.id,
      componentId: componentId ?? this.componentId,
      props: props ?? Map.from(this.props),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'componentId': componentId,
    'props': props,
  };

  factory BlockInstance.fromJson(Map<String, dynamic> json) {
    return BlockInstance(
      id: json['id'] as String,
      componentId: json['componentId'] as String,
      props: Map<String, dynamic>.from(json['props'] as Map),
    );
  }
}

/// Section containing multiple block instances
class PageSection {
  PageSection({
    required this.id,
    this.name = 'Section',
    List<BlockInstance>? blocks,
    this.columns = 1,
    this.gap = 16,
  }) : blocks = blocks ?? [];

  final String id;
  String name;
  final List<BlockInstance> blocks;
  int columns;
  double gap;

  PageSection copyWith({
    String? id,
    String? name,
    List<BlockInstance>? blocks,
    int? columns,
    double? gap,
  }) {
    return PageSection(
      id: id ?? this.id,
      name: name ?? this.name,
      blocks: blocks ?? List.from(this.blocks),
      columns: columns ?? this.columns,
      gap: gap ?? this.gap,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'blocks': blocks.map((b) => b.toJson()).toList(),
    'columns': columns,
    'gap': gap,
  };

  factory PageSection.fromJson(Map<String, dynamic> json) {
    return PageSection(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Section',
      blocks: (json['blocks'] as List?)
          ?.map((b) => BlockInstance.fromJson(b as Map<String, dynamic>))
          .toList() ?? [],
      columns: json['columns'] as int? ?? 1,
      gap: (json['gap'] as num?)?.toDouble() ?? 16,
    );
  }
}

/// Available components library
class ComponentLibrary {
  static const List<BlockComponentDef> components = [
    // ATOMS
    BlockComponentDef(
      id: 'heading',
      name: 'Heading',
      category: BlockCategory.atoms,
      icon: Icons.title,
      description: 'Section heading with customizable level',
      props: [
        PropDefinition(name: 'text', type: PropType.text, defaultValue: 'Heading', required: true),
        PropDefinition(name: 'level', type: PropType.select, defaultValue: 'h2', options: {
          'h1': 'H1 - Main Title',
          'h2': 'H2 - Section Title',
          'h3': 'H3 - Subsection',
          'h4': 'H4 - Small Title',
        }),
        PropDefinition(name: 'align', type: PropType.select, defaultValue: 'left', options: {
          'left': 'Left',
          'center': 'Center',
          'right': 'Right',
        }),
      ],
    ),
    BlockComponentDef(
      id: 'paragraph',
      name: 'Paragraph',
      category: BlockCategory.atoms,
      icon: Icons.notes,
      description: 'Text paragraph',
      props: [
        PropDefinition(name: 'text', type: PropType.textarea, defaultValue: 'Lorem ipsum dolor sit amet...'),
        PropDefinition(name: 'size', type: PropType.select, defaultValue: 'md', options: {
          'sm': 'Small',
          'md': 'Medium',
          'lg': 'Large',
        }),
      ],
    ),
    BlockComponentDef(
      id: 'button',
      name: 'Button',
      category: BlockCategory.atoms,
      icon: Icons.smart_button,
      description: 'Call-to-action button',
      props: [
        PropDefinition(name: 'label', type: PropType.text, defaultValue: 'Click me', required: true),
        PropDefinition(name: 'href', type: PropType.text, defaultValue: '/contact'),
        PropDefinition(name: 'variant', type: PropType.select, defaultValue: 'primary', options: {
          'primary': 'Primary',
          'secondary': 'Secondary',
          'outline': 'Outline',
          'ghost': 'Ghost',
        }),
        PropDefinition(name: 'size', type: PropType.select, defaultValue: 'md', options: {
          'sm': 'Small',
          'md': 'Medium',
          'lg': 'Large',
        }),
      ],
    ),
    BlockComponentDef(
      id: 'image',
      name: 'Image',
      category: BlockCategory.atoms,
      icon: Icons.image,
      description: 'Image with optional caption',
      props: [
        PropDefinition(name: 'src', type: PropType.text, defaultValue: 'https://via.placeholder.com/400x300'),
        PropDefinition(name: 'alt', type: PropType.text, defaultValue: 'Image description'),
        PropDefinition(name: 'caption', type: PropType.text, defaultValue: ''),
        PropDefinition(name: 'rounded', type: PropType.checkbox, defaultValue: true),
      ],
    ),
    BlockComponentDef(
      id: 'divider',
      name: 'Divider',
      category: BlockCategory.atoms,
      icon: Icons.horizontal_rule,
      description: 'Horizontal divider line',
      props: [
        PropDefinition(name: 'style', type: PropType.select, defaultValue: 'solid', options: {
          'solid': 'Solid',
          'dashed': 'Dashed',
          'dotted': 'Dotted',
        }),
      ],
    ),
    BlockComponentDef(
      id: 'spacer',
      name: 'Spacer',
      category: BlockCategory.atoms,
      icon: Icons.expand,
      description: 'Vertical spacing',
      props: [
        PropDefinition(name: 'height', type: PropType.number, defaultValue: 32),
      ],
    ),

    // MOLECULES
    BlockComponentDef(
      id: 'card',
      name: 'Card',
      category: BlockCategory.molecules,
      icon: Icons.crop_square,
      description: 'Content card with title and description',
      props: [
        PropDefinition(name: 'title', type: PropType.text, defaultValue: 'Card Title', required: true),
        PropDefinition(name: 'description', type: PropType.textarea, defaultValue: 'Card description goes here.'),
        PropDefinition(name: 'image', type: PropType.text, defaultValue: ''),
        PropDefinition(name: 'href', type: PropType.text, defaultValue: ''),
      ],
    ),
    BlockComponentDef(
      id: 'feature',
      name: 'Feature',
      category: BlockCategory.molecules,
      icon: Icons.star,
      description: 'Feature highlight with icon',
      props: [
        PropDefinition(name: 'title', type: PropType.text, defaultValue: 'Feature Title', required: true),
        PropDefinition(name: 'description', type: PropType.textarea, defaultValue: 'Feature description'),
        PropDefinition(name: 'icon', type: PropType.text, defaultValue: 'star'),
      ],
    ),
    BlockComponentDef(
      id: 'testimonial',
      name: 'Testimonial',
      category: BlockCategory.molecules,
      icon: Icons.format_quote,
      description: 'Customer testimonial quote',
      props: [
        PropDefinition(name: 'quote', type: PropType.textarea, defaultValue: 'Great product!', required: true),
        PropDefinition(name: 'author', type: PropType.text, defaultValue: 'John Doe'),
        PropDefinition(name: 'role', type: PropType.text, defaultValue: 'CEO, Company'),
        PropDefinition(name: 'rating', type: PropType.number, defaultValue: 5),
      ],
    ),
    BlockComponentDef(
      id: 'stat',
      name: 'Stat',
      category: BlockCategory.molecules,
      icon: Icons.trending_up,
      description: 'Statistic with animated number',
      props: [
        PropDefinition(name: 'value', type: PropType.number, defaultValue: 100, required: true),
        PropDefinition(name: 'suffix', type: PropType.text, defaultValue: '+'),
        PropDefinition(name: 'label', type: PropType.text, defaultValue: 'Happy Clients'),
      ],
    ),

    // ORGANISMS
    BlockComponentDef(
      id: 'hero',
      name: 'Hero Section',
      category: BlockCategory.organisms,
      icon: Icons.view_day,
      description: 'Full-width hero section',
      props: [
        PropDefinition(name: 'title', type: PropType.text, defaultValue: 'Welcome', required: true),
        PropDefinition(name: 'subtitle', type: PropType.text, defaultValue: 'Subtitle here'),
        PropDefinition(name: 'description', type: PropType.textarea, defaultValue: 'Hero description text.'),
        PropDefinition(name: 'ctaLabel', type: PropType.text, defaultValue: 'Get Started'),
        PropDefinition(name: 'ctaHref', type: PropType.text, defaultValue: '/contact'),
        PropDefinition(name: 'bgImage', type: PropType.text, defaultValue: ''),
      ],
    ),
    BlockComponentDef(
      id: 'feature-grid',
      name: 'Feature Grid',
      category: BlockCategory.organisms,
      icon: Icons.grid_view,
      description: 'Grid of features',
      props: [
        PropDefinition(name: 'title', type: PropType.text, defaultValue: 'Features'),
        PropDefinition(name: 'columns', type: PropType.number, defaultValue: 3),
        PropDefinition(name: 'features', type: PropType.json, defaultValue: []),
      ],
    ),
    BlockComponentDef(
      id: 'pricing',
      name: 'Pricing Card',
      category: BlockCategory.organisms,
      icon: Icons.payments,
      description: 'Pricing plan card',
      props: [
        PropDefinition(name: 'name', type: PropType.text, defaultValue: 'Basic', required: true),
        PropDefinition(name: 'price', type: PropType.text, defaultValue: '\$9', required: true),
        PropDefinition(name: 'period', type: PropType.text, defaultValue: '/month'),
        PropDefinition(name: 'features', type: PropType.json, defaultValue: ['Feature 1', 'Feature 2']),
        PropDefinition(name: 'highlighted', type: PropType.checkbox, defaultValue: false),
      ],
    ),

    // LAYOUT
    BlockComponentDef(
      id: 'container',
      name: 'Container',
      category: BlockCategory.layout,
      icon: Icons.crop_free,
      description: 'Content container with max-width',
      props: [
        PropDefinition(name: 'maxWidth', type: PropType.select, defaultValue: 'lg', options: {
          'sm': 'Small (640px)',
          'md': 'Medium (768px)',
          'lg': 'Large (1024px)',
          'xl': 'Extra Large (1280px)',
          'full': 'Full Width',
        }),
        PropDefinition(name: 'padding', type: PropType.number, defaultValue: 24),
      ],
    ),
    BlockComponentDef(
      id: 'columns',
      name: 'Columns',
      category: BlockCategory.layout,
      icon: Icons.view_column,
      description: 'Multi-column layout',
      props: [
        PropDefinition(name: 'columns', type: PropType.number, defaultValue: 2),
        PropDefinition(name: 'gap', type: PropType.number, defaultValue: 16),
      ],
    ),
  ];

  static BlockComponentDef? getById(String id) {
    try {
      return components.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<BlockComponentDef> getByCategory(BlockCategory category) {
    return components.where((c) => c.category == category).toList();
  }
}
