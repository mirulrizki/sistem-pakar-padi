import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Presentation state for the Verdant Login transition flow.
enum LoginMotionState {
  idle,
  loading,
  success,
  failure,
}

/// Unified Submit Transition, Central Loader, Success Morph, & Failure Overlay for Verdant Login.
/// Features:
/// - Exact visual consistency with RegisterScreen central loader
/// - Soft translucent mint/dark defocus overlay
/// - Central loader with Verdant emblem, rotating analysis ring, and orbiting rice grain
/// - Success morph to emerald checkmark with scale-pulse, ~800ms hold, and slide-up exit
/// - Automatic failure state with warm red accent and existing error message (~600ms hold -> fade out)
/// - Zero artificial delay for real async requests
class LoginSubmitOverlay extends StatefulWidget {
  final LoginMotionState state;
  final String? errorMessage;
  final VoidCallback onSuccessComplete;
  final VoidCallback onFailureComplete;

  const LoginSubmitOverlay({
    super.key,
    required this.state,
    this.errorMessage,
    required this.onSuccessComplete,
    required this.onFailureComplete,
  });

  @override
  State<LoginSubmitOverlay> createState() => _LoginSubmitOverlayState();
}

class _LoginSubmitOverlayState extends State<LoginSubmitOverlay>
    with TickerProviderStateMixin {
  // Orbit rotation controller (1400ms per revolution)
  late final AnimationController _orbitController;

  // Breathing pulse controller for emblem (1600ms cycle)
  late final AnimationController _pulseController;

  // Exit transition controller for success (200ms fade + slide)
  late final AnimationController _exitController;
  late final Animation<double> _exitFade;
  late final Animation<Offset> _exitSlide;

  // Fade controller for failure dismiss (250ms fade)
  late final AnimationController _failureFadeController;
  late final Animation<double> _failureFade;

  Timer? _successHoldTimer;
  Timer? _failureHoldTimer;
  bool _hasTriggeredSuccessExit = false;
  bool _hasTriggeredFailureExit = false;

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

    _failureFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0,
    );
    _failureFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _failureFadeController, curve: Curves.easeOut),
    );

    _syncStateAnimations(widget.state);
  }

  @override
  void didUpdateWidget(covariant LoginSubmitOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncStateAnimations(widget.state);
    }
  }

  void _syncStateAnimations(LoginMotionState state) {
    switch (state) {
      case LoginMotionState.loading:
        _failureFadeController.value = 1.0;
        _startLoadingAnimations();
        break;
      case LoginMotionState.success:
        _stopLoadingAnimations();
        _startSuccessFlow();
        break;
      case LoginMotionState.failure:
        _stopLoadingAnimations();
        _startFailureFlow();
        break;
      case LoginMotionState.idle:
        _stopLoadingAnimations();
        _successHoldTimer?.cancel();
        _failureHoldTimer?.cancel();
        _hasTriggeredSuccessExit = false;
        _hasTriggeredFailureExit = false;
        _failureFadeController.value = 1.0;
        break;
    }
  }

  void _startLoadingAnimations() {
    if (!_orbitController.isAnimating) {
      _orbitController.repeat();
    }
    if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  void _stopLoadingAnimations() {
    _orbitController.stop();
    _pulseController.stop();
  }

  void _startSuccessFlow() {
    _successHoldTimer?.cancel();
    // Hold success presentation for 750-800ms, then run exit transition
    _successHoldTimer = Timer(const Duration(milliseconds: 750), () {
      if (!mounted || _hasTriggeredSuccessExit) return;
      _hasTriggeredSuccessExit = true;
      _exitController.forward().then((_) {
        if (mounted) {
          widget.onSuccessComplete();
        }
      });
    });
  }

  void _startFailureFlow() {
    _failureHoldTimer?.cancel();
    // Hold failure presentation for 600ms, then smoothly fade out overlay
    _failureHoldTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted || _hasTriggeredFailureExit) return;
      _hasTriggeredFailureExit = true;
      _failureFadeController.reverse(from: 1.0).then((_) {
        if (mounted) {
          widget.onFailureComplete();
        }
      });
    });
  }

  @override
  void dispose() {
    _successHoldTimer?.cancel();
    _failureHoldTimer?.cancel();
    _orbitController.dispose();
    _pulseController.dispose();
    _exitController.dispose();
    _failureFadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.state == LoginMotionState.idle) {
      return const SizedBox.shrink();
    }

    final isSuccess = widget.state == LoginMotionState.success;
    final isFailure = widget.state == LoginMotionState.failure;

    return Positioned.fill(
      child: FadeTransition(
        opacity: _failureFade,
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
                          // 1. Central Background Circle (soft mint on loading, emerald on success, warm red on failure)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            width: (isSuccess || isFailure) ? 92 : 84,
                            height: (isSuccess || isFailure) ? 92 : 84,
                            decoration: BoxDecoration(
                              color: isFailure
                                  ? const Color(0xFF331414)
                                  : isSuccess
                                      ? const Color(0xFF0D631B)
                                      : const Color(0xFFEDF8EF),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isFailure
                                    ? const Color(0xFFE53935)
                                    : isSuccess
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFFD4EBD8),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isFailure
                                      ? const Color(0xFFE53935).withValues(alpha: 0.35)
                                      : isSuccess
                                          ? const Color(0xFF0D631B).withValues(alpha: 0.30)
                                          : const Color(0xFF0D631B).withValues(alpha: 0.12),
                                  blurRadius: (isSuccess || isFailure) ? 24 : 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),

                          // 2. Rotating Subtle Analysis Ring (fades out on success/failure)
                          AnimatedOpacity(
                            opacity: (isSuccess || isFailure) ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: RotationTransition(
                              turns: _orbitController,
                              child: CustomPaint(
                                painter: _AnalysisRingPainter(),
                                size: const Size(120, 120),
                              ),
                            ),
                          ),

                          // 3. Orbiting Emerald Rice Grain Node (fades out on success/failure)
                          AnimatedOpacity(
                            opacity: (isSuccess || isFailure) ? 0.0 : 1.0,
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

                          // 4. Center Emblem: Morph from Verdant Leaf -> Checkmark (success) or Exclamation (failure)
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
                                : isFailure
                                    ? const Center(
                                        key: ValueKey('failure_icon'),
                                        child: Icon(
                                          Icons.error_outline_rounded,
                                          color: Color(0xFFFF5252),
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

                    // Animated Text Switcher (Loading -> Success -> Failure)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: isSuccess
                          ? const Column(
                              key: ValueKey('success_text'),
                              children: [
                                Text(
                                  'Berhasil Masuk!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Selamat datang kembali di Verdant',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: Color(0xFF81C784),
                                  ),
                                ),
                              ],
                            )
                          : isFailure
                              ? Column(
                                  key: const ValueKey('failure_text'),
                                  children: [
                                    const Text(
                                      'Gagal Masuk',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: Color(0xFFFF5252),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      (widget.errorMessage != null &&
                                              widget.errorMessage!.isNotEmpty)
                                          ? widget.errorMessage!
                                          : 'Periksa kembali email dan password Anda.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        color: Colors.white70,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                )
                              : const Column(
                                  key: ValueKey('loading_text'),
                                  children: [
                                    Text(
                                      'Masuk ke akun Anda...',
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
                                      'Memverifikasi informasi dan menyiapkan pengalaman terbaik.',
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
