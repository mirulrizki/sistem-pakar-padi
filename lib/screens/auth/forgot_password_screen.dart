import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/recovery/recovery_background.dart';
import '../../widgets/recovery/recovery_emblem.dart';
import '../../widgets/recovery/recovery_submit_overlay.dart';
import 'check_email_screen.dart';
import 'login_screen.dart';

/// Redesigned ForgotPasswordScreen for Verdant ("Verdant Password Recovery Journey").
/// Features:
/// - Exact visual consistency with Verdant Deep Emerald Auth System (Login & Register)
/// - Opening staged entrance motion (~1000ms, single-run)
/// - Branded Verdant Recovery Emblem with orbiting rice grain
/// - Defocus effect on form during submission (opacity 0.28, scale 0.985)
/// - Separation of request state (_isSubmitting) and presentation state (_motionState)
/// - Central Verdant Loader with real async binding (no fake timers)
/// - Seamless success transition: morph to "Link Terkirim!" -> pushReplacement CheckEmailScreen (zero flicker)
/// - Automatic failure state with existing error message (~650ms hold -> smooth fade-out -> return to form)
/// - Complete keyboard UX: PopScope back-dismiss, header back-dismiss, tap-outside dismiss
/// - 100% preservation of all existing auth logic, validations, and routes
class ForgotPasswordScreen extends StatefulWidget {
  final AuthService? authService;
  final bool animateIntro;
  final bool animateBackground;

