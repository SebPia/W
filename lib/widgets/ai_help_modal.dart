import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/colors.dart';

/// Modal dialog for asking AI for help
class AIHelpModal extends StatefulWidget {
  const AIHelpModal({super.key, this.context_, this.selectedText});

  final String? context_;
  final String? selectedText;

  static Future<void> show(
    BuildContext context, {
    String? context_,
    String? selectedText,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) =>
          AIHelpModal(context_: context_, selectedText: selectedText),
    );
  }

  @override
  State<AIHelpModal> createState() => _AIHelpModalState();
}

class _AIHelpModalState extends State<AIHelpModal> {
  late TextEditingController _questionController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(
      text: widget.selectedText ?? '',
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _askAI() async {
    if (_questionController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // Navigate to AI screen with the question
      if (mounted) {
        Navigator.pop(context);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          context.go('/ai');
          // TODO: Pass the question to AI screen via state management
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.auto_awesome, color: AppColors.categoryAiTools),
          const SizedBox(width: 8),
          const Text('Ask AI for Help'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.context_ != null) ...[
              Text(
                'Context: ${widget.context_}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _questionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Ask your question...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _isLoading ? null : _askAI,
          icon: const Icon(Icons.send),
          label: Text(_isLoading ? 'Sending...' : 'Ask AI'),
        ),
      ],
    );
  }
}
