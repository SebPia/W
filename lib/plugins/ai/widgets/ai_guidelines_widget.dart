import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../services/ai_feedback_service.dart';

/// Widget for managing AI learning guidelines
class AIGuidelinesWidget extends StatefulWidget {
  const AIGuidelinesWidget({super.key});

  @override
  State<AIGuidelinesWidget> createState() => _AIGuidelinesWidgetState();
}

class _AIGuidelinesWidgetState extends State<AIGuidelinesWidget> {
  final _guidelineController = TextEditingController();
  final _styleController = TextEditingController();
  final _avoidController = TextEditingController();

  List<String> _guidelines = [];
  String? _preferredStyle;
  List<String> _avoidPatterns = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _guidelineController.dispose();
    _styleController.dispose();
    _avoidController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final service = AIFeedbackService.instance;
    await service.initialize();

    final context = service.learningContext;
    setState(() {
      _guidelines = List.from(context.guidelines);
      _preferredStyle = context.preferredStyle;
      _avoidPatterns = List.from(context.avoidPatterns);
      _styleController.text = _preferredStyle ?? '';
      _isLoading = false;
    });
  }

  Future<void> _addGuideline() async {
    final text = _guidelineController.text.trim();
    if (text.isEmpty) return;

    final service = AIFeedbackService.instance;
    await service.addGuideline(text);

    setState(() {
      _guidelines.add(text);
      _guidelineController.clear();
    });
  }

  Future<void> _removeGuideline(int index) async {
    final service = AIFeedbackService.instance;
    await service.removeGuideline(index);

    setState(() {
      _guidelines.removeAt(index);
    });
  }

  Future<void> _updateStyle() async {
    final style = _styleController.text.trim();
    final service = AIFeedbackService.instance;
    await service.setPreferredStyle(style.isEmpty ? null : style);

    setState(() {
      _preferredStyle = style.isEmpty ? null : style;
    });
  }

  Future<void> _addAvoidPattern() async {
    final text = _avoidController.text.trim();
    if (text.isEmpty) return;

    final service = AIFeedbackService.instance;
    await service.addAvoidPattern(text);

    setState(() {
      _avoidPatterns.add(text);
      _avoidController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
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
                      'AI Learning',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Teach AI your preferences and style',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Preferred Style Section
          _SectionCard(
            title: 'Preferred Style',
            icon: Icons.style_rounded,
            iconColor: AppColors.accentPurple,
            description: 'How should AI respond to you?',
            child: Column(
              children: [
                TextField(
                  controller: _styleController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Be concise and direct. Use bullet points. Include code examples.',
                    hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _updateStyle,
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('Save Style'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Guidelines Section
          _SectionCard(
            title: 'Custom Guidelines',
            icon: Icons.rule_rounded,
            iconColor: AppColors.accentBlue,
            description: 'Specific rules for AI to follow',
            child: Column(
              children: [
                // Add guideline input
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _guidelineController,
                        decoration: InputDecoration(
                          hintText: 'e.g., Always explain your reasoning',
                          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                          isDense: true,
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                        onSubmitted: (_) => _addGuideline(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _addGuideline,
                      icon: const Icon(Icons.add_circle),
                      color: AppColors.accentBlue,
                      tooltip: 'Add guideline',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Guidelines list
                if (_guidelines.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'No guidelines yet. Add some to customize AI behavior.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(_guidelines.length, (index) {
                    return _GuidelineItem(
                      text: _guidelines[index],
                      onRemove: () => _removeGuideline(index),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Avoid Patterns Section
          _SectionCard(
            title: 'Things to Avoid',
            icon: Icons.block_rounded,
            iconColor: AppColors.error,
            description: 'Patterns or behaviors AI should not use',
            child: Column(
              children: [
                // Add pattern input
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _avoidController,
                        decoration: InputDecoration(
                          hintText: 'e.g., Don\'t use emojis',
                          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                          isDense: true,
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                        onSubmitted: (_) => _addAvoidPattern(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _addAvoidPattern,
                      icon: const Icon(Icons.add_circle),
                      color: AppColors.error,
                      tooltip: 'Add pattern to avoid',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Patterns list
                if (_avoidPatterns.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'No patterns to avoid yet.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _avoidPatterns.map((pattern) {
                      return Chip(
                        label: Text(pattern),
                        backgroundColor: AppColors.error.withValues(alpha: 0.1),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: AppColors.error,
                        ),
                        deleteIcon: Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.error,
                        ),
                        onDeleted: () {
                          setState(() => _avoidPatterns.remove(pattern));
                          // TODO: Save to service
                        },
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Favorites Preview
          _SectionCard(
            title: 'Perfect Examples',
            icon: Icons.star_rounded,
            iconColor: AppColors.accentOrange,
            description: 'Highly-rated responses AI learns from',
            child: FutureBuilder<List<dynamic>>(
              future: _loadFavorites(),
              builder: (context, snapshot) {
                final favorites = snapshot.data ?? [];
                if (favorites.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.star_outline,
                            size: 32,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No favorite responses yet',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Star excellent AI responses to teach AI your preferences',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Text(
                      '${favorites.length} perfect examples saved',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'AI will use these as context for better responses',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<List<dynamic>> _loadFavorites() async {
    final service = AIFeedbackService.instance;
    await service.initialize();
    return service.favorites;
  }
}

/// Section card wrapper
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.description,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Guideline item with remove button
class _GuidelineItem extends StatelessWidget {
  const _GuidelineItem({
    required this.text,
    required this.onRemove,
  });

  final String text;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close,
              size: 16,
              color: AppColors.textMuted,
            ),
            visualDensity: VisualDensity.compact,
            tooltip: 'Remove',
          ),
        ],
      ),
    );
  }
}
