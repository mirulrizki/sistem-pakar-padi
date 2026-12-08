import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Premium dark emerald botanical background for the Verdant Register screen.
/// Features a deep emerald gradient (#041908 -> #093814 -> #051C0A), soft radial lighting,
/// and subtle swaying vector rice leaves (-1.5° to +1.5°) matching the Verdant Deep Emerald Auth System.
class RegisterBackground extends StatefulWidget {
  final Widget child;
  final bool animate;
  final bool pauseMicroMotion;

  const RegisterBackground({
    super.key,
    required this.child,
    this.animate = true,
    this.pauseMicroMotion = false,
  });

  @override
  State<RegisterBackground> createState() => _RegisterBackgroundState();
}

class _RegisterBackgroundState extends State<RegisterBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swayController;

  @override
  void initState() {
    super.initState();
    // Continuous subtle organic sway: 6-second cycle, easeInOut
    _swayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );

    if (widget.animate && !widget.pauseMicroMotion) {
      _swayController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant RegisterBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate) {
      if (widget.pauseMicroMotion && !oldWidget.pauseMicroMotion) {
        // Keyboard opened: pause micro-motion at current visual frame
        if (_swayController.isAnimating) {
          _swayController.stop();
        }
      } else if (!widget.pauseMicroMotion && oldWidget.pauseMicroMotion) {
        // Keyboard closed: resume gentle sway without restarting
        if (!_swayController.isAnimating) {
          _swayController.repeat(reverse: true);
        }
      }
    } else {
      if (_swayController.isAnimating) {
        _swayController.stop();
      }
    }
  }

  @override
  void dispose() {
    _swayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF041908),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF05240C),
            Color(0xFF093814),
            Color(0xFF051C0A),
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Decorative Layer isolated in RepaintBoundary
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Top radial ambient light glow (matching LoginBackground)
                Positioned(
                  top: -80,
                  left: 0,
                  right: 0,
                  height: 380,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF165B25).withValues(alpha: 0.35),
                          const Color(0xFF0B4119).withValues(alpha: 0.15),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),

                // 2. Center subtle radial bloom behind form card
                Positioned(
                  top: 260,
                  left: 20,
                  right: 20,
                  height: 420,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF1B6B2E).withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Gentle swaying rice stalk vector art at the top-right
                Positioned(
                  top: -20,
                  right: -20,
                  width: 200,
                  height: 260,
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _swayController,
                      builder: (context, child) {
                        // Sway angle between -1.5 degrees and +1.5 degrees
                        final t = _swayController.value;
                        final angle = (-1.5 + (3.0 * t)) * (math.pi / 180.0);

                        return Transform.rotate(
                          angle: angle,
                          alignment: Alignment.topRight,
                          child: child,
                        );
                      },
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _BotanicalRicePainter(
                            color: const Color(0xFF81C784).withValues(alpha: 0.22),
                            secondaryColor:
                                const Color(0xFF4CAF50).withValues(alpha: 0.14),
                          ),
                          size: const Size(200, 260),
                        ),
                      ),
                    ),
                  ),
                ),

                // 4. Subtle botanical leaf accent at bottom-left
                Positioned(
                  bottom: -30,
                  left: -30,
                  width: 160,
                  height: 180,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.05,
                      child: Transform.rotate(
                        angle: 0.35,
                        child: const Icon(
                          Icons.eco_rounded,
                          size: 160,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Foreground Content
          widget.child,
        ],
      ),
    );
  }
}

/// Lightweight CustomPainter drawing delicate decorative rice leaves
class _BotanicalRicePainter extends CustomPainter {
  final Color color;
  final Color secondaryColor;

  _BotanicalRicePainter({
    required this.color,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final leafFill = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Stem 1
    final stemPath = Path();
    stemPath.moveTo(w * 0.9, 0);
    stemPath.quadraticBezierTo(w * 0.65, h * 0.45, w * 0.2, h * 0.9);
    canvas.drawPath(stemPath, paint);

    // Leaf 1
    final leaf1 = Path();
    leaf1.moveTo(w * 0.65, h * 0.35);
    leaf1.quadraticBezierTo(w * 0.3, h * 0.3, w * 0.1, h * 0.42);
    leaf1.quadraticBezierTo(w * 0.35, h * 0.48, w * 0.65, h * 0.35);
    canvas.drawPath(leaf1, leafFill);
    canvas.drawPath(leaf1, paint..strokeWidth = 1.2);

    // Leaf 2
    final leaf2 = Path();
    leaf2.moveTo(w * 0.75, h * 0.2);
    leaf2.quadraticBezierTo(w * 0.45, h * 0.12, w * 0.25, h * 0.22);
    leaf2.quadraticBezierTo(w * 0.5, h * 0.28, w * 0.75, h * 0.2);
    canvas.drawPath(leaf2, leafFill);
    canvas.drawPath(leaf2, paint);

    // Leaf 3 (lower)
    final leaf3 = Path();
    leaf3.moveTo(w * 0.45, h * 0.6);
    leaf3.quadraticBezierTo(w * 0.15, h * 0.65, w * 0.05, h * 0.82);
    leaf3.quadraticBezierTo(w * 0.25, h * 0.82, w * 0.45, h * 0.6);
    canvas.drawPath(leaf3, leafFill);
    canvas.drawPath(leaf3, paint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalRicePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
