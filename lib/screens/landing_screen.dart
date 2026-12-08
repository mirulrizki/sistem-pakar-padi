import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';

/// Redesigned Landing / Welcome Gateway for Verdant ("Verdant 3D Agricultural Welcome").
/// Features:
/// - Exact match to approved 3D visual reference
/// - 3D Verdant Emblem on mossy pedestal surrounded by golden rice stalks and dewy leaves
/// - Deep emerald layered atmospheric environment (#06230C -> #0B4A1D -> #0D631B) with radial light
/// - Pure native Flutter typography ("Sistem Pakar Padi Unggul" and subtitle)
/// - Warm rice gold Primary CTA ("Daftar Sekarang") with micro-compression feedback
/// - Translucent emerald Secondary CTA ("Masuk ke Akun")
/// - Organic floating micro-motion (translateY: ±4dp, 4000ms, easeInOut)
/// - Fast staged reveal (~1.0s) that never artificially blocks user interaction
/// - Isolated via RepaintBoundary for high performance
/// - Adaptive responsive design (no overflow on 360x640, 390x844, 412x915)
/// - Scoped SystemUiOverlayStyle (light icons, transparent status bar)
/// - 100% preservation of existing Register and Login navigation routes
class LandingScreen extends StatefulWidget {
  final bool animate;

