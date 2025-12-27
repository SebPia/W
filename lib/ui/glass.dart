import 'dart:ui';

import 'package:flutter/material.dart';

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.all(16),
    this.opacity = 0.08,
    this.blur = 16,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final double opacity;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.surface.withValues(alpha: opacity * 1.2),
                scheme.surface.withValues(alpha: opacity),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.3)),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
