import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'recovery_emblem.dart';

/// Presentation state for the Verdant Password Recovery transition flow.
enum RecoveryMotionState {
  idle,
  loading,
  success,
  failure,
}

/// Unified Submit Transition, Central Loader, Success Morph, & Failure Overlay for Password Recovery.
/// Features:
/// - Exact visual consistency with Verdant Auth System (Login & Register overlays)
/// - Soft translucent mint/dark defocus overlay
/// - Central loader with Verdant recovery emblem, rotating analysis ring, and orbiting rice grain
/// - Success morph to delivered checkmark with "Link Terkirim!", ~600ms hold, and clean navigation
/// - Automatic failure state with warm red accent and existing error message (~650ms hold -> fade out)
/// - Zero artificial delay for real async requests
/// - Interaction lock to prevent duplicate actions or navigation race
class RecoverySubmitOverlay extends StatefulWidget {
  final RecoveryMotionState state;
  final String? errorMessage;
  final VoidCallback onSuccessComplete;
  final VoidCallback onFailureComplete;

  const RecoverySubmitOverlay({
    super.key,
    required this.state,
    this.errorMessage,
    required this.onSuccessComplete,
    required this.onFailureComplete,
  });

  @override
  State<RecoverySubmitOverlay> createState() => _RecoverySubmitOverlayState();
}

class _RecoverySubmitOverlayState extends State<RecoverySubmitOverlay>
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
  void didUpdateWidget(covariant RecoverySubmitOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncStateAnimations(widget.state);
    }
  }

  void _syncStateAnimations(RecoveryMotionState state) {
    switch (state) {
      case RecoveryMotionState.loading:
        _failureFadeController.value = 1.0;
        _startLoadingAnimations();
        break;
      case RecoveryMotionState.success:
        _stopLoadingAnimations();
        _startSuccessFlow();
        break;
      case RecoveryMotionState.failure:
        _stopLoadingAnimations();
        _startFailureFlow();
        break;
      case RecoveryMotionState.idle:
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
    // Hold success presentation for 600ms, then trigger exit transition and navigate
    _successHoldTimer = Timer(const Duration(milliseconds: 600), () {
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
    // Hold failure presentation for 650ms, then smoothly fade out overlay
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
    if (widget.state == RecoveryMotionState.idle) {
      return const SizedBox.shrink();
    }

    final isSuccess = widget.state == RecoveryMotionState.success;
    final isFailure = widget.state == RecoveryMotionState.failure;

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
                          // 1. Central Background Circle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            width: (isSuccess || isFailure) ? 96 : 88,
                            height: (isSuccess || isFailure) ? 96 : 88,
                            decoration: BoxDecoration(
                              color: isFailure
                                  ? const Color(0xFF331414)
                                  : isSuccess
                                      ? const Color(0xFF0D631B)
                                      : const Color(0xFF05240C),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isFailure
                                    ? const Color(0xFFE53935)
                                    : isSuccess
                                        ? const Color(0xFF81C784)
                                        : const Color(0xFFFBC02D).withValues(alpha: 0.5),
                                width: 1.6,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isFailure
                                      ? const Color(0xFFE53935).withValues(alpha: 0.35)
                                      : isSuccess
                                          ? const Color(0xFF0D631B).withValues(alpha: 0.4)
                                          : const Color(0xFF0D631B).withValues(alpha: 0.2),
                                  blurRadius: (isSuccess || isFailure) ? 24 : 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),

                          // 2. Rotating Segmented Analysis Ring (fades out on success/failure)
                          AnimatedOpacity(
                            opacity: (isSuccess || isFailure) ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: RotationTransition(
                              turns: _orbitController,
                              child: CustomPaint(
                                painter: _AnalysisRingPainter(),
                                size: const Size(124, 124),
                              ),
                            ),
                          ),

                          // 3. Orbiting Rice Grain Node (fades out on success/failure)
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
                                            .withValues(alpha: 0.5),
                                        blurRadius: 6,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // 4. Center Emblem: Morph from Recovery Emblem -> Checkmark (success) or Error Icon (failure)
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
                                    key: ValueKey('recovery_success_check'),
                                    child: Icon(
                                      Icons.mark_email_read_rounded,
                                      color: Colors.white,
                                      size: 46,
                                    ),
                                  )
                                : isFailure
                                    ? const Center(
                                        key: ValueKey('recovery_failure_icon'),
                                        child: Icon(
                                          Icons.error_outline_rounded,
                                          color: Color(0xFFFF5252),
                                          size: 44,
                                        ),
                                      )
                                    : AnimatedBuilder(
                                        key: const ValueKey('recovery_loading_emblem'),
                                        animation: _pulseController,
                                        builder: (context, child) {
                                          final scale = 0.96 + (0.04 * _pulseController.value);
                                          return Transform.scale(
                                            scale: scale,
                                            child: child,
                                          );
                                        },
                                        child: const RecoveryEmblem(
                                          size: 64,
                                          showOrbit: false,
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
                                  'Link Terkirim!',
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
                                  'Menyiapkan konfirmasi untuk Anda...',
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
                                      'Gagal Mengirim',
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
                                          : 'Gagal mengirim link reset. Silakan coba lagi.',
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
                                      'Mengirim link reset...',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Menyiapkan tautan pemulihan untuk email Anda.',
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

class _AnalysisRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = const Color(0xFFFBC02D).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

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
