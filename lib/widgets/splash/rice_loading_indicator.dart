import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Interactive animated rice loading bar matching the visual reference.
/// Features a sleek horizontal track, glowing active mint-white progress trail,
/// golden rice grain indicator traveling smoothly, and 3 trailing pulse dots.
class RiceLoadingIndicator extends StatelessWidget {
  final Animation<double> progressAnimation; // 0.0 -> 1.0
  final Animation<double> pulseAnimation;    // Cyclic animation for dots & grain glow
  final double width;

  const RiceLoadingIndicator({
    super.key,
    required this.progressAnimation,
    required this.pulseAnimation,
    this.width = 190.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([progressAnimation, pulseAnimation]),
      builder: (context, child) {
        return CustomPaint(
          size: Size(width, 24.0),
          painter: RiceLoadingPainter(
            progress: progressAnimation.value.clamp(0.0, 1.0),
            dotPulse: pulseAnimation.value,
          ),
        );
      },
    );
  }
}

/// Custom painter for the horizontal rice progress bar, golden grain, and pulsing dots.
class RiceLoadingPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final double dotPulse; // 0.0 to 1.0 cyclic

  RiceLoadingPainter({
    required this.progress,
    required this.dotPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h / 2;

    // Line track dimensions
    // Reserve ~28px on the right for the 3 dots
    final startX = 6.0;
    final lineEndX = w - 30.0;
    final lineWidth = lineEndX - startX;
    final trackHeight = 3.0;

    // 1. Draw Inactive Track
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final trackRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, cy - (trackHeight / 2), lineWidth, trackHeight),
      const Radius.circular(3),
    );
    canvas.drawRRect(trackRRect, trackPaint);

    // 2. Draw Active Progress Bar (Glow + Illuminated Gradient)
    if (progress > 0.005) {
      final activeWidth = lineWidth * progress;

      // Outer glow for active line
      final glowPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF67D480).withValues(alpha: 0.35),
            const Color(0xFFBDEFBE).withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.8),
          ],
          stops: const [0.0, 0.7, 1.0],
        ).createShader(Rect.fromLTWH(startX, cy - 3, activeWidth, 6))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(startX, cy - 2.5, activeWidth, 5.0),
          const Radius.circular(3),
        ),
        glowPaint,
      );

      // Crisp active core line
      final activePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF67D480).withValues(alpha: 0.85),
            const Color(0xFFBDEFBE),
            Colors.white,
          ],
          stops: const [0.0, 0.65, 1.0],
        ).createShader(Rect.fromLTWH(startX, cy - (trackHeight / 2), activeWidth, trackHeight));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(startX, cy - (trackHeight / 2), activeWidth, trackHeight),
          const Radius.circular(3),
        ),
        activePaint,
      );
    }

    // 3. Draw Golden Rice Grain at current progress position
    final grainX = startX + (lineWidth * progress);

    canvas.save();
    canvas.translate(grainX, cy);
    // Slight tilt of the rice grain (~20 degrees)
    canvas.rotate(-0.35);

    // Golden grain ambient glow
    final grainGlowAlpha = 0.45 + (0.25 * math.sin(dotPulse * 2 * math.pi));
    final grainGlowPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: grainGlowAlpha.clamp(0.0, 0.8))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 9.0, height: 17.0),
      grainGlowPaint,
    );

    // Golden grain body
    final grainPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFBEB), // Pale golden tip
          Color(0xFFFDE047), // Vibrant yellow
          Color(0xFFD97706), // Warm amber base
        ],
        stops: [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCenter(center: Offset.zero, width: 6.5, height: 13.5))
      ..style = PaintingStyle.fill;

    // Draw stylized rice grain (elongated oval with pointed tips)
    final grainPath = Path();
    grainPath.moveTo(0, -6.5);
    grainPath.quadraticBezierTo(3.2, -2.0, 3.2, 0.5);
    grainPath.quadraticBezierTo(2.8, 5.5, 0, 6.5);
    grainPath.quadraticBezierTo(-2.8, 5.5, -3.2, 0.5);
    grainPath.quadraticBezierTo(-3.2, -2.0, 0, -6.5);
    grainPath.close();

    canvas.drawPath(grainPath, grainPaint);

    // Grain center dorsal ridge line
    final ridgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, -4.5), const Offset(0, 4.0), ridgePaint);

    canvas.restore();

    // 4. Draw 3 Trailing Dots (. . .)
    final dotStartX = lineEndX + 9.0;
    const dotSpacing = 7.0;
    const dotRadius = 1.8;

    for (int i = 0; i < 3; i++) {
      final dx = dotStartX + (i * dotSpacing);
      // Sequential wave pulsation
      final phase = (dotPulse + (i * 0.33)) % 1.0;
      final alpha = 0.25 + (0.65 * math.sin(phase * math.pi));
      final radius = dotRadius + (0.5 * math.sin(phase * math.pi));

      final dotPaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dx, cy), radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RiceLoadingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.dotPulse != dotPulse;
  }
}
