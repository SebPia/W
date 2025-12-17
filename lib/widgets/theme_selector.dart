import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/theme/providers/theme_provider.dart';
import '../theme/theme_variants.dart';

/// Theme selector widget for settings
class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedThemeId = ref.watch(selectedThemeIdProvider);
    final availableThemes = ref.watch(availableThemesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text('Theme', style: Theme.of(context).textTheme.titleMedium),
        ),
        SizedBox(
          height: 180,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: availableThemes.map((theme) {
              final isSelected = theme.id == selectedThemeId;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _ThemeCard(
                  theme: theme,
                  isSelected: isSelected,
                  onTap: () {
                    ref
                        .read(selectedThemeIdProvider.notifier)
                        .setThemeId(theme.id);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/// Individual theme card
class _ThemeCard extends StatelessWidget {
  final ThemeMetadata theme;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? theme.primaryColor
                  : Colors.grey.withValues(alpha: 0.3),
              width: isSelected ? 3 : 1,
            ),
          ),
          child: Column(
            children: [
              // Color Preview
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Main color circle
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: theme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Color swatches
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ColorDot(color: theme.primaryColor, size: 10),
                        const SizedBox(width: 4),
                        _ColorDot(
                          color: theme.primaryColor.withValues(alpha: 0.7),
                          size: 8,
                        ),
                        const SizedBox(width: 4),
                        _ColorDot(
                          color: theme.primaryColor.withValues(alpha: 0.4),
                          size: 6,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Theme name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  theme.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              const Spacer(),
              // Selection indicator
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Icon(
                    Icons.check_circle,
                    color: theme.primaryColor,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small colored dot for color preview
class _ColorDot extends StatelessWidget {
  final Color color;
  final double size;

  const _ColorDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
    );
  }
}

/// Detailed theme info dialog
void showThemeInfoDialog(BuildContext context, ThemeMetadata theme) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(theme.name),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (theme.description != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Description:'),
                  const SizedBox(height: 4),
                  Text(
                    theme.description!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            const Text('Author:'),
            const SizedBox(height: 4),
            Text(theme.author, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            const Text('Mode:'),
            const SizedBox(height: 4),
            Text(
              theme.isDark ? 'Dark' : 'Light',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            const Text('Primary Color:'),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
