import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Presentation state for the Verdant submit transition flow.
enum RegisterMotionState {
  idle,
  loading,
  success,
}

/// Unified Submit Transition & Success Morph Overlay for Verdant.
/// Features:
/// - Soft translucent mint overlay for the defocus effect
/// - Central loader with Verdant leaf emblem, rotating analysis ring, and orbiting rice grain
/// - Smooth morph from leaf emblem -> emerald check emblem upon successful registration
/// - Hold presentation (~800ms) and exit animation (fade + translateY -8dp in 200ms)
/// - Zero artificial delay for the real async request
class VerdantSubmitOverlay extends StatefulWidget {
  final RegisterMotionState state;
  final VoidCallback onComplete;

  const VerdantSubmitOverlay({
    super.key,
    required this.state,
    required this.onComplete,
  });

  @override
  State<VerdantSubmitOverlay> createState() => _VerdantSubmitOverlayState();
}

class _VerdantSubmitOverlayState extends State<VerdantSubmitOverlay>
    with TickerProviderStateMixin {
  // Submit Orbit Controller (1400ms per linear rotation)
  late final AnimationController _orbitController;

  // Breathing pulse for emblem (1600ms cycle)
  late final AnimationController _pulseController;

  // Exit transition controller (200ms fade + slide)
  late final AnimationController _exitController;
  late final Animation<double> _exitFade;
  late final Animation<Offset> _exitSlide;

  Timer? _successHoldTimer;
  bool _hasTriggeredExit = false;

  @override
  void initState() {
    super.initState();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInCubic),
    );
    _exitSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.06),
    ).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInCubic),
    );

    if (widget.state == RegisterMotionState.loading) {
      _startLoadingAnimations();
    } else if (widget.state == RegisterMotionState.success) {
      _startSuccessFlow();
    }
  }

  @override
  void didUpdateWidget(covariant VerdantSubmitOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.state != widget.state) {
      if (widget.state == RegisterMotionState.loading) {
        _startLoadingAnimations();
      } else if (widget.state == RegisterMotionState.success) {
        _stopLoadingAnimations();
        _startSuccessFlow();
      } else if (widget.state == RegisterMotionState.idle) {
        _stopLoadingAnimations();
        _successHoldTimer?.cancel();
      }
    }
  }

  void _startLoadingAnimations() {
    _orbitController.repeat();
    _pulseController.repeat(reverse: true);
  }

  void _stopLoadingAnimations() {
    _orbitController.stop();
    _pulseController.stop();
  }

  void _startSuccessFlow() {
    _successHoldTimer?.cancel();
    // Hold success presentation for 800ms, then run exit transition
    _successHoldTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted || _hasTriggeredExit) return;
      _hasTriggeredExit = true;
      _exitController.forward().then((_) {
        if (mounted) {
          widget.onComplete();
        }
      });
    });
  }

  @override
  void dispose() {
    _successHoldTimer?.cancel();
    _orbitController.dispose();
    _pulseController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.state == RegisterMotionState.idle) {
      return const SizedBox.shrink();
    }

    final isSuccess = widget.state == RegisterMotionState.success;

    return Positioned.fill(
      child: SlideTransition(
        position: _exitSlide,
        child: FadeTransition(
          opacity: _exitFade,
          child: Container(
            color: const Color(0xFF041908).withValues(alpha: 0.88),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Central Surface & Orbit Container
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 1. Soft Mint / Emerald Background Circle (gentle expansion upon success)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          width: isSuccess ? 92 : 84,
                          height: isSuccess ? 92 : 84,
                          decoration: BoxDecoration(
                            color: isSuccess
                                ? const Color(0xFF0D631B)
                                : const Color(0xFFEDF8EF),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSuccess
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFFD4EBD8),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0D631B).withValues(
                                    alpha: isSuccess ? 0.30 : 0.12),
                                blurRadius: isSuccess ? 24 : 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),

                        // 2. Rotating Subtle Analysis Ring (fades out on success)
                        AnimatedOpacity(
                          opacity: isSuccess ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: RotationTransition(
                            turns: _orbitController,
                            child: CustomPaint(
                              painter: _AnalysisRingPainter(),
                              size: const Size(120, 120),
                            ),
                          ),
                        ),

                        // 3. Orbiting Rice Grain Node (Warm rice gold matching Login)
                        AnimatedOpacity(
                          opacity: isSuccess ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: RotationTransition(
                            turns: _orbitController,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 10,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFBC02D),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFBC02D)
                                          .withValues(alpha: 0.45),
                                      blurRadius: 6,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 4. Center Emblem: Morph from Verdant Leaf Emblem -> Emerald Check
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, anim) {
                            return ScaleTransition(
                              scale: anim,
                              child: FadeTransition(opacity: anim, child: child),
                            );
                          },
                          child: isSuccess
                              ? const Center(
                                  key: ValueKey('success_check'),
                                  child: Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                )
                              : AnimatedBuilder(
                                  key: const ValueKey('loading_emblem'),
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    final scale =
                                        0.97 + (0.03 * _pulseController.value);
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFD4EBD8),
                                        width: 1.2,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(8.0),
                                    child: Image.asset(
                                      'assets/icons/app_icon.png',
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                        Icons.eco_rounded,
                                        color: Color(0xFF0D631B),
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Animated Text Switcher (Loading message -> Success message)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: isSuccess
                        ? Column(
                            key: const ValueKey('success_text'),
                            children: [
                              const Text(
                                'Akun Berhasil Dibuat!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Selamat datang di Verdant',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFF81C784),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Anda siap untuk mulai menjaga padi dan lahan Anda.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.75),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            key: ValueKey('loading_text'),
                            children: [
                              Text(
                                'Membuat akun...',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Menyiapkan akun Verdant Anda',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Color(0xFF81C784),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter drawing a subtle decorative orbital analysis ring
class _AnalysisRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = const Color(0xFFFBC02D).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Draw dashed/segmented circular track
    const int segments = 24;
    const double angleStep = (2 * math.pi) / segments;

    for (int i = 0; i < segments; i += 2) {
      final startAngle = i * angleStep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angleStep * 0.8,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
