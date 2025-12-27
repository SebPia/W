import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/colors.dart';
import '../../providers/floating_window_providers.dart';
import 'ai_companion_service.dart';
import 'blooming_icon.dart';
import 'logs_panel.dart';

/// Floating AI Companion bubble that stays in the corner
/// and expands when clicked to show suggestions and chat
class AICompanionBubble extends ConsumerStatefulWidget {
  const AICompanionBubble({super.key});

  @override
  ConsumerState<AICompanionBubble> createState() => _AICompanionBubbleState();
}

class _AICompanionBubbleState extends ConsumerState<AICompanionBubble>
    with TickerProviderStateMixin {
  bool _hasNotification = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late TabController _tabController;

  final _chatController = TextEditingController();
  final _chatScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _tabController = TabController(length: 2, vsync: this);

    // Listen for notifications from AI companion service
    AICompanionService.instance.notificationStream.listen((notification) {
      final isExpanded = ref.read(aiCompanionExpandedProvider);
      if (mounted && !isExpanded) {
        setState(() => _hasNotification = true);
        _pulseController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tabController.dispose();
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    final current = ref.read(aiCompanionExpandedProvider);
    ref.read(aiCompanionExpandedProvider.notifier).state = !current;

    if (!current) {
      // Expanding
      setState(() {
        _hasNotification = false;
        _pulseController.stop();
        _pulseController.reset();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final companion = ref.watch(aiCompanionProvider);
    final isExpanded = ref.watch(aiCompanionExpandedProvider);
    final isVisible = ref.watch(aiCompanionVisibleProvider);

    if (!isVisible) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Expanded panel
        if (isExpanded) _buildExpandedPanel(companion),

        const SizedBox(height: 8),

        // Floating bubble
        _buildBubble(isExpanded),
      ],
    );
  }

  Widget _buildBubble(bool isExpanded) {
    return GestureDetector(
      onTap: _toggleExpanded,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _hasNotification ? _pulseAnimation.value : 1.0,
            child: child,
          );
        },
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: _hasNotification
                ? LinearGradient(
                    colors: [AppColors.accentPink, AppColors.accentPurple],
                  )
                : AppColors.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (_hasNotification
                        ? AppColors.accentPink
                        : AppColors.accentBlue)
                    .withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Main icon - Blooming flower or close icon
              Center(
                child: isExpanded
                    ? Icon(
                        Icons.close,
                        color: AppColors.onGradient(context),
                        size: 24,
                      )
                    : const BloomingIcon(
                        size: 28,
                        animated: true,
                        color: Colors.white,
                      ),
              ),
              // Notification dot
              if (_hasNotification && !isExpanded)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.badgeBorder(context), width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedPanel(AICompanionState companion) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: 380,
      height: 520,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with tabs
          _buildHeader(),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Chat tab
                Column(
                  children: [
                    Expanded(
                      child: companion.hasSuggestion
                          ? _buildSuggestionView(companion)
                          : _buildChatView(companion),
                    ),
                    _buildInput(),
                  ],
                ),
                // Logs tab
                const LogsPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const BloomingIcon(
                  size: 20,
                  animated: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Assistant',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Chat & Diagnostics',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.settings_outlined,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                tooltip: 'Settings',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Tab bar
          Material(
            color: Colors.transparent,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.message, size: 18), text: 'Chat'),
                Tab(icon: Icon(Icons.article_outlined, size: 18), text: 'Logs'),
              ],
              labelStyle: const TextStyle(fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              indicatorSize: TabBarIndicatorSize.label,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionView(AICompanionState companion) {
    final suggestion = companion.currentSuggestion;
    if (suggestion == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Suggestion icon and title
          Row(
            children: [
              Icon(suggestion.icon, size: 20, color: AppColors.accentPink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Suggestion message
          Text(
            suggestion.message,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Action buttons
          if (suggestion.actions.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestion.actions.map((action) {
                return _SuggestionActionButton(
                  label: action.label,
                  isPrimary: action.isPrimary,
                  onPressed: () {
                    action.onPressed();
                    AICompanionService.instance.dismissSuggestion();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],

          // Learn from this / Dismiss
          Row(
            children: [
              TextButton.icon(
                onPressed: () {
                  AICompanionService.instance.learnFromSuggestion(suggestion);
                },
                icon: Icon(
                  Icons.school_outlined,
                  size: 16,
                  color: AppColors.accentBlue,
                ),
                label: Text(
                  'Remember this',
                  style: TextStyle(fontSize: 12, color: AppColors.accentBlue),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  AICompanionService.instance.dismissSuggestion();
                },
                child: Text(
                  'Dismiss',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatView(AICompanionState companion) {
    if (companion.messages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              'Ask me anything!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'I\'m watching your context and will suggest help when I can.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _chatScrollController,
      padding: const EdgeInsets.all(12),
      shrinkWrap: true,
      itemCount: companion.messages.length,
      itemBuilder: (context, index) {
        final message = companion.messages[index];
        return _ChatBubble(message: message);
      },
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: TextField(
                controller: _chatController,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Ask something...',
                  hintStyle:
                      TextStyle(fontSize: 13, color: AppColors.textMuted),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.accentBlue),
                  ),
                ),
                onSubmitted: _sendMessage,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _sendMessage(_chatController.text),
            icon: Icon(Icons.send_rounded, color: AppColors.accentBlue),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    AICompanionService.instance.sendMessage(text.trim());
    _chatController.clear();
  }
}

/// Action button for suggestions
class _SuggestionActionButton extends StatelessWidget {
  const _SuggestionActionButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(fontSize: 12),
        ),
        child: Text(label),
      );
    }

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: const TextStyle(fontSize: 12),
      ),
      child: Text(label),
    );
  }
}

/// Chat message bubble
class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final CompanionMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.accentPink.withValues(alpha: 0.2),
              child: Icon(
                Icons.auto_awesome,
                size: 12,
                color: AppColors.accentPink,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.accentBlue.withValues(alpha: 0.15)
                    : AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft: Radius.circular(isUser ? 12 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 12),
                ),
              ),
              child: Text(
                message.content,
                style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2),
              child: Icon(Icons.person, size: 12, color: AppColors.accentBlue),
            ),
          ],
        ],
      ),
    );
  }
}
