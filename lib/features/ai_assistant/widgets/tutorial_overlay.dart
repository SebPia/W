import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ai_assistant_provider.dart';
import 'widgets/ai_overlay.dart';
import 'services/tutorial_manager.dart';
import 'models/app_context.dart';

/// Floating tutorial overlay
class TutorialOverlay extends ConsumerWidget {
  const TutorialOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiAssistantProvider);

    if (!aiState.isTutorialActive || aiState.currentTutorialStep == null) {
      return const SizedBox.shrink();
    }

    final step = aiState.currentTutorialStep!;
    final manager = TutorialManager.instance;

    return Positioned(
      bottom: 80,
      left: 20,
      right: 20,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.shade700, Colors.deepPurple.shade800],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Krok ${manager.currentStepIndex + 1}/${manager.totalSteps}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      ref.read(aiAssistantProvider.notifier).cancelTutorial();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                step.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                step.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              // Navigation buttons
              Row(
                children: [
                  if (manager.currentStepIndex > 0)
                    OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(aiAssistantProvider.notifier)
                            .previousTutorialStep();
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      label: const Text('Poprzedni',
                          style: TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white),
                      ),
                    ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      step.onComplete?.call();
                      ref.read(aiAssistantProvider.notifier).nextTutorialStep();
                    },
                    icon: Icon(
                      manager.currentStepIndex == manager.totalSteps - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      manager.currentStepIndex == manager.totalSteps - 1
                          ? 'Zakończ'
                          : 'Następny',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.purple,
                    ),
                  ),
                ],
              ),

              // Progress bar
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (manager.currentStepIndex + 1) / manager.totalSteps,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick help button
class QuickHelpButton extends ConsumerWidget {
  const QuickHelpButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.help_outline),
      tooltip: 'AI Pomoc (Ctrl+/)',
      onPressed: () {
        _showHelpDialog(context, ref);
      },
    );
  }

  void _showHelpDialog(BuildContext context, WidgetRef ref) {
    final aiState = ref.read(aiAssistantProvider);
    final currentScreen = aiState.currentContext?.currentScreen ?? 'Dashboard';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.purple, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    'Pomoc: $currentScreen',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Current suggestions
              if (aiState.suggestions.isNotEmpty) ...[
                const Text(
                  'Sugestie dla Ciebie:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...aiState.suggestions.take(3).map((suggestion) {
                  return ListTile(
                    leading: Icon(suggestion.icon, color: suggestion.color),
                    title: Text(suggestion.title),
                    subtitle: Text(suggestion.description),
                    dense: true,
                  );
                }),
                const SizedBox(height: 20),
              ],

              // Quick actions
              const Text(
                'Szybkie akcje:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickActionChip(
                    label: 'Tutorial: Pierwszy projekt',
                    icon: Icons.school,
                    onPressed: () {
                      Navigator.pop(context);
                      ref
                          .read(aiAssistantProvider.notifier)
                          .startTutorial('first-project');
                    },
                  ),
                  _QuickActionChip(
                    label: 'Tutorial: Docker',
                    icon: Icons.dns,
                    onPressed: () {
                      Navigator.pop(context);
                      ref
                          .read(aiAssistantProvider.notifier)
                          .startTutorial('docker-basics');
                    },
                  ),
                  _QuickActionChip(
                    label: 'Tutorial: Terminal',
                    icon: Icons.terminal,
                    onPressed: () {
                      Navigator.pop(context);
                      ref
                          .read(aiAssistantProvider.notifier)
                          .startTutorial('terminal-basics');
                    },
                  ),
                  _QuickActionChip(
                    label: 'Tutorial: AI Asystent',
                    icon: Icons.psychology,
                    onPressed: () {
                      Navigator.pop(context);
                      ref
                          .read(aiAssistantProvider.notifier)
                          .startTutorial('ai-assistant');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Close button
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Zamknij'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _QuickActionChip({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}
