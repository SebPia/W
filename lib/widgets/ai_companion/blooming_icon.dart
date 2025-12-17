import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated blooming flower icon from Blooming Tech
/// Recreated from React Logo component with bloom animation
class BloomingIcon extends StatefulWidget {
  const BloomingIcon({
    super.key,
    this.size = 24,
    this.animated = true,
    this.color,
  });

  final double size;
  final bool animated;
  final Color? color;

  @override
  State<BloomingIcon> createState() => _BloomingIconState();
}

class _BloomingIconState extends State<BloomingIcon>
    with TickerProviderStateMixin {
  late AnimationController _bloomController;
  late AnimationController _pulseController;
  late List<Animation<double>> _petalAnimations;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Bloom animation - petals grow outward
    _bloomController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Pulse animation - center gently pulses
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Create staggered animations for each petal (8 petals)
    _petalAnimations = List.generate(8, (index) {
      final startTime = 0.1 + (index * 0.08); // Stagger each petal
      final endTime = (startTime + 0.3).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _bloomController,
          curve: Interval(startTime, endTime, curve: Curves.easeOut),
        ),
      );
    });

    if (widget.animated) {
      _bloomController.forward();
    } else {
      _bloomController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _bloomController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? const Color(0xFF22c55e); // Green-500

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_bloomController, _pulseController]),
        builder: (context, child) {
          return CustomPaint(
            painter: _BloomingFlowerPainter(
              color: color,
              petalAnimations: _petalAnimations.map((a) => a.value).toList(),
              pulseScale: widget.animated ? _pulseAnimation.value : 1.0,
            ),
          );
        },
      ),
    );
  }
}

class _BloomingFlowerPainter extends CustomPainter {
  _BloomingFlowerPainter({
    required this.color,
    required this.petalAnimations,
    required this.pulseScale,
  });

  final Color color;
  final List<double> petalAnimations;
  final double pulseScale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Paint for petals with gradient effect
    final petalPaint = Paint()
      ..shader = LinearGradient(
        colors: [color, color.withValues(alpha: 0.8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Draw 8 petals at different angles
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4); // 45 degrees apart
      final petalProgress = petalAnimations[i];

      if (petalProgress > 0) {
        _drawPetal(
          canvas,
          center,
          radius * 0.8,
          angle,
          petalProgress,
          petalPaint..color = color.withValues(alpha: 0.85 + (i % 2) * 0.05),
        );
      }
    }

    // Draw center circle with pulse
    final centerRadius = radius * 0.28 * pulseScale;
    final centerPaint = Paint()..color = color;
    canvas.drawCircle(center, centerRadius, centerPaint);

    // Draw white highlight in center
    final highlightPaint = Paint()..color = Colors.white.withValues(alpha: 0.3);
    canvas.drawCircle(center, centerRadius * 0.6, highlightPaint);
  }

  void _drawPetal(
    Canvas canvas,
    Offset center,
    double petalLength,
    double angle,
    double progress,
    Paint paint,
  ) {
    final scaledLength = petalLength * progress;

    // Calculate petal tip position
    final tipX = center.dx + math.cos(angle) * scaledLength;
    final tipY = center.dy + math.sin(angle) * scaledLength;

    // Create diamond-shaped petal
    final path = Path();

    // Base width of petal
    final baseWidth = scaledLength * 0.35;

    // Calculate perpendicular direction
    final perpAngle = angle + math.pi / 2;
    final perpX = math.cos(perpAngle) * baseWidth;
    final perpY = math.sin(perpAngle) * baseWidth;

    // Calculate mid-point for curves
    final midDist = scaledLength * 0.4;
    final midX = center.dx + math.cos(angle) * midDist;
    final midY = center.dy + math.sin(angle) * midDist;

    // Draw petal shape
    path.moveTo(center.dx, center.dy);
    path.quadraticBezierTo(
      midX + perpX,
      midY + perpY,
      tipX,
      tipY,
    );
    path.quadraticBezierTo(
      midX - perpX,
      midY - perpY,
      center.dx,
      center.dy,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BloomingFlowerPainter oldDelegate) {
    return oldDelegate.petalAnimations != petalAnimations ||
        oldDelegate.pulseScale != pulseScale;
  }
}

/// Small blooming icon suitable for headers/buttons
class BloomingIconSmall extends StatelessWidget {
  const BloomingIconSmall({
    super.key,
    this.size = 16,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return BloomingIcon(
      size: size,
      animated: true,
      color: color,
    );
  }
}
