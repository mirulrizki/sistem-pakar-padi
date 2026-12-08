import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

/// Animated Verdant Logo widget matching the reference visual.
/// Features a glassmorphic rounded squircle container, backdrop blur,
/// glowing ambient emerald shadow, corner highlight glint, smooth entrance,
/// reflection sweep, and completion pulse.
class AnimatedVerdantLogo extends StatelessWidget {
  final Animation<double> entranceAnimation; // 0.0 -> 1.0
  final Animation<double> shineAnimation;    // 0.0 -> 1.0
  final Animation<double> pulseAnimation;    // 0.0 -> 1.0
  final double size;

  const AnimatedVerdantLogo({
    super.key,
    required this.entranceAnimation,
    required this.shineAnimation,
    required this.pulseAnimation,
    this.size = 120.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([entranceAnimation, shineAnimation, pulseAnimation]),
      builder: (context, child) {
        final entrance = entranceAnimation.value;
        final shine = shineAnimation.value;
        final pulse = pulseAnimation.value;

        // Subtle scale entrance: 0.88 -> 1.0 + slight pulse at completion
        final scale = (0.88 + (0.12 * entrance)) + (0.04 * math.sin(pulse * math.pi));
        final opacity = entrance.clamp(0.0, 1.0);

        // Glow intensity increases on entrance and pulses at completion
        final glowAlpha = (0.25 * entrance) + (0.35 * math.sin(pulse * math.pi));

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.26),
                boxShadow: [
                  // Deep ambient drop shadow
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    offset: const Offset(0, 16),
                    blurRadius: 32,
                    spreadRadius: -4,
                  ),
                  // Emerald / Mint ambient glow
                  BoxShadow(
                    color: const Color(0xFF67D480).withValues(alpha: glowAlpha.clamp(0.0, 0.6)),
                    offset: Offset.zero,
                    blurRadius: 28 + (12 * math.sin(pulse * math.pi)),
                    spreadRadius: 2 + (4 * math.sin(pulse * math.pi)),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(size * 0.26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Stack(
                    children: [
                      // Glass body container
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(size * 0.26),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              const Color(0xFFBDEFBE).withValues(alpha: 0.12),
                              Colors.white.withValues(alpha: 0.05),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(size * 0.14),
                            child: Image.asset(
                              'assets/icons/app_icon.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                      // Animated diagonal glass shine sweep
                      if (shine > 0.0 && shine < 1.0)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _GlassShinePainter(shineProgress: shine),
                            ),
                          ),
                        ),

                      // Subtle top-left glint highlight
                      Positioned(
                        top: 2,
                        left: 10,
                        right: 10,
                        child: Container(
                          height: 1.5,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white.withValues(alpha: 0.75),
                                Colors.white.withValues(alpha: 0.95),
                                Colors.white.withValues(alpha: 0.3),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.25, 0.4, 0.7, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for a sleek diagonal light glint sweeping across the glass badge.
class _GlassShinePainter extends CustomPainter {
  final double shineProgress;

  _GlassShinePainter({required this.shineProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Travel from top-left to bottom-right
    final sweepX = (w * 2.5 * shineProgress) - (w * 0.75);

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.15),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(sweepX - 40, 0, 80, h))
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(sweepX - 25, 0)
      ..lineTo(sweepX + 25, 0)
      ..lineTo(sweepX + 5, h)
      ..lineTo(sweepX - 45, h)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GlassShinePainter oldDelegate) {
    return oldDelegate.shineProgress != shineProgress;
  }
}
