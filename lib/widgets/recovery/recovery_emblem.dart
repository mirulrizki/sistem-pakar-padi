import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Premium Branded Verdant Recovery Emblem for Password Recovery flows.
/// Features:
/// - Circular emerald badge with dual-ring border and subtle golden glow
/// - Leaf / eco accent + envelope icon
/// - Delivered state toggle (adds emerald checkmark badge)
/// - Optional orbiting golden rice-grain particle node
/// - Pure Flutter composition (zero 3D engines, zero Lottie/Rive)
class RecoveryEmblem extends StatelessWidget {
  final double size;
  final bool isDelivered;
  final bool showOrbit;
  final Animation<double>? orbitAnimation;
  final Animation<double>? pulseAnimation;

  const RecoveryEmblem({
    super.key,
    this.size = 84,
    this.isDelivered = false,
    this.showOrbit = true,
    this.orbitAnimation,
    this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final double scale = pulseAnimation != null ? pulseAnimation!.value : 1.0;

    return SizedBox(
      width: size * 1.5,
      height: size * 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Orbiting segmented ring & rice grain node (if orbit active)
          if (showOrbit) ...[
            if (orbitAnimation != null)
              RotationTransition(
                turns: orbitAnimation!,
                child: CustomPaint(
                  painter: _EmblemOrbitRingPainter(),
                  size: Size(size * 1.35, size * 1.35),
                ),
              )
            else
              CustomPaint(
                painter: _EmblemOrbitRingPainter(),
                size: Size(size * 1.35, size * 1.35),
              ),

            // Orbiting rice grain node
            if (orbitAnimation != null)
              RotationTransition(
                turns: orbitAnimation!,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: size * 0.11,
                    height: size * 0.18,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBC02D),
                      borderRadius: BorderRadius.circular(size * 0.09),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFBC02D).withValues(alpha: 0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],

          // 2. Central Emblem Disc
          Transform.scale(
            scale: scale,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFF147A25),
                    Color(0xFF0D631B),
                    Color(0xFF063A10),
                  ],
                  stops: [0.0, 0.65, 1.0],
                ),
                border: Border.all(
                  color: const Color(0xFFFBC02D).withValues(alpha: 0.65),
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF147A25).withValues(alpha: 0.4),
                    blurRadius: 18,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: const Color(0xFFFBC02D).withValues(alpha: 0.18),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle inner decorative foliage silhouette
                  Positioned(
                    top: size * 0.12,
                    right: size * 0.14,
                    child: Opacity(
                      opacity: 0.15,
                      child: Icon(
                        Icons.eco_rounded,
                        size: size * 0.45,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Envelope Icon
                  Icon(
                    Icons.mail_outline_rounded,
                    size: size * 0.46,
                    color: Colors.white,
                  ),

                  // Secondary small golden leaf sprig above envelope
                  Positioned(
                    top: size * 0.18,
                    left: size * 0.22,
                    child: Transform.rotate(
                      angle: -0.4,
                      child: Icon(
                        Icons.eco,
                        size: size * 0.24,
                        color: const Color(0xFFFBC02D).withValues(alpha: 0.9),
                      ),
                    ),
                  ),

                  // Delivered Checkmark Badge (for Screen B / Delivered state)
                  if (isDelivered)
                    Positioned(
                      bottom: size * 0.10,
                      right: size * 0.10,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF04270D),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF81C784),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: size * 0.32,
                          color: const Color(0xFF81C784),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmblemOrbitRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = const Color(0xFFFBC02D).withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const int segments = 24;
    const double angleStep = (2 * math.pi) / segments;

    for (int i = 0; i < segments; i += 2) {
      final startAngle = i * angleStep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angleStep * 0.75,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
