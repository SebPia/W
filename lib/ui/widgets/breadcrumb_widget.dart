import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// Breadcrumb navigation widget
class BreadcrumbWidget extends StatelessWidget {
  const BreadcrumbWidget({
    super.key,
    required this.path,
    required this.onNavigate,
    this.maxSegments = 5,
  });

  final String path;
  final Function(String) onNavigate;
  final int maxSegments;

  List<String> _parsePath(String path) {
    // Remove leading/trailing slashes and split
    final normalized = path.replaceAll(RegExp(r'^/+|/+$'), '');
    if (normalized.isEmpty) return ['Home'];

    final segments = normalized.split('/');
    if (segments.length > maxSegments) {
      return ['...', ...segments.sublist(segments.length - (maxSegments - 1))];
    }
    return segments;
  }

  String _buildPathFromSegments(List<String> segments, int index) {
    if (index == 0 && segments[0] == 'Home') return '/';

    final targetSegments = segments
        .sublist(0, index + 1)
        .where((s) => s != '...')
        .toList();
    return '/${targetSegments.join('/')}';
  }

  @override
  Widget build(BuildContext context) {
    final segments = _parsePath(path);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Home button
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onNavigate('/'),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.home_rounded,
                        size: 16,
                        color: AppColors.accentBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Home',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ...List.generate(segments.length, (index) {
            final segment = segments[index];
            final isLast = index == segments.length - 1;

            return Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
                if (segment == '...') ...[
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Text(
                        '...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    decoration: BoxDecoration(
                      color: isLast
                          ? AppColors.accentBlue.withValues(alpha: 0.15)
                          : AppColors.surface.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isLast
                            ? null
                            : () => onNavigate(
                                _buildPathFromSegments(segments, index),
                              ),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Text(
                            segment,
                            style: TextStyle(
                              fontSize: 12,
                              color: isLast
                                  ? AppColors.accentBlue
                                  : AppColors.textPrimary,
                              fontWeight: isLast
                                  ? FontWeight.w500
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
