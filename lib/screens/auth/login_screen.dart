import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/login/login_background.dart';
import '../../widgets/login/login_submit_overlay.dart';
import '../admin_dashboard_screen.dart';
import '../main_navigation_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Redesigned LoginScreen for Verdant ("Verdant 3D Login Journey").
/// Features:
/// - Opening 3D Brand Intro (emblem + orbiting rice grain -> header transition, single-run)
/// - Staggered 3-group reveal for final form elements
/// - Animated TextFields with pale mint/emerald focus styling (180ms)
/// - AnimatedSwitcher password visibility toggle
/// - Warm rice gold Primary CTA ("Masuk") with micro-compression feedback (scale 0.97)
/// - Translucent emerald Secondary CTA ("Masuk sebagai Tamu", 100% preserved action)
/// - Central Verdant Loader with defocus overlay (senada RegisterScreen)
/// - Success morph to emerald checkmark (triggered ONLY after role resolution)
/// - Automatic failure state (~650ms hold -> smooth fade-out -> return to form)
/// - Complete keyboard UX: PopScope back-dismiss, header back-dismiss, tap-outside dismiss
/// - RepaintBoundary layer isolation & paused ambient sway when keyboard is visible
/// - 100% preservation of all existing auth logic, role detection, validations, and routes
class LoginScreen extends StatefulWidget {
  final AuthService? authService;
  final bool animateIntro;
  final bool animateBackground;