  const LandingScreen({
    super.key,
    this.animate = true,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with TickerProviderStateMixin {
  // Navigation guard against rapid double-tapping
  bool _isNavigating = false;

  // Button press state for micro-interactions
  bool _isPrimaryPressed = false;
  bool _isSecondaryPressed = false;

  // 1. Master Entrance Controller (~1000ms staged entrance)
  late final AnimationController _entranceController;
  late final Animation<double> _bgFade;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<double> _headlineFade;
  late final Animation<Offset> _headlineSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _primaryCtaFade;
  late final Animation<Offset> _primaryCtaSlide;
  late final Animation<double> _secondaryCtaFade;
  late final Animation<Offset> _secondaryCtaSlide;

  // 2. Ambient Floating Controller (4000ms organic loop, ±4dp)
  late final AnimationController _floatController;
  late final Animation<double> _floatTranslation;
  late final Animation<double> _floatScale;

  @override
  void initState() {
    super.initState();

    // 1. Entrance timeline: 1000ms
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _bgFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.00, 0.25, curve: Curves.easeIn),
    );

    _heroFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.12, 0.48, curve: Curves.easeOut),
    );
    _heroScale = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.50, curve: Curves.easeOutCubic),
      ),
    );

    _headlineFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 0.65, curve: Curves.easeOut),
    );
    _headlineSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.45, 0.75, curve: Curves.easeOut),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _primaryCtaFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.58, 0.88, curve: Curves.easeOut),
    );
    _primaryCtaSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.58, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _secondaryCtaFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 1.00, curve: Curves.easeOut),
    );
    _secondaryCtaSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.68, 1.00, curve: Curves.easeOutCubic),
      ),
    );

    // 2. Ambient Floating Controller
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _floatTranslation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _floatScale = Tween<double>(begin: 0.996, end: 1.004).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    if (widget.animate) {
      _entranceController.forward();
      _floatController.repeat(reverse: true);
    } else {
      _entranceController.value = 1.0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion accessibility check
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _entranceController.value = 1.0;
      _floatController.stop();
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // 100% Preserved Existing Navigation to RegisterScreen
  void _handleRegisterNavigation() async {
    if (_isNavigating) return;
    _isNavigating = true;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );

    if (mounted) {
      setState(() {
        _isNavigating = false;
        _isPrimaryPressed = false;
      });
    }
  }

  // 100% Preserved Existing Navigation to LoginScreen
  void _handleLoginNavigation() async {
    if (_isNavigating) return;
    _isNavigating = true;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );

    if (mounted) {
      setState(() {
        _isNavigating = false;
        _isSecondaryPressed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF06230C),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF06230C),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final screenWidth = constraints.maxWidth;

            // Compact screen adaptations (e.g. 360x640)
            final isCompact = screenHeight < 680;
            final isSmallWidth = screenWidth < 380;

            // Dynamic Hero sizing: comfortable bounds that never dominate excessively
            final heroHeight = isCompact
                ? (screenHeight * 0.32).clamp(180.0, 220.0)
                : (screenHeight * 0.36).clamp(230.0, 310.0);

            // Spacings tuned to prevent overflow while preserving generous breathing room
            final topSpacing = isCompact ? 10.0 : 20.0;
            final heroBottomSpacing = isCompact ? 14.0 : 22.0;
            final textGap = isCompact ? 8.0 : 12.0;
            final ctaTopSpacing = isCompact ? 20.0 : 32.0;
            final ctaGap = isCompact ? 10.0 : 14.0;
            final bottomSpacing = isCompact ? 18.0 : 28.0;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Layered Deep Emerald Environment Backdrop
                FadeTransition(
                  opacity: _bgFade,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF0A3D18),
                          Color(0xFF0D5422),
                          Color(0xFF0B4A1D),
                          Color(0xFF072C10),
                          Color(0xFF06230C),
                        ],
                        stops: [0.0, 0.22, 0.48, 0.78, 1.0],
                      ),
                    ),
                  ),
                ),

                // 2. Soft Ambient Radial Light Centered Behind Hero
                Positioned(
                  top: topSpacing + 10,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        width: screenWidth * 0.85,
                        height: heroHeight * 1.15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF229346).withValues(alpha: 0.32),
                              const Color(0xFF167A3F).withValues(alpha: 0.16),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Subtle Foreground Foliage Overlay for Depth
                Positioned(
                  bottom: -20,
                  right: -30,
                  width: 180,
                  height: 220,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.04,
                      child: Transform.rotate(
                        angle: -0.3,
                        child: const Icon(
                          Icons.eco_rounded,
                          size: 200,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                // 4. Main Responsive Content Layer
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallWidth ? 20.0 : 28.0,
                    ),
                    child: SingleChildScrollView(
                      physics: isCompact
                          ? const ClampingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: screenHeight -
                              MediaQuery.of(context).padding.top -
                              MediaQuery.of(context).padding.bottom,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: topSpacing),

                              // Hero 3D Section with Organic Floating Micro-Motion
                              Center(
                                child: RepaintBoundary(
                                  child: FadeTransition(
                                    opacity: _heroFade,
                                    child: ScaleTransition(
                                      scale: _heroScale,
                                      child: AnimatedBuilder(
                                        animation: _floatController,
                                        builder: (context, child) {
                                          return Transform.translate(
                                            offset: Offset(
                                              0,
                                              _floatTranslation.value,
                                            ),
                                            child: Transform.scale(
                                              scale: _floatScale.value,
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: SizedBox(
                                          height: heroHeight,
                                          child: Image.asset(
                                            'assets/landing/landing_hero_3d.png',
                                            fit: BoxFit.contain,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    _buildHeroFallback(
                                              heroHeight,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: heroBottomSpacing),
                              const Spacer(),

                              // Typography: Headline ("Sistem Pakar Padi Unggul")
                              SlideTransition(
                                position: _headlineSlide,
                                child: FadeTransition(
                                  opacity: _headlineFade,
                                  child: Text(
                                    'Sistem Pakar\nPadi Unggul',
                                    style: TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      fontWeight: FontWeight.w800,
                                      fontSize: isCompact
                                          ? 28
                                          : (isSmallWidth ? 30 : 34),
                                      color: Colors.white,
                                      height: 1.12,
                                      letterSpacing: -0.6,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.35),
                                          offset: const Offset(0, 2),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: textGap),

                              // Typography: Subtitle
                              SlideTransition(
                                position: _subtitleSlide,
                                child: FadeTransition(
                                  opacity: _subtitleFade,
                                  child: Text(
                                    'Solusi cerdas untuk diagnosa penyakit padi yang cepat dan akurat.',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                      fontSize: isCompact ? 14 : 15,
                                      color: const Color(0xFFD5E8D8),
                                      height: 1.45,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: ctaTopSpacing),

                              // Primary CTA Button: "Daftar Sekarang" (Warm Rice Gold)
                              SlideTransition(
                                position: _primaryCtaSlide,
                                child: FadeTransition(
                                  opacity: _primaryCtaFade,
                                  child: GestureDetector(
                                    onTapDown: (_) => setState(() {
                                      _isPrimaryPressed = true;
                                    }),
                                    onTapUp: (_) {
                                      setState(() {
                                        _isPrimaryPressed = false;
                                      });
                                      _handleRegisterNavigation();
                                    },
                                    onTapCancel: () => setState(() {
                                      _isPrimaryPressed = false;
                                    }),
                                    child: AnimatedScale(
                                      scale: _isPrimaryPressed ? 0.97 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 120,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: Container(
                                        width: double.infinity,
                                        height: isCompact ? 50 : 54,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0xFFFCD566),
                                              Color(0xFFF5C037),
                                              Color(0xFFE5A820),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFE5A820)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 16,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Daftar Sekarang',
                                              style: TextStyle(
                                                fontFamily: 'Plus Jakarta Sans',
                                                fontWeight: FontWeight.bold,
                                                fontSize: isCompact ? 15 : 16,
                                                color: const Color(0xFF142018),
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Color(0xFF142018),
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: ctaGap),

                              // Secondary CTA Button: "Masuk ke Akun" (Translucent Deep Emerald)
                              SlideTransition(
                                position: _secondaryCtaSlide,
                                child: FadeTransition(
                                  opacity: _secondaryCtaFade,
                                  child: GestureDetector(
                                    onTapDown: (_) => setState(() {
                                      _isSecondaryPressed = true;
                                    }),
                                    onTapUp: (_) {
                                      setState(() {
                                        _isSecondaryPressed = false;
                                      });
                                      _handleLoginNavigation();
                                    },
                                    onTapCancel: () => setState(() {
                                      _isSecondaryPressed = false;
                                    }),
                                    child: AnimatedScale(
                                      scale: _isSecondaryPressed ? 0.97 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 120,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: Container(
                                        width: double.infinity,
                                        height: isCompact ? 50 : 54,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.05),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.32),
                                            width: 1.2,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Masuk ke Akun',
                                          style: TextStyle(
                                            fontFamily: 'Plus Jakarta Sans',
                                            fontWeight: FontWeight.w600,
                                            fontSize: isCompact ? 15 : 16,
                                            color: Colors.white,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: bottomSpacing),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Graceful Fallback for Hero in Offline or Headless Testing Environments
  Widget _buildHeroFallback(double height) {
    return Container(
      width: height * 0.9,
      height: height,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: height * 0.62,
            height: height * 0.62,
            decoration: BoxDecoration(
              color: const Color(0xFF0D631B),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: const Color(0xFF55C777),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.4),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20.0),
            child: Image.asset(
              'assets/icons/app_icon.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.eco_rounded,
                color: Color(0xFFF5C037),
                size: 54,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: height * 0.72,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF0B3A16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF1E6C32),
                width: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