  const ForgotPasswordScreen({
    super.key,
    this.authService,
    this.animateIntro = true,
    this.animateBackground = false,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();

  bool _isEmailFocused = false;
  bool _isCtaPressed = false;

  // Request & Presentation State (Strictly Separated)
  bool _isSubmitting = false;
  RecoveryMotionState _motionState = RecoveryMotionState.idle;
  String? _errorMessage;

  // 1. Master Entrance Controller (~1100ms staged entrance, single-run)
  late final AnimationController _entranceController;
  late final Animation<double> _introOrbitController;

  // Staged entrance animations
  late final Animation<double> _bgFade;
  late final Animation<double> _emblemFade;
  late final Animation<double> _emblemScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _footerFade;
  late final Animation<Offset> _footerSlide;

  bool _isIntroComplete = false;

  AuthService get _effectiveAuthService => widget.authService ?? AuthService();

  @override
  void initState() {
    super.initState();

    _emailFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isEmailFocused = _emailFocusNode.hasFocus);
      }
    });

    // Master timeline: 1100ms
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // Orbit controller for intro
    _introOrbitController = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.90, curve: Curves.linear),
      ),
    );

    // Staged entrance:
    // 0 - 250ms: background reveal
    _bgFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.00, 0.25, curve: Curves.easeOut),
      ),
    );

    // 120 - 450ms: emblem reveal & scale
    _emblemFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _emblemScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.45, curve: Curves.easeOutBack),
      ),
    );

    // 400 - 750ms: headline & subtitle reveal
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.38, 0.70, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.38, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    // 550 - 900ms: form card reveal
    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.50, 0.85, curve: Curves.easeOut),
      ),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.50, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    // 750 - 1050ms: CTA and footer reveal
    _footerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.70, 1.00, curve: Curves.easeOut),
      ),
    );
    _footerSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.70, 1.00, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) setState(() => _isIntroComplete = true);
      }
    });

    if (widget.animateIntro) {
      _entranceController.forward();
    } else {
      _entranceController.value = 1.0;
      _isIntroComplete = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _handleReset() async {
    // Prevent race conditions and duplicate submit
    if (_isSubmitting) return;

    // Unfocus keyboard before initiating request
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    // Preserved validation 1: Empty check
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email tidak boleh kosong.')),
      );
      return;
    }

    // Preserved validation 2: Regex check
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid.')),
      );
      return;
    }

    // Lock interactions and activate central loader presentation
    setState(() {
      _isSubmitting = true;
      _motionState = RecoveryMotionState.loading;
      _errorMessage = null;
    });

    try {
      // Real reset request using effective AuthService
      await _effectiveAuthService.sendPasswordResetEmail(email);

      if (mounted) {
        // Keep _isSubmitting = true to prevent form flickering back!
        setState(() {
          _motionState = RecoveryMotionState.success;
        });
      }
    } catch (e) {
      if (mounted) {
        final errorText = e.toString().replaceAll('Exception: ', '');
        setState(() {
          _errorMessage = errorText;
          _motionState = RecoveryMotionState.failure;
        });

        // Preserved error SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  void _onSuccessTransitionComplete() {
    if (!mounted) return;
    final email = _emailController.text.trim();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CheckEmailScreen(
          email: email,
          authService: widget.authService,
          animateBackground: widget.animateBackground,
        ),
      ),
    );
  }

  void _onFailureDismissComplete() {
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _motionState = RecoveryMotionState.idle;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Reduced motion support
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations && !_isIntroComplete) {
      _entranceController.value = 1.0;
      _isIntroComplete = true;
    }

    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 80;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Lock system back during active submission
        if (_isSubmitting) return;

        // If keyboard is open, dismiss keyboard first
        if (FocusScope.of(context).hasFocus) {
          FocusScope.of(context).unfocus();
          return;
        }

        // If keyboard is closed, pop route
        Navigator.maybePop(context);
      },
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: RecoveryBackground(
            animate: widget.animateBackground && !_isSubmitting,
            pauseMicroMotion: isKeyboardVisible || _isSubmitting,
            child: Stack(
              children: [
                SafeArea(
                  child: Column(
                    children: [
                      // Header App Bar (Account Recovery)
                      _buildHeaderAppBar(),

                      // Scrollable Form Body
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            scale: _isSubmitting ? 0.985 : 1.0,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              opacity: _isSubmitting ? 0.28 : 1.0,
                              child: AbsorbPointer(
                                absorbing: _isSubmitting,
                                child: Column(
                                  children: [
                                    const SizedBox(height: 12),

                                    // Top Recovery Emblem
                                    _buildTopEmblem(),
                                    const SizedBox(height: 20),

                                    // Headline & Subtitle
                                    _buildTitleAndSubtitle(),
                                    const SizedBox(height: 28),

                                    // Form Card
                                    _buildFormCard(),
                                    const SizedBox(height: 24),

                                    // Footer Actions
                                    _buildFooterAction(),
                                    const SizedBox(height: 32),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Submit Overlay (Central Loader, Success Morph, Failure State)
                RecoverySubmitOverlay(
                  state: _motionState,
                  errorMessage: _errorMessage,
                  onSuccessComplete: _onSuccessTransitionComplete,
                  onFailureComplete: _onFailureDismissComplete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAppBar() {
    return FadeTransition(
      opacity: _bgFade,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            IconButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      if (FocusScope.of(context).hasFocus) {
                        FocusScope.of(context).unfocus();
                      } else {
                        Navigator.pop(context);
                      }
                    },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Account Recovery',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildTopEmblem() {
    return FadeTransition(
      opacity: _emblemFade,
      child: ScaleTransition(
        scale: _emblemScale,
        child: RecoveryEmblem(
          size: 76,
          showOrbit: true,
          orbitAnimation: _introOrbitController,
        ),
      ),
    );
  }

  Widget _buildTitleAndSubtitle() {
    return FadeTransition(
      opacity: _titleFade,
      child: SlideTransition(
        position: _titleSlide,
        child: Column(
          children: [
            const Text(
              'Lupa Password?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 30,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Masukkan email Anda untuk menerima link reset password.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.88),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return FadeTransition(
      opacity: _cardFade,
      child: SlideTransition(
        position: _cardSlide,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF04270D),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.09),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: const Color(0xFF0D631B).withValues(alpha: 0.15),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Email Input Field
              _buildEmailField(),
              const SizedBox(height: 18),

              // Preserved Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF81C784).withValues(alpha: 0.25),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFBC02D),
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Link reset password akan dikirim ke alamat email yang terdaftar pada akun Anda.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button (CTA: Kirim Link Reset)
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            'Email',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: _isEmailFocused
                ? const Color(0xFFEDF8EF)
                : const Color(0xFFE8E8E8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isEmailFocused
                  ? const Color(0xFF0D631B)
                  : Colors.transparent,
              width: 1.6,
            ),
            boxShadow: _isEmailFocused
                ? [
                    BoxShadow(
                      color: const Color(0xFF0D631B).withValues(alpha: 0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: TextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: Color(0xFF142018),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Masukkan email Anda',
              hintStyle: TextStyle(
                fontFamily: 'Inter',
                color: const Color(0xFF1A1C1C).withValues(alpha: 0.5),
                fontSize: 15,
              ),
              prefixIcon: Icon(
                Icons.mail_outline_rounded,
                color: _isEmailFocused
                    ? const Color(0xFF0D631B)
                    : const Color(0xFF1A1C1C).withValues(alpha: 0.65),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTapDown: _isSubmitting ? null : (_) => setState(() => _isCtaPressed = true),
      onTapUp: _isSubmitting ? null : (_) => setState(() => _isCtaPressed = false),
      onTapCancel: _isSubmitting ? null : () => setState(() => _isCtaPressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _isCtaPressed ? 0.97 : 1.0,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _handleReset,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBC02D),
              foregroundColor: const Color(0xFF142018),
              disabledBackgroundColor: const Color(0xFFFBC02D).withValues(alpha: 0.6),
              elevation: 6,
              shadowColor: const Color(0xFFFBC02D).withValues(alpha: 0.35),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Kirim Link Reset',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF142018),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF142018),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterAction() {
    return FadeTransition(
      opacity: _footerFade,
      child: SlideTransition(
        position: _footerSlide,
        child: TextButton.icon(
          onPressed: _isSubmitting
              ? null
              : () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFFFBC02D),
            size: 20,
          ),
          label: const Text(
            'Kembali ke Login',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFFFBC02D),
            ),
          ),
        ),
      ),
    );
  }
}
