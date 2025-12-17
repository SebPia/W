import 'package:flutter/material.dart';
import '../widgets/ai_help_modal.dart';
import '../theme/colors.dart';

/// Wraps any widget with right-click context menu for AI help
class AskAIContextMenu extends StatelessWidget {
  const AskAIContextMenu({
    super.key,
    required this.child,
    this.contextDescription,
    this.onShowMenu,
  });

  final Widget child;
  final String? contextDescription;
  final VoidCallback? onShowMenu;

  void _showContextMenu(BuildContext context, TapDownDetails details) {
    onShowMenu?.call();

    final renderBox = context.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(details.localPosition);

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: [
        PopupMenuItem(
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: AppColors.categoryAiTools,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text('Ask AI for Help'),
            ],
          ),
          onTap: () => AIHelpModal.show(context, context_: contextDescription),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onSecondaryTapDown: (details) => _showContextMenu(context, details),
      child: child,
    );
  }
}

/// Extension to easily add AI help to any widget
extension AskAIExtension on Widget {
  Widget withAIHelp({String? contextDescription}) {
    return AskAIContextMenu(
      contextDescription: contextDescription,
      child: this,
    );
  }
}
