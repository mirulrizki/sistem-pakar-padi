import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../widgets/splash/animated_verdant_logo.dart';
import '../widgets/splash/rice_loading_indicator.dart';
import '../widgets/splash/splash_background.dart';
import 'admin_dashboard_screen.dart';
import 'landing_screen.dart';
import 'main_navigation_screen.dart';

/// Final Animated Splash Screen for Verdant.
/// Faithfully reproduces the visual reference design with native Flutter animations:
/// - Smooth emerald background, scenery, and dynamic translucent curves
/// - Glassmorphic logo container with soft border highlight, glint sweep, and pulse
/// - Exact typography with staggered fade & slide entrance
/// - Golden rice grain loading indicator (0% -> 100%) with trailing pulse dots
/// - Exact footer "WALAWE EXPEDITION" with accent underline
/// - 100% preservation of existing Firebase Authentication & Role-based routing
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Master Animation Controller for the entire splash sequence (~5.0 seconds)
  late final AnimationController _masterController;

  // Secondary Controller for cyclic subtle ambient motion (dots, shimmer, sway)
  late final AnimationController _ambientController;

  // Staggered Animations derived from master controller
  late final Animation<double> _bgFadeAnimation;
  late final Animation<double> _logoEntranceAnimation;
  late final Animation<double> _logoShineAnimation;
  late final Animation<double> _titleFadeAnimation;
  late final Animation<double> _titleSlideAnimation;
  late final Animation<double> _subtitleFadeAnimation;
  late final Animation<double> _subtitleSlideAnimation;
  late final Animation<double> _loadingProgressAnimation;
  late final Animation<double> _finishPulseAnimation;
  late final Animation<double> _footerFadeAnimation;

  // Failsafe guard against double-navigation
  bool _hasNavigated = false;
  Timer? _failsafeTimer;

  @override
  void initState() {
    super.initState();

    // 1. Configure immersive System UI
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF06230C),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );

    // 2. Initialize Controllers
    // Master timeline total duration: 5000 ms (5.0 seconds)
    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );

    // Cyclic ambient controller for continuous organic life (sway, dot pulse)
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    // 3. Define Staggered Curves along the 5000ms Timeline

    // 0.00 - 0.60s (0.00 -> 0.12): Background fade in
    _bgFadeAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.00, 0.12, curve: Curves.easeIn),
    );

    // 0.35 - 1.20s (0.07 -> 0.24): Logo scale + opacity entrance
    _logoEntranceAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.07, 0.24, curve: Curves.easeOutBack),
    );

    // 0.80 - 1.60s (0.16 -> 0.32): Diagonal glass shine sweep across logo
    _logoShineAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.16, 0.32, curve: Curves.easeInOut),
    );

    // 1.00 - 1.80s (0.20 -> 0.36): Title fade + slide up
    _titleFadeAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.20, 0.36, curve: Curves.easeOut),
    );
    _titleSlideAnimation = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.20, 0.36, curve: Curves.easeOutCubic),
      ),
    );

    // 1.60 - 2.30s (0.32 -> 0.46): Subtitle fade + subtle slide
    _subtitleFadeAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.32, 0.46, curve: Curves.easeOut),
    );
    _subtitleSlideAnimation = Tween<double>(begin: 12.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.32, 0.46, curve: Curves.easeOutCubic),
      ),
    );

    // 2.10 - 4.70s (0.42 -> 0.94): Rice loading progress 0% -> 100%
    _loadingProgressAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.42, 0.94, curve: Curves.easeInOutCubic),
    );

    // 0.60 - 1.20s (0.12 -> 0.24): Footer fade in early and remain steady
    _footerFadeAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.12, 0.24, curve: Curves.easeIn),
    );

    // 4.70 - 5.00s (0.94 -> 1.00): Completion pulse on logo
    _finishPulseAnimation = CurvedAnimation(
      parent: _masterController,
      curve: const Interval(0.94, 1.00, curve: Curves.easeInOut),
    );

    // 4. Listen to Master Controller completion to trigger existing routing
    _masterController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });

    // 5. Start animation
    _masterController.forward();

    // 6. Failsafe timer (6.0 seconds maximum) in case controller stalls
    _failsafeTimer = Timer(const Duration(milliseconds: 6000), () {
      _navigateNext();
    });
  }

  /// Preserved 100% exact routing logic from existing splash screen.
  /// Checks Firebase Auth session, user role in Firestore, and navigates accordingly.
  Future<void> _navigateNext() async {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    try {
      if (AuthService().currentUser != null) {
        final role = await AuthService().getCurrentUserRole();
        if (!mounted) return;

        if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainNavigationScreen(),
            ),
          );
        }
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LandingScreen()),
        );
      }
    } catch (_) {
      // Fallback navigation if any network/auth query fails
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LandingScreen()),
      );
    }
  }

  @override
  void dispose() {
    _failsafeTimer?.cancel();
    _masterController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06230C),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = constraints.maxHeight;
          final screenWidth = constraints.maxWidth;

          // Adaptive responsive dimensions based on screen height
          final isCompact = screenHeight < 680;
          final logoSize = isCompact ? 104.0 : (screenWidth < 380 ? 114.0 : 124.0);
          final titleFontSize = isCompact ? 28.0 : (screenWidth < 380 ? 32.0 : 35.0);
          final subtitleFontSize = isCompact ? 14.5 : 16.5;
          final topSpacing = isCompact ? 32.0 : (screenHeight * 0.11);
          final gapLogoTitle = isCompact ? 24.0 : 36.0;
          final gapTitleSubtitle = isCompact ? 12.0 : 16.0;
          final gapSubtitleLoading = isCompact ? 32.0 : 48.0;

          return Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              // 1. Dynamic Background with Emerald Gradient, Scenery, and Curved Layers
              FadeTransition(
                opacity: _bgFadeAnimation,
                child: SplashBackground(
                  motionAnimation: _masterController,
                ),
              ),

              // 2. Central Branding Content Cluster
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    children: [
                      SizedBox(height: topSpacing),

                      // Logo Badge inside Glass Container
                      AnimatedVerdantLogo(
                        size: logoSize,
                        entranceAnimation: _logoEntranceAnimation,
                        shineAnimation: _logoShineAnimation,
                        pulseAnimation: _finishPulseAnimation,
                      ),

                      SizedBox(height: gapLogoTitle),

                      // Exact Title with Staggered Fade & Slide Up
                      AnimatedBuilder(
                        animation: _titleFadeAnimation,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _titleFadeAnimation.value,
                            child: Transform.translate(
                              offset: Offset(0, _titleSlideAnimation.value),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          'Sistem Pakar\nDiagnosa Penyakit\nTanaman Padi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.w800,
                            fontSize: titleFontSize,
                            color: Colors.white,
                            height: 1.15,
                            letterSpacing: -0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                offset: const Offset(0, 3),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: gapTitleSubtitle),

                      // Exact Editorial Subtitle
                      AnimatedBuilder(
                        animation: _subtitleFadeAnimation,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _subtitleFadeAnimation.value,
                            child: Transform.translate(
                              offset: Offset(0, _subtitleSlideAnimation.value),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          'Cerdas, Akurat, dan Berkelanjutan\nuntuk Petani Indonesia',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: subtitleFontSize,
                            color: const Color(0xFFCDEFD5), // Soft mint-white
                            height: 1.35,
                            letterSpacing: 0.1,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.40),
                                offset: const Offset(0, 2),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: gapSubtitleLoading),

                      // Horizontal Rice Progress Loading Indicator
                      RiceLoadingIndicator(
                        width: math.min(screenWidth * 0.58, 220.0),
                        progressAnimation: _loadingProgressAnimation,
                        pulseAnimation: _ambientController,
                      ),

                      const Spacer(),

                      // Exact Footer "WALAWE EXPEDITION"
                      FadeTransition(
                        opacity: _footerFadeAnimation,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'WALAWE EXPEDITION',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: isCompact ? 12.0 : 13.5,
                                color: Colors.white.withValues(alpha: 0.75),
                                letterSpacing: 3.2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    offset: const Offset(0, 2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 32,
                              height: 2,
                              decoration: BoxDecoration(
                                color: const Color(0xFF67D480).withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: isCompact ? 16.0 : 28.0),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
