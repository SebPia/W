import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../models/ai_feedback.dart';
import '../services/ai_feedback_service.dart';

/// Widget for rating AI responses
class AIFeedbackWidget extends StatefulWidget {
  const AIFeedbackWidget({
    super.key,
    required this.feedbackId,
    this.initialRating,
    this.initialIsFavorite = false,
    this.onRatingChanged,
    this.onFavoriteChanged,
    this.compact = false,
  });

  final String feedbackId;
  final int? initialRating;
  final bool initialIsFavorite;
  final ValueChanged<int>? onRatingChanged;
  final ValueChanged<bool>? onFavoriteChanged;
  final bool compact;

  @override
  State<AIFeedbackWidget> createState() => _AIFeedbackWidgetState();
}

class _AIFeedbackWidgetState extends State<AIFeedbackWidget> {
  late int? _rating;
  late bool _isFavorite;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
    _isFavorite = widget.initialIsFavorite;
  }

  Future<void> _setRating(int rating) async {
    setState(() => _rating = rating);
    widget.onRatingChanged?.call(rating);

    final service = AIFeedbackService.instance;
    await service.rateResponse(widget.feedbackId, rating);
  }

  Future<void> _toggleFavorite() async {
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavoriteChanged?.call(_isFavorite);

    final service = AIFeedbackService.instance;
    await service.toggleFavorite(widget.feedbackId);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return _buildCompactWidget();
    }
    return _buildFullWidget();
  }

  Widget _buildCompactWidget() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Quick rating buttons
        _QuickRatingButton(
          icon: Icons.thumb_down_outlined,
          activeIcon: Icons.thumb_down,
          isActive: _rating != null && _rating! <= 4,
          color: AppColors.error,
          onTap: () => _setRating(3),
          tooltip: 'Bad response',
        ),
        const SizedBox(width: 4),
        _QuickRatingButton(
          icon: Icons.thumb_up_outlined,
          activeIcon: Icons.thumb_up,
          isActive: _rating != null && _rating! >= 7,
          color: AppColors.success,
          onTap: () => _setRating(8),
          tooltip: 'Good response',
        ),
        const SizedBox(width: 8),
        // Favorite button
        _QuickRatingButton(
          icon: Icons.star_outline,
          activeIcon: Icons.star,
          isActive: _isFavorite,
          color: AppColors.accentOrange,
          onTap: _toggleFavorite,
          tooltip: 'Mark as perfect example',
        ),
      ],
    );
  }

  Widget _buildFullWidget() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.rate_review_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Rate this response',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              // Favorite button
              IconButton(
                onPressed: _toggleFavorite,
                icon: Icon(
                  _isFavorite ? Icons.star : Icons.star_outline,
                  color: _isFavorite ? AppColors.accentOrange : AppColors.textMuted,
                ),
                tooltip: _isFavorite
                    ? 'Remove from favorites'
                    : 'Mark as perfect example',
                iconSize: 20,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rating slider
          _RatingSlider(
            value: _rating,
            onChanged: _setRating,
          ),

          // Show quality label
          if (_rating != null) ...[
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getQualityColor(_rating!).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AIResponseQuality.fromScore(_rating!).label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getQualityColor(_rating!),
                  ),
                ),
              ),
            ),
          ],

          // Expand for notes
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'Add notes (optional)',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                isDense: true,
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 2,
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              onSubmitted: (notes) async {
                final service = AIFeedbackService.instance;
                await service.updateFeedback(widget.feedbackId, notes: notes);
              },
            ),
          ],

          // Toggle expand
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
              icon: Icon(
                _isExpanded ? Icons.expand_less : Icons.expand_more,
                size: 16,
              ),
              label: Text(
                _isExpanded ? 'Less' : 'Add notes',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getQualityColor(int rating) {
    if (rating <= 3) return AppColors.error;
    if (rating <= 5) return AppColors.warning;
    if (rating <= 7) return AppColors.accentBlue;
    return AppColors.success;
  }
}

/// Quick rating button
class _QuickRatingButton extends StatelessWidget {
  const _QuickRatingButton({
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.color,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isActive ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isActive ? activeIcon : icon,
            size: 18,
            color: isActive ? color : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Rating slider widget (1-10)
class _RatingSlider extends StatelessWidget {
  const _RatingSlider({
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Number labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(10, (i) {
            final score = i + 1;
            final isSelected = value == score;
            return GestureDetector(
              onTap: () => onChanged(score),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isSelected
                      ? _getScoreColor(score)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? _getScoreColor(score)
                        : AppColors.border.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    '$score',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        // Labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Poor',
              style: TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
            Text(
              'Excellent',
              style: TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score <= 3) return AppColors.error;
    if (score <= 5) return AppColors.warning;
    if (score <= 7) return AppColors.accentBlue;
    return AppColors.success;
  }
}

/// Inline feedback bar (minimal, for chat messages)
class AIFeedbackBar extends StatelessWidget {
  const AIFeedbackBar({
    super.key,
    required this.feedbackId,
    this.rating,
    this.isFavorite = false,
  });

  final String feedbackId;
  final int? rating;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return AIFeedbackWidget(
      feedbackId: feedbackId,
      initialRating: rating,
      initialIsFavorite: isFavorite,
      compact: true,
    );
  }
}
