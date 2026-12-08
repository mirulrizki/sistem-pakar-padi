import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Background widget for the animated splash screen.
/// Combines a deep emerald gradient, high-fidelity scenic backdrop,
/// translucent animated vector curved wave layers, and subtle ambient light.
class SplashBackground extends StatelessWidget {
  final Animation<double> motionAnimation;

  const SplashBackground({
    super.key,
    required this.motionAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: motionAnimation,
      builder: (context, child) {
        final t = motionAnimation.value;
        // Subtle breathing scale (1.00 -> 1.025)
        final scale = 1.0 + (0.025 * math.sin(t * math.pi));
        // Subtle parallax shift (0 -> 4px)
        final shiftY = -4.0 * math.sin(t * math.pi);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Base rich emerald gradient (ensures no black frame)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF06230C), // Deepest forest green
                    Color(0xFF0D631B), // Verdant primary green
                    Color(0xFF083210), // Deep soil green
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),

            // Layer 2: High-resolution scenic backdrop with subtle motion
            Transform.translate(
              offset: Offset(0, shiftY),
              child: Transform.scale(
                scale: scale,
                child: Image.asset(
                  'assets/images/splash_bg_clean.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to purely vector background if asset cannot be loaded
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),

            // Layer 3: Dynamic translucent abstract curved waves (CustomPainter)
            RepaintBoundary(
              child: CustomPaint(
                painter: _SplashWavePainter(
                  progress: t,
                ),
                size: Size.infinite,
              ),
            ),

            // Layer 4: Top-right ambient sunlight / bokeh shimmer
            Positioned(
              top: -30,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFDE68A).withValues(
                          alpha: 0.14 + 0.04 * math.sin(t * 2 * math.pi),
                        ),
                        const Color(0xFF67D480).withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // Layer 5: Decorative vector rice sway at top-right
            RepaintBoundary(
              child: CustomPaint(
                painter: _RiceSwayPainter(
                  sway: math.sin(t * 2 * math.pi) * 0.02,
                ),
                size: Size.infinite,
              ),
            ),

            // Layer 6: Soft vignette overlay to ensure text contrast
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.05),
                  radius: 1.15,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.22),
                  ],
                  stops: const [0.55, 1.0],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Custom painter for dynamic translucent abstract curved layers.
/// Adds living depth and soft glass ribbons consistent with the design.
class _SplashWavePainter extends CustomPainter {
  final double progress;

  _SplashWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Displacement offset (3 to 6 px based on progress)
    final dy1 = math.sin(progress * math.pi * 2) * 5.0;
    final dy2 = math.cos(progress * math.pi * 2) * 6.0;

    // Upper Wave Ribbon (flowing from left to upper-right)
    final paint1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.07),
          const Color(0xFF67D480).withValues(alpha: 0.09),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45))
      ..style = PaintingStyle.fill;

    final path1 = Path();
    path1.moveTo(0, h * 0.18 + dy1);
    path1.quadraticBezierTo(
      w * 0.35,
      h * 0.08 + dy2,
      w * 0.75,
      h * 0.22 + dy1,
    );
    path1.quadraticBezierTo(
      w * 0.95,
      h * 0.29 + dy2,
      w,
      h * 0.26 + dy1,
    );
    path1.lineTo(w, 0);
    path1.lineTo(0, 0);
    path1.close();
    canvas.drawPath(path1, paint1);

    // Mid-Lower Translucent Wave (curving across the middle towards bottom)
    final paint2 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFFBDEFBE).withValues(alpha: 0.07),
          const Color(0xFF0D631B).withValues(alpha: 0.12),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, h * 0.5, w, h * 0.4))
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, h * 0.68 + dy2);
    path2.quadraticBezierTo(
      w * 0.45,
      h * 0.62 + dy1,
      w * 0.85,
      h * 0.72 + dy2,
    );
    path2.lineTo(w, h * 0.74);
    path2.lineTo(w, h * 0.88);
    path2.quadraticBezierTo(
      w * 0.5,
      h * 0.80 + dy1,
      0,
      h * 0.84 + dy2,
    );
    path2.close();
    canvas.drawPath(path2, paint2);

    // Subtle highlighted curve edge (glowing border line)
    final edgePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.20),
          const Color(0xFF67D480).withValues(alpha: 0.25),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, h * 0.62, w, 20))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final edgePath = Path();
    edgePath.moveTo(0, h * 0.68 + dy2);
    edgePath.quadraticBezierTo(
      w * 0.45,
      h * 0.62 + dy1,
      w * 0.85,
      h * 0.72 + dy2,
    );
    canvas.drawPath(edgePath, edgePaint);
  }

  @override
  bool shouldRepaint(covariant _SplashWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Subtle vector rice stalk sway painter at upper right corner.
class _RiceSwayPainter extends CustomPainter {
  final double sway; // Radians offset

  _RiceSwayPainter({required this.sway});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    canvas.save();
    // Anchor sway at top-right
    canvas.translate(w * 0.88, 0);
    canvas.rotate(sway);

    final stalkPaint = Paint()
      ..color = const Color(0xFFE4C753).withValues(alpha: 0.35)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final stalkPath = Path();
    stalkPath.moveTo(0, 0);
    stalkPath.quadraticBezierTo(-20, 60, -45, 110);
    canvas.drawPath(stalkPath, stalkPaint);

    // Draw a few subtle golden grain seeds along the stalk
    final grainPaint = Paint()
      ..color = const Color(0xFFF9DC65).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final t = (i + 1) / 6.0;
      final gx = -45 * t;
      final gy = 110 * t;
      canvas.save();
      canvas.translate(gx, gy);
      canvas.rotate(0.6 + i * 0.1);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 3.5, height: 8.5),
        grainPaint,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RiceSwayPainter oldDelegate) {
    return oldDelegate.sway != sway;
  }
}
