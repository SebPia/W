import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../models/block_component.dart';

/// Right panel - Properties editor for selected block
class PropertiesPanel extends StatefulWidget {
  const PropertiesPanel({
    super.key,
    required this.block,
    required this.componentDef,
    required this.onUpdate,
  });

  final BlockInstance block;
  final BlockComponentDef componentDef;
  final void Function(Map<String, dynamic> props) onUpdate;

  @override
  State<PropertiesPanel> createState() => _PropertiesPanelState();
}

class _PropertiesPanelState extends State<PropertiesPanel> {
  late Map<String, dynamic> _props;

  @override
  void initState() {
    super.initState();
    _props = Map.from(widget.block.props);
  }

  @override
  void didUpdateWidget(PropertiesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block.id != widget.block.id) {
      _props = Map.from(widget.block.props);
    }
  }

  void _updateProp(String name, dynamic value) {
    setState(() {
      _props[name] = value;
    });
    widget.onUpdate(_props);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          left: BorderSide(color: AppColors.borderThemed(context)),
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
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: widget.componentDef.category.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    widget.componentDef.icon,
                    size: 16,
                    color: widget.componentDef.category.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.componentDef.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryThemed(context),
                        ),
                      ),
                      Text(
                        widget.componentDef.category.label,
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
          ),

          // Properties
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: widget.componentDef.props.map((prop) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildPropInput(context, prop),
                );
              }).toList(),
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.borderThemed(context)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Reset to defaults
                      final defaults = <String, dynamic>{};
                      for (final prop in widget.componentDef.props) {
                        defaults[prop.name] = prop.defaultValue;
                      }
                      setState(() => _props = defaults);
                      widget.onUpdate(defaults);
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => widget.onUpdate(_props),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropInput(BuildContext context, PropDefinition prop) {
    final value = _props[prop.name] ?? prop.defaultValue;
    final label = prop.label ?? prop.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryThemed(context),
              ),
            ),
            if (prop.required)
              Text(
                ' *',
                style: TextStyle(color: AppColors.error, fontSize: 12),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _buildInputWidget(context, prop, value),
      ],
    );
  }

  Widget _buildInputWidget(BuildContext context, PropDefinition prop, dynamic value) {
    switch (prop.type) {
      case PropType.text:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          onChanged: (v) => _updateProp(prop.name, v),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

      case PropType.textarea:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          onChanged: (v) => _updateProp(prop.name, v),
          maxLines: 4,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

      case PropType.number:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          onChanged: (v) => _updateProp(prop.name, int.tryParse(v) ?? 0),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

      case PropType.select:
        return DropdownButtonFormField<String>(
          value: value?.toString(),
          items: prop.options?.entries.map((e) {
            return DropdownMenuItem(value: e.key, child: Text(e.value));
          }).toList(),
          onChanged: (v) => _updateProp(prop.name, v),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

      case PropType.checkbox:
        return Row(
          children: [
            Switch(
              value: value == true,
              onChanged: (v) => _updateProp(prop.name, v),
            ),
            Text(
              value == true ? 'Enabled' : 'Disabled',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryThemed(context),
              ),
            ),
          ],
        );

      case PropType.color:
        return Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _parseColor(value?.toString()),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderThemed(context)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: value?.toString() ?? '#000000',
                onChanged: (v) => _updateProp(prop.name, v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '#RRGGBB',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        );

      case PropType.image:
        return Column(
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.backgroundThemed(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderThemed(context)),
              ),
              child: Center(
                child: value != null && (value as String).isNotEmpty
                    ? Icon(Icons.image, color: AppColors.textMutedThemed(context))
                    : Icon(Icons.add_photo_alternate, color: AppColors.textMutedThemed(context)),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: value?.toString() ?? '',
              onChanged: (v) => _updateProp(prop.name, v),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Image URL',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );

      case PropType.json:
        return TextFormField(
          initialValue: value is List || value is Map
              ? value.toString()
              : value?.toString() ?? '[]',
          onChanged: (v) {
            try {
              // Try to parse as JSON
              _updateProp(prop.name, v);
            } catch (_) {
              // Keep as string if invalid
            }
          },
          maxLines: 4,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'JSON array or object',
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
    }
  }

  Color _parseColor(String? hex) {
    if (hex == null || !hex.startsWith('#')) return Colors.grey;
    try {
      return Color(int.parse(hex.substring(1), radix: 16) + 0xFF000000);
    } catch (_) {
      return Colors.grey;
    }
  }
}