  const LoginScreen({
    super.key,
    this.authService,
    this.animateIntro = true,
    this.animateBackground = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  // Form State & Controllers (100% Preserved)
  bool _obscurePassword = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isEmailFocused = false;
  bool _isPasswordFocused = false;

  // Request & Presentation State
  bool _isLoading = false;
  LoginMotionState _motionState = LoginMotionState.idle;
  String? _errorMessage;

  // Navigation Guard & Resolved Destination
  bool _hasNavigated = false;
  Widget? _resolvedDestination;

  // Button micro-interaction
  bool _isPrimaryPressed = false;

  // 1. Master Entrance Controller (~1150ms staged entrance, single-run)
  late final AnimationController _entranceController;
  late final Animation<double> _introFade;
  late final Animation<double> _introScale;
  late final Animation<double> _introEmblemTranslateY;
  late final Animation<double> _introEmblemScaleDown;
  late final Animation<double> _introEmblemFadeOut;

  // Orbit rotation during intro
  late final Animation<double> _introOrbit;

  // Staggered reveals for final UI
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _group1Fade; // Headline & Subtitle
  late final Animation<Offset> _group1Slide;
  late final Animation<double> _group2Fade; // Form Card
  late final Animation<Offset> _group2Slide;
  late final Animation<double> _group3Fade; // CTA, Divider, Tamu, Register
  late final Animation<Offset> _group3Slide;

  bool _introComplete = false;

  @override
  void initState() {
    super.initState();

    _emailFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isEmailFocused = _emailFocusNode.hasFocus);
      }
    });

    _passwordFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isPasswordFocused = _passwordFocusNode.hasFocus);
      }
    });

    // Master Entrance Controller
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    // Intro Orbit driven by master entrance controller
    _introOrbit = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.70, curve: Curves.linear),
      ),
    );

    // Opening 3D Intro Animations (0 - 450ms)
    _introFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOutCubic),
      ),
    );
    _introScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    // Emblem transition upward & fade-out (500 - 800ms)
    _introEmblemTranslateY = Tween<double>(begin: 0.0, end: -120.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.72, curve: Curves.easeInOutCubic),
      ),
    );
    _introEmblemScaleDown = Tween<double>(begin: 1.0, end: 0.45).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.72, curve: Curves.easeInOutCubic),
      ),
    );
    _introEmblemFadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.60, 0.76, curve: Curves.easeOut),
      ),
    );

    // Header Back button & Header Logo fade (550 - 750ms)
    _headerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.50, 0.70, curve: Curves.easeOut),
      ),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0.0, -0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.50, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    // Group 1: Headline & Subtitle (650 - 900ms)
    _group1Fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.56, 0.78, curve: Curves.easeOut),
      ),
    );
    _group1Slide = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.56, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    // Group 2: Form Card (750 - 1000ms)
    _group2Fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.65, 0.88, curve: Curves.easeOut),
      ),
    );
    _group2Slide = Tween<Offset>(
      begin: const Offset(0.0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.65, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    // Group 3: CTA, Divider, Tamu, Register (850 - 1150ms)
    _group3Fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.74, 1.0, curve: Curves.easeOut),
      ),
    );
    _group3Slide = Tween<Offset>(
      begin: const Offset(0.0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.74, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _introComplete = true;
          });
        }
      }
    });

    if (widget.animateIntro) {
      _entranceController.forward();
    } else {
      // Immediate completion for reduced motion or testing
      _introComplete = true;
      _entranceController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // 100% Preserved Login Validation & Submission Flow
  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // 1. Validation (Sequential SnackBars 100% preserved)
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email tidak boleh kosong.')),
      );
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid.')),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak boleh kosong.')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter.')),
      );
      return;
    }

    // Dismiss active keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _motionState = LoginMotionState.loading;
      _errorMessage = null;
    });

    try {
      final auth = widget.authService ?? AuthService();

      // 2. Real login request
      await auth.loginWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // 3. Resolve role BEFORE entering success state
      final role = await auth.getCurrentUserRole();

      if (!mounted) return;

      final Widget destination = (role == 'admin')
          ? const AdminDashboardScreen()
          : const MainNavigationScreen();

      // Enter SUCCESS state only now that destination is guaranteed resolved
      setState(() {
        _resolvedDestination = destination;
        _motionState = LoginMotionState.success;
      });
    } catch (e) {
      if (!mounted) return;
      final rawError = e.toString().replaceAll('Exception: ', '');
      final errorMsg = rawError.isEmpty
          ? 'Periksa kembali email dan password Anda.'
          : rawError;

      setState(() {
        _errorMessage = errorMsg;
        _motionState = LoginMotionState.failure;
      });

      // Existing error SnackBar preserved
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(rawError),
          backgroundColor: Colors.red.shade800,
        ),
      );
    }
  }

  // Called when success exit animation completes
  void _handleSuccessComplete() {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    if (_resolvedDestination != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => _resolvedDestination!,
        ),
      );
    }
  }

  // Called when failure presentation completes (~650ms hold -> fade-out)
  void _handleFailureComplete() {
    if (!mounted) return;
    setState(() {
      _motionState = LoginMotionState.idle;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardVisible = bottomInset > 0;

    // Accessibility: skip intro if animations are disabled at the system level
    if (MediaQuery.of(context).disableAnimations && !_introComplete) {
      _introComplete = true;
      _entranceController.value = 1.0;
    }

    return PopScope(
      canPop: !keyboardVisible,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && keyboardVisible) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: Scaffold(
        body: LoginBackground(
          animate: widget.animateBackground,
          pauseMicroMotion: keyboardVisible,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Main Login Form Layout
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                },
                child: SafeArea(
                  child: AbsorbPointer(
                    absorbing: _isLoading,
                    child: AnimatedScale(
                      scale: _isLoading ? 0.985 : 1.0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeInOut,
                      child: AnimatedOpacity(
                        opacity: _isLoading ? 0.28 : 1.0,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeInOut,
                        child: Column(
                          children: [
                            // Header: Back button
                            SlideTransition(
                              position: _headerSlide,
                              child: FadeTransition(
                                opacity: _headerFade,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: 12.0,
                                    left: 8.0,
                                    right: 8.0,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: IconButton(
                                      onPressed: () {
                                        if (keyboardVisible) {
                                          FocusManager.instance.primaryFocus?.unfocus();
                                        } else {
                                          Navigator.maybePop(context);
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Scrollable Form Content
                            Expanded(
                              child: SingleChildScrollView(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 8),

                                    // Top Center Circular Emblem (revealed in header)
                                    SlideTransition(
                                      position: _headerSlide,
                                      child: FadeTransition(
                                        opacity: _headerFade,
                                        child: _buildHeaderLogo(),
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    // GROUP 1: Headline & Subtitle
                                    SlideTransition(
                                      position: _group1Slide,
                                      child: FadeTransition(
                                        opacity: _group1Fade,
                                        child: Column(
                                          children: [
                                            const Text(
                                              'Sistem Pakar Padi\nUnggul',
                                              style: TextStyle(
                                                fontFamily: 'Plus Jakarta Sans',
                                                fontWeight: FontWeight.bold,
                                                fontSize: 28,
                                                color: Colors.white,
                                                letterSpacing: -0.5,
                                                height: 1.15,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 10),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16.0,
                                              ),
                                              child: Text(
                                                'Masuk ke akun Anda untuk melanjutkan ke solusi pertanian yang lebih cerdas.',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 13.5,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.85),
                                                  height: 1.45,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 28),

                                    // GROUP 2: Login Card (Email, Password, Lupa Password)
                                    SlideTransition(
                                      position: _group2Slide,
                                      child: FadeTransition(
                                        opacity: _group2Fade,
                                        child: Container(
                                          padding: const EdgeInsets.all(22),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF04270D)
                                                .withValues(alpha: 0.88),
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            border: Border.all(
                                              color: const Color(0xFF1B6B2E)
                                                  .withValues(alpha: 0.35),
                                              width: 1.2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.28),
                                                blurRadius: 28,
                                                offset: const Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Masuk ke Akun Anda',
                                                style: TextStyle(
                                                  fontFamily:
                                                      'Plus Jakarta Sans',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 19,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 20),

                                              // Email Field
                                              _buildEmailField(),

                                              const SizedBox(height: 16),

                                              // Password Field
                                              _buildPasswordField(),

                                              const SizedBox(height: 12),

                                              // Lupa Password Link (100% Preserved Action)
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: TextButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            const ForgotPasswordScreen(),
                                                      ),
                                                    );
                                                  },
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 4,
                                                      horizontal: 4,
                                                    ),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    foregroundColor:
                                                        const Color(0xFFFBC02D),
                                                  ),
                                                  child: const Text(
                                                    'Lupa Password?',
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13.5,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    // GROUP 3: Primary CTA, Divider, Tamu, Register
                                    SlideTransition(
                                      position: _group3Slide,
                                      child: FadeTransition(
                                        opacity: _group3Fade,
                                        child: Column(
                                          children: [
                                            // Primary Button "Masuk" with micro-compression feedback
                                            _buildPrimaryCta(),

                                            // Divider "atau"
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 14.0,
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Divider(
                                                      color: Colors.white
                                                          .withValues(
                                                              alpha: 0.15),
                                                      thickness: 1,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 14.0,
                                                    ),
                                                    child: Text(
                                                      'atau',
                                                      style: TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontSize: 13,
                                                        color: Colors.white
                                                            .withValues(
                                                                alpha: 0.6),
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Divider(
                                                      color: Colors.white
                                                          .withValues(
                                                              alpha: 0.15),
                                                      thickness: 1,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Secondary CTA "Masuk sebagai Tamu" (100% Preserved Placeholder Action)
                                            _buildGuestButton(),

                                            const SizedBox(height: 24),

                                            // Footer "Belum punya akun? Daftar" (100% Preserved Route)
                                            Wrap(
                                              alignment: WrapAlignment.center,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Text(
                                                  'Belum punya akun?',
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 14,
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.85),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pushReplacement(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            const RegisterScreen(),
                                                      ),
                                                    );
                                                  },
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 4,
                                                      vertical: 4,
                                                    ),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    foregroundColor:
                                                        const Color(0xFFFBC02D),
                                                  ),
                                                  child: const Text(
                                                    'Daftar',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'Plus Jakarta Sans',
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 24),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Opening 3D Intro Temporary Overlay (Center emblem + orbiting rice grain -> header)
              if (!_introComplete)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _introEmblemFadeOut.value,
                          child: Transform.translate(
                            offset: Offset(0, _introEmblemTranslateY.value),
                            child: Transform.scale(
                              scale: _introScale.value *
                                  _introEmblemScaleDown.value,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 140,
                              height: 140,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Glowing background halo
                                  Container(
                                    width: 110,
                                    height: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(0xFF1B8A3C)
                                              .withValues(alpha: 0.45),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Orbiting rice grain node
                                  RotationTransition(
                                    turns: _introOrbit,
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Container(
                                        width: 12,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFBC02D),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFBC02D)
                                                  .withValues(alpha: 0.6),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Central Shield Emblem Container
                                  Container(
                                    width: 88,
                                    height: 88,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF093E17),
                                      border: Border.all(
                                        color: const Color(0xFF4CAF50)
                                            .withValues(alpha: 0.6),
                                        width: 2.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.35),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(16.0),
                                    child: Image.asset(
                                      'assets/icons/app_icon.png',
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                        Icons.eco_rounded,
                                        color: Color(0xFF81C784),
                                        size: 44,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            FadeTransition(
                              opacity: _introFade,
                              child: const Column(
                                children: [
                                  Text(
                                    'Verdant',
                                    style: TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 26,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Teknologi untuk Pertanian yang Lebih Baik',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      color: Color(0xFF81C784),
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

              // 3. Unified Submit Overlay (Central Loader, Success Morph, Failure State)
              LoginSubmitOverlay(
                state: _motionState,
                errorMessage: _errorMessage,
                onSuccessComplete: _handleSuccessComplete,
                onFailureComplete: _handleFailureComplete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header circular Verdant emblem
  Widget _buildHeaderLogo() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFF073812),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 6),
            blurRadius: 14,
          ),
        ],
      ),
      padding: const EdgeInsets.all(10.0),
      child: Image.asset(
        'assets/icons/app_icon.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.eco_rounded,
          color: Color(0xFF81C784),
          size: 28,
        ),
      ),
    );
  }

  // Animated Email Text Field (180ms smooth focus transition)
  Widget _buildEmailField() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _isEmailFocused
            ? const Color(0xFFEDF8EF)
            : const Color(0xFFF3F5F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _isEmailFocused
              ? const Color(0xFF0D631B)
              : const Color(0xFFD2DAD3),
          width: _isEmailFocused ? 1.5 : 1.0,
        ),
        boxShadow: _isEmailFocused
            ? [
                BoxShadow(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: _emailController,
        focusNode: _emailFocusNode,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(
          color: Color(0xFF142018),
          fontSize: 15,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: 'Email',
          hintStyle: TextStyle(
            color: const Color(0xFF142018).withValues(alpha: 0.45),
            fontFamily: 'Inter',
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.email_outlined,
            color: _isEmailFocused
                ? const Color(0xFF0D631B)
                : const Color(0xFF68746B),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // Animated Password Text Field with AnimatedSwitcher for visibility toggle
  Widget _buildPasswordField() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _isPasswordFocused
            ? const Color(0xFFEDF8EF)
            : const Color(0xFFF3F5F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _isPasswordFocused
              ? const Color(0xFF0D631B)
              : const Color(0xFFD2DAD3),
          width: _isPasswordFocused ? 1.5 : 1.0,
        ),
        boxShadow: _isPasswordFocused
            ? [
                BoxShadow(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: _passwordController,
        focusNode: _passwordFocusNode,
        obscureText: _obscurePassword,
        style: const TextStyle(
          color: Color(0xFF142018),
          fontSize: 15,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: 'Password',
          hintStyle: TextStyle(
            color: const Color(0xFF142018).withValues(alpha: 0.45),
            fontFamily: 'Inter',
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.lock_outline_rounded,
            color: _isPasswordFocused
                ? const Color(0xFF0D631B)
                : const Color(0xFF68746B),
            size: 20,
          ),
          suffixIcon: IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                key: ValueKey<bool>(_obscurePassword),
                color: _isPasswordFocused
                    ? const Color(0xFF0D631B)
                    : const Color(0xFF68746B),
                size: 20,
              ),
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // Primary CTA "Masuk" with warm rice gold & micro-compression feedback
  Widget _buildPrimaryCta() {
    return GestureDetector(
      onTapDown: (_) {
        if (!_isLoading) {
          setState(() => _isPrimaryPressed = true);
        }
      },
      onTapUp: (_) {
        if (_isPrimaryPressed) {
          setState(() => _isPrimaryPressed = false);
        }
      },
      onTapCancel: () {
        if (_isPrimaryPressed) {
          setState(() => _isPrimaryPressed = false);
        }
      },
      child: AnimatedScale(
        scale: _isPrimaryPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBC02D),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.3),
            ),
            child: const Text(
              'Masuk',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16.5,
                color: Color(0xFF142018),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Secondary CTA "Masuk sebagai Tamu" (Outlined / translucent emerald)
  Widget _buildGuestButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(
          Icons.account_circle_outlined,
          color: Colors.white.withValues(alpha: 0.9),
          size: 20,
        ),
        label: const Text(
          'Masuk sebagai Tamu',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
            color: Colors.white,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF052A0E).withValues(alpha: 0.55),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
