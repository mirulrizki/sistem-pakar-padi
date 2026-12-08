import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/recovery/recovery_background.dart';
import '../../widgets/recovery/recovery_emblem.dart';
import 'login_screen.dart';

/// Redesigned CheckEmailScreen for Verdant ("Verdant Password Recovery Journey").
/// Features:
/// - Exact visual consistency with Verdant Deep Emerald Auth System
/// - Smooth entrance animation (fade + slide up of card and actions)
/// - Branded Hero Recovery Emblem (delivered state with checkmark)
/// - Dynamic user email highlight from state (never hardcoded)
/// - Preserved 100% "Buka Email" CTA behavior (SnackBar + delayed Login navigation)
/// - Preserved 100% static, non-interactive "Kirim ulang" text (visual emphasis only)
/// - Preserved 100% "Kembali ke Login" navigation route
/// - SingleChildScrollView responsive layout (zero overflow on 360x640, 390x844, 412x915)
/// - Reduced motion support
class CheckEmailScreen extends StatefulWidget {
  final String? email;
  final AuthService? authService;
  final bool animateEntrance;
  final bool animateBackground;

  const CheckEmailScreen({
    super.key,
    this.email,
    this.authService,
    this.animateEntrance = true,
    this.animateBackground = false,
  });

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _footerFade;

  bool _isBukaEmailPressed = false;
  bool _isIntroComplete = false;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.00, 0.70, curve: Curves.easeOut),
      ),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.00, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.40, 1.00, curve: Curves.easeOut),
      ),
    );

    if (widget.animateEntrance) {
      _entranceController.forward().then((_) {
        if (mounted) setState(() => _isIntroComplete = true);
      });
    } else {
      _entranceController.value = 1.0;
      _isIntroComplete = true;
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _handleBukaEmail() {
    // 100% PRESERVED existing behavior: SnackBar simulation then navigate to LoginScreen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Membuka aplikasi email...'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations && !_isIntroComplete) {
      _entranceController.value = 1.0;
      _isIntroComplete = true;
    }

    return Scaffold(
      body: RecoveryBackground(
        animate: widget.animateBackground,
        child: SafeArea(
          child: Column(
            children: [
              // Top App Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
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
                    const SizedBox(width: 48), // Spacer for optical centering
                  ],
                ),
              ),

              // Responsive Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 12.0,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Success Confirmation Card
                      FadeTransition(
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
                                  color: const Color(0xFF0D631B)
                                      .withValues(alpha: 0.15),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Hero Emblem (Delivered State)
                                const RecoveryEmblem(
                                  size: 78,
                                  isDelivered: true,
                                  showOrbit: true,
                                ),
                                const SizedBox(height: 20),

                                // Title
                                const Text(
                                  'Cek Email Anda',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 28,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Description with Dynamic Email Highlight
                                _buildDescription(),
                                const SizedBox(height: 18),

                                // Help Info Box (Spam, Promosi, Updates)
                                _buildHelpInfoBox(),
                                const SizedBox(height: 16),

                                // Secondary Help Note
                                Text(
                                  'Jika email tetap belum diterima, hubungi admin aplikasi untuk bantuan reset akun.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontStyle: FontStyle.italic,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 26),

                                // Primary CTA: "Buka Email"
                                _buildBukaEmailButton(),
                                const SizedBox(height: 24),

                                // Non-interactive Footer: "Tidak menerima email? Kirim ulang"
                                _buildStaticResendText(),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // "Kembali ke Login" Action
                      FadeTransition(
                        opacity: _footerFade,
                        child: TextButton.icon(
                          onPressed: () {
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
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    final email = widget.email;
    return Column(
      children: [
        Text(
          'Kami telah mengirim link reset password ke email yang Anda masukkan:',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.5,
            color: Colors.white.withValues(alpha: 0.92),
            height: 1.5,
          ),
        ),
        if (email != null && email.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0D631B).withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFFBC02D).withValues(alpha: 0.45),
                width: 1.2,
              ),
            ),
            child: Text(
              email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFFFBC02D),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Jika email belum masuk, periksa folder Spam, Promosi, Updates, atau Semua Email. Pengiriman email dapat membutuhkan beberapa menit tergantung layanan email.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.5,
            color: Colors.white.withValues(alpha: 0.85),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildHelpInfoBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D631B).withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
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
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Periksa folder Spam, Promosi, Updates, atau Semua Email jika tautan belum muncul di Kotak Masuk utama Anda.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                fontSize: 12.5,
                color: Colors.white.withValues(alpha: 0.88),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBukaEmailButton() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isBukaEmailPressed = true),
      onTapUp: (_) => setState(() => _isBukaEmailPressed = false),
      onTapCancel: () => setState(() => _isBukaEmailPressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _isBukaEmailPressed ? 0.97 : 1.0,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _handleBukaEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBC02D),
              foregroundColor: const Color(0xFF142018),
              elevation: 6,
              shadowColor: const Color(0xFFFBC02D).withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Buka Email',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Color(0xFF142018),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStaticResendText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.88),
          ),
          children: const [
            TextSpan(
              text: 'Tidak menerima email? ',
            ),
            TextSpan(
              text: 'Kirim ulang',
              style: TextStyle(
                color: Color(0xFFFBC02D),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
