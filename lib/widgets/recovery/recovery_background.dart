import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Premium dark emerald botanical background for the Verdant Password Recovery flow.
/// Features:
/// - Deep emerald gradient (#041908 -> #093814 -> #051C0A) matching Verdant Auth System
/// - Soft radial lighting & organic botanical silhouettes matching storyboard approved
/// - Subtle ambient organic sway (-1.2° to +1.2°) on secondary foliage
/// - Automatic pause/resume when keyboard is visible to eliminate typing jank
/// - RepaintBoundary layer isolation for high performance
class RecoveryBackground extends StatefulWidget {
  final Widget child;
  final bool animate;
  final bool pauseMicroMotion;

  const RecoveryBackground({
    super.key,
    required this.child,
    this.animate = true,
    this.pauseMicroMotion = false,
  });

  @override
  State<RecoveryBackground> createState() => _RecoveryBackgroundState();
}

class _RecoveryBackgroundState extends State<RecoveryBackground>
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
  void didUpdateWidget(covariant RecoveryBackground oldWidget) {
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
          // 1. RepaintBoundary-isolated ambient botanical decor
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Top radial ambient light glow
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

                // Top-Left Decorative botanical circular glow
                Positioned(
                  top: -40,
                  left: -50,
                  child: AnimatedBuilder(
                    animation: _swayController,
                    builder: (context, child) {
                      final angle = -0.3 + (0.04 * math.sin(_swayController.value * math.pi));
                      return Transform.rotate(
                        angle: angle,
                        child: child,
                      );
                    },
                    child: Opacity(
                      opacity: 0.07,
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                // Top-Right Decorative botanical eco silhouette
                Positioned(
                  top: 140,
                  right: -60,
                  child: AnimatedBuilder(
                    animation: _swayController,
                    builder: (context, child) {
                      final angle = 0.2 + (0.05 * math.sin(_swayController.value * math.pi));
                      return Transform.rotate(
                        angle: angle,
                        child: child,
                      );
                    },
                    child: Opacity(
                      opacity: 0.04,
                      child: const Icon(
                        Icons.eco,
                        size: 260,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Bottom-Left Decorative botanical eco silhouette
                Positioned(
                  bottom: -60,
                  left: -40,
                  child: AnimatedBuilder(
                    animation: _swayController,
                    builder: (context, child) {
                      final angle = -0.4 - (0.04 * math.sin(_swayController.value * math.pi));
                      return Transform.rotate(
                        angle: angle,
                        child: child,
                      );
                    },
                    child: Opacity(
                      opacity: 0.035,
                      child: const Icon(
                        Icons.eco,
                        size: 280,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Center subtle radial bloom behind card
                Positioned(
                  top: 260,
                  left: 20,
                  right: 20,
                  height: 360,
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
              ],
            ),
          ),

          // 2. Foreground content
          widget.child,
        ],
      ),
    );
  }
}
