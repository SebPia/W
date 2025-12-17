import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Model for floating window position using x, y coordinates
/// Position is relative to bottom-right corner by default
class FloatingWindowPos {
  final double x;
  final double y;
  final bool anchorRight; // If true, x is distance from right edge
  final bool anchorBottom; // If true, y is distance from bottom edge

  const FloatingWindowPos({
    this.x = 24,
    this.y = 32,
    this.anchorRight = true,
    this.anchorBottom = true,
  });

  FloatingWindowPos copyWith({
    double? x,
    double? y,
    bool? anchorRight,
    bool? anchorBottom,
  }) {
    return FloatingWindowPos(
      x: x ?? this.x,
      y: y ?? this.y,
      anchorRight: anchorRight ?? this.anchorRight,
      anchorBottom: anchorBottom ?? this.anchorBottom,
    );
  }

  /// Convert to absolute left position given screen width and widget width
  double getLeft(double screenWidth, double widgetWidth) {
    final raw = anchorRight ? screenWidth - x - widgetWidth : x;
    final maxLeft = (screenWidth - widgetWidth).clamp(0.0, double.infinity);
    return raw.clamp(0.0, maxLeft);
  }

  /// Convert to absolute top position given screen height and widget height
  double getTop(double screenHeight, double widgetHeight) {
    final raw = anchorBottom ? screenHeight - y - widgetHeight : y;
    final maxTop = (screenHeight - widgetHeight).clamp(0.0, double.infinity);
    return raw.clamp(0.0, maxTop);
  }

  /// Update position from drag delta
  FloatingWindowPos updateFromDrag(Offset delta, Size screenSize) {
    double newX = x;
    double newY = y;
    const minMargin = 12.0;

    if (anchorRight) {
      newX = (x - delta.dx).clamp(minMargin, screenSize.width - minMargin);
    } else {
      newX = (x + delta.dx).clamp(minMargin, screenSize.width - minMargin);
    }

    if (anchorBottom) {
      newY = (y - delta.dy).clamp(minMargin, screenSize.height - minMargin);
    } else {
      newY = (y + delta.dy).clamp(minMargin, screenSize.height - minMargin);
    }

    return copyWith(x: newX, y: newY);
  }
}

/// Provider for floating terminal position
final floatingTerminalPosProvider = StateProvider<FloatingWindowPos>((ref) {
  return const FloatingWindowPos(x: 24, y: 32);
});

/// Provider for AI companion bubble position
final aiCompanionPosProvider = StateProvider<FloatingWindowPos>((ref) {
  return const FloatingWindowPos(x: 24, y: 100);
});

/// Provider for AI companion visibility (persistent across screens)
final aiCompanionVisibleProvider = StateProvider<bool>((ref) => true);

/// Provider for AI companion expanded state
final aiCompanionExpandedProvider = StateProvider<bool>((ref) => false);
