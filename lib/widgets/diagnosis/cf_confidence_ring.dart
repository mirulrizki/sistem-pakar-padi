import 'dart:math' as math;
import 'package:flutter/material.dart';

/// CF Confidence Ring Widget
///
/// Implements an isolated [CustomPainter] wrapped in [RepaintBoundary] to
/// isolate repaint boundaries and reduce the render surface updated during animation.
///
/// Visual Treatment:
/// Consistent rice-gold to emerald decorative progress arc with a neutral track.
/// No semantic color thresholds (safe/medium/high) are introduced.
/// The numerical percentage with 1 decimal precision is the primary diagnostic information.
class CFConfidenceRing extends StatefulWidget {
  final double certaintyFactor;
  final double size;
  final double strokeWidth;
  final bool animate;

  const CFConfidenceRing({
    super.key,
    required this.certaintyFactor,
    this.size = 140.0,
    this.strokeWidth = 10.0,
    this.animate = true,
  });

  @override
  State<CFConfidenceRing> createState() => _CFConfidenceRingState();
}

class _CFConfidenceRingState extends State<CFConfidenceRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    final clampedTarget = widget.certaintyFactor.clamp(0.0, 1.0);
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: clampedTarget,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant CFConfidenceRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.certaintyFactor != widget.certaintyFactor) {
      final clampedTarget = widget.certaintyFactor.clamp(0.0, 1.0);
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: clampedTarget,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOutCubic,
        ),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 1.0;
    }

    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final double currentVal = reduceMotion
                ? widget.certaintyFactor.clamp(0.0, 1.0)
                : _progressAnimation.value;
            final String formattedPercentage =
                '${(currentVal * 100).toStringAsFixed(1)}%';

            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _CFRingPainter(
                    progress: currentVal,
                    strokeWidth: widget.strokeWidth,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedPercentage,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.w800,
                        fontSize: 26,
                        color: Color(0xFF0D631B),
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'CERTAINTY FACTOR',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        color: Color(0xFF3C6842),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CFRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  const _CFRingPainter({
    required this.progress,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Neutral track background
    final trackPaint = Paint()
      ..color = const Color(0xFFE8F5E9)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.0) return;

    // Purely decorative rice-gold to emerald gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final arcPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          Color(0xFFFBC02D), // Rice Gold
          Color(0xFF2E7D32), // Verdant Emerald
          Color(0xFF0D631B), // Deep Emerald
        ],
        stops: [0.0, 0.6, 1.0],
      ).createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CFRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
