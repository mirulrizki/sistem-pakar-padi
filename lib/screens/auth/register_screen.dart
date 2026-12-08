import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/register/animated_register_field.dart';
import '../../widgets/register/register_background.dart';
import '../../widgets/register/verdant_submit_overlay.dart';
import 'login_screen.dart';

/// Refined Register screen for Verdant ("Verdant Growth Transition").
/// Features:
/// - Brand Intro Choreography (Center emblem + orbiting rice grain -> header transition)
/// - Single-run staged entrance (~1.4s) that never resets on state changes
/// - Grouped form content stagger (Group 1: Akun, Group 2: Lokasi, Group 3: CTA & terms)
/// - Defocus effect on form during submission
/// - Central Verdant Loader with real async binding (no fake timers)
/// - Continuous morphing from leaf emblem -> emerald check upon registration success
/// - Absolute 100% preservation of all fields, validation, controllers, and business logic
class RegisterScreen extends StatefulWidget {
  final AuthService? authService;
  final bool animateBackground;

  const RegisterScreen({
    super.key,
    this.authService,
    this.animateBackground = true,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  // Form State & Controllers (100% Preserved)
  bool _obscurePassword = true;
  bool _agreeToTerms = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Structured Location Controllers (Existing defaults preserved)
  final TextEditingController _provinceController = TextEditingController(
    text: 'Jawa Barat',
  );
  final TextEditingController _cityController = TextEditingController(
    text: 'Tasikmalaya',
  );
  final TextEditingController _districtController = TextEditingController(
    text: 'Padakembang',
  );
  final TextEditingController _villageController = TextEditingController(
    text: 'Rancapaku',
  );
  final TextEditingController _landAddressController = TextEditingController();

  final TextEditingController _landSizeController = TextEditingController();
  String _selectedLandUnit = 'hektar';
  final List<String> _landUnits = ['m²', 'tumbak/bata', 'are', 'hektar'];

  bool _isLoading = false;
  bool _isCtaPressed = false;
  bool _hasNavigated = false;

  // Presentation-only motion state
  RegisterMotionState _motionState = RegisterMotionState.idle;

  // Master Entrance Animation Controller (~1400ms single-run)
  late final AnimationController _entranceController;
  late final AnimationController _introOrbitController;

  // Intro Choreography Animations
  late final Animation<double> _introEmblemFade;
  late final Animation<double> _introEmblemScale;
  late final Animation<Offset> _introEmblemSlide;
  late final Animation<double> _introOrbitFade;
  bool _isIntroComplete = false;

  // Final Interface Reveal Animations
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  // Grouped Stagger Content Animations
  late final Animation<double> _group1Fade;
  late final Animation<Offset> _group1Slide;
  late final Animation<double> _group2Fade;
  late final Animation<Offset> _group2Slide;
  late final Animation<double> _group3Fade;
  late final Animation<Offset> _group3Slide;

  AuthService get _effectiveAuthService => widget.authService ?? AuthService();

  @override
  void initState() {
    super.initState();

    // Master timeline: 1400ms
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Orbit controller for intro (runs only during intro)
    _introOrbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // 1. Intro Center Emblem: 0.00 -> 0.65
    _introEmblemFade = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.00, 0.65),
      ),
    );

    _introEmblemScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.82, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.60)
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.00, 0.65),
      ),
    );

    _introEmblemSlide = Tween<Offset>(
      begin: const Offset(0, -0.05),
      end: const Offset(0, -0.38),
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.42, 0.65, curve: Curves.easeInOutCubic),
      ),
    );

    _introOrbitFade = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.55),
      ),
    );

    // 2. Final Interface Reveal: 0.50 -> 1.00
    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.50, 0.75, curve: Curves.easeOutCubic),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(_headerFade);

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.58, 0.80, curve: Curves.easeOutCubic),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(_titleFade);

    _subtitleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.64, 0.84, curve: Curves.easeOut),
    );

    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 0.88, curve: Curves.easeOutCubic),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_cardFade);

    // 3. Grouped Form Reveal
    _group1Fade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.72, 0.90, curve: Curves.easeOutCubic),
    );
    _group1Slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(_group1Fade);

    _group2Fade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.78, 0.95, curve: Curves.easeOutCubic),
    );
    _group2Slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(_group2Fade);

    _group3Fade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.84, 1.00, curve: Curves.easeOutCubic),
    );
    _group3Slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(_group3Fade);

    // Start intro animations
    _introOrbitController.repeat();
    _entranceController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isIntroComplete = true;
        });
        _introOrbitController.stop();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Accessibility reduced motion check
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _entranceController.value = 1.0;
      _isIntroComplete = true;
      _introOrbitController.stop();
    }
  }

  @override
  void dispose() {
    _introOrbitController.dispose();
    _entranceController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    _landAddressController.dispose();
    _landSizeController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: backgroundColor ?? Colors.red.shade800,
      ),
    );
  }

  // 100% Preserved Validation & Registration Pipeline
  void _handleRegister() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final province = _provinceController.text.trim();
    final city = _cityController.text.trim();
    final district = _districtController.text.trim();
    final village = _villageController.text.trim();
    final landAddress = _landAddressController.text.trim();

    final landSize = _landSizeController.text.trim();
    final landUnit = _selectedLandUnit;

    final locationCombined =
        "Desa $village, Kecamatan $district, $city, $province";

    if (name.isEmpty) {
      _showSnack('Nama lengkap tidak boleh kosong.');
      return;
    }

    if (email.isEmpty) {
      _showSnack('Email tidak boleh kosong.');
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _showSnack('Format email tidak valid.');
      return;
    }

    if (password.isEmpty) {
      _showSnack('Password tidak boleh kosong.');
      return;
    }

    if (password.length < 6) {
      _showSnack('Password minimal 6 karakter.');
      return;
    }

    if (province.isEmpty ||
        city.isEmpty ||
        district.isEmpty ||
        village.isEmpty) {
      _showSnack(
        'Provinsi, Kota/Kabupaten, Kecamatan, dan Desa tidak boleh kosong.',
      );
      return;
    }

    if (!_agreeToTerms) {
      _showSnack('Anda harus menyetujui Syarat & Ketentuan.');
      return;
    }

    // Enter loading presentation state
    setState(() {
      _isLoading = true;
      _motionState = RegisterMotionState.loading;
    });

    try {
      await _effectiveAuthService.registerWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
        location: locationCombined,
        landSize: landSize,
        province: province,
        city: city,
        district: district,
        village: village,
        landAddress: landAddress,
        landUnit: landUnit,
      );
      await _effectiveAuthService.logout();

      if (mounted) {
        // Transition to success morphing state
        setState(() {
          _motionState = RegisterMotionState.success;
        });
      }
    } catch (e) {
      if (mounted) {
        // Failure: restore form smoothly, show error SnackBar
        setState(() {
          _motionState = RegisterMotionState.idle;
        });
        _showSnack(
          e.toString().replaceAll('Exception: ', ''),
          backgroundColor: Colors.red.shade800,
        );
      }
    } finally {
      if (mounted) {
        // _isLoading false does NOT terminate success morph
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Triggered when presentation success overlay completes its hold & exit transition
  void _onSuccessOverlayFinished() {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    _showSnack(
      'Pendaftaran berhasil. Silakan login.',
      backgroundColor: const Color(0xFF0D631B),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = _motionState != RegisterMotionState.idle;
    final bool keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: !keyboardVisible,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && keyboardVisible) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: Scaffold(
        body: RegisterBackground(
          animate: widget.animateBackground,
          pauseMicroMotion: keyboardVisible,
          child: Stack(
            children: [
              // Layer 1: Form & Layout (Shielded & Defocused during submission)
              AbsorbPointer(
                key: const Key('form_absorb_pointer'),
                absorbing: isSubmitting,
                child: AnimatedScale(
                  scale: isSubmitting ? 0.985 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: isSubmitting ? 0.28 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      child: SafeArea(
                        child: Column(
                          children: [
                            // App Bar (Circular back button + title)
                            SlideTransition(
                              position: _headerSlide,
                              child: FadeTransition(
                                opacity: _headerFade,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 8.0,
                                  ),
                                  child: Row(
                                    children: [
                                      Material(
                                        color: const Color(0xFF052A0E)
                                            .withValues(alpha: 0.55),
                                        shape: CircleBorder(
                                          side: BorderSide(
                                            color: Colors.white
                                                .withValues(alpha: 0.25),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () {
                                            if (keyboardVisible) {
                                              FocusManager.instance.primaryFocus
                                                  ?.unfocus();
                                            } else {
                                              Navigator.maybePop(context);
                                            }
                                          },
                                          child: const Padding(
                                            padding: EdgeInsets.all(10.0),
                                            child: Icon(
                                              Icons.arrow_back_rounded,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Registrasi',
                                        style: TextStyle(
                                          fontFamily: 'Plus Jakarta Sans',
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                          color: Colors.white,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                        // Scrollable Form Body
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 12),

                                // Header Title & Subtitle
                                SlideTransition(
                                  position: _titleSlide,
                                  child: FadeTransition(
                                    opacity: _titleFade,
                                    child: const Text(
                                      'Daftar Akun',
                                      style: TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 30,
                                        color: Colors.white,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                FadeTransition(
                                  opacity: _subtitleFade,
                                  child: Text(
                                    'Buat akun untuk mulai diagnosa penyakit padi dan pantau kesehatan lahan Anda secara cerdas.',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      color: Colors.white
                                          .withValues(alpha: 0.85),
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Floating Dark Emerald Form Card
                                SlideTransition(
                                  position: _cardSlide,
                                  child: FadeTransition(
                                    opacity: _cardFade,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 22,
                                      ),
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
                                                .withValues(alpha: 0.22),
                                            blurRadius: 24,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Group 1: Informasi Akun (Grouped Reveal)
                                          SlideTransition(
                                            position: _group1Slide,
                                            child: FadeTransition(
                                              opacity: _group1Fade,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  _buildSectionHeader(
                                                    icon: Icons
                                                        .person_outline_rounded,
                                                    title: 'Informasi Akun',
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Nama Lengkap
                                                  AnimatedRegisterField(
                                                    label: 'Nama Lengkap',
                                                    prefixIcon: Icons
                                                        .person_outline_rounded,
                                                    hintText:
                                                        'Masukkan nama lengkap',
                                                    controller:
                                                        _nameController,
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Email
                                                  AnimatedRegisterField(
                                                    label: 'Email',
                                                    prefixIcon: Icons
                                                        .mail_outline_rounded,
                                                    hintText:
                                                        'email@domain.com',
                                                    controller:
                                                        _emailController,
                                                    keyboardType: TextInputType
                                                        .emailAddress,
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Password
                                                  AnimatedRegisterField(
                                                    label: 'Password',
                                                    prefixIcon: Icons
                                                        .lock_outline_rounded,
                                                    hintText:
                                                        'Minimal 6 karakter',
                                                    controller:
                                                        _passwordController,
                                                    isPassword: true,
                                                    obscureText:
                                                        _obscurePassword,
                                                    onTogglePassword: () {
                                                      setState(() {
                                                        _obscurePassword =
                                                            !_obscurePassword;
                                                      });
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          Divider(
                                            color: Colors.white
                                                .withValues(alpha: 0.12),
                                            thickness: 1.0,
                                          ),
                                          const SizedBox(height: 18),

                                          // Group 2: Informasi Lokasi Lahan (Grouped Reveal)
                                          SlideTransition(
                                            position: _group2Slide,
                                            child: FadeTransition(
                                              opacity: _group2Fade,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  _buildSectionHeader(
                                                    icon: Icons
                                                        .location_on_outlined,
                                                    title:
                                                        'Informasi Lokasi Lahan',
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Provinsi
                                                  AnimatedRegisterField(
                                                    label: 'Provinsi',
                                                    prefixIcon:
                                                        Icons.map_outlined,
                                                    hintText: 'Pilih provinsi',
                                                    controller:
                                                        _provinceController,
                                                    suffix: const Icon(
                                                      Icons
                                                          .arrow_drop_down_rounded,
                                                      color: Color(0xFF68746B),
                                                      size: 24,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Kabupaten / Kota
                                                  AnimatedRegisterField(
                                                    label: 'Kabupaten / Kota',
                                                    prefixIcon: Icons
                                                        .location_city_outlined,
                                                    hintText:
                                                        'Pilih kabupaten / kota',
                                                    controller:
                                                        _cityController,
                                                    suffix: const Icon(
                                                      Icons
                                                          .arrow_drop_down_rounded,
                                                      color: Color(0xFF68746B),
                                                      size: 24,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Kecamatan
                                                  AnimatedRegisterField(
                                                    label: 'Kecamatan',
                                                    prefixIcon: Icons
                                                        .explore_outlined,
                                                    hintText: 'Pilih kecamatan',
                                                    controller:
                                                        _districtController,
                                                    suffix: const Icon(
                                                      Icons
                                                          .arrow_drop_down_rounded,
                                                      color: Color(0xFF68746B),
                                                      size: 24,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Desa
                                                  AnimatedRegisterField(
                                                    label: 'Desa',
                                                    prefixIcon: Icons
                                                        .home_work_outlined,
                                                    hintText: 'Pilih desa',
                                                    controller:
                                                        _villageController,
                                                    suffix: const Icon(
                                                      Icons
                                                          .arrow_drop_down_rounded,
                                                      color: Color(0xFF68746B),
                                                      size: 24,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Detail Lokasi Lahan
                                                  AnimatedRegisterField(
                                                    label:
                                                        'Detail Lokasi Lahan',
                                                    prefixIcon:
                                                        Icons.place_outlined,
                                                    hintText:
                                                        'Contoh: Blok Sawah Caringin',
                                                    controller:
                                                        _landAddressController,
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // Side-by-side: Luas Lahan + Satuan
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Expanded(
                                                        flex: 3,
                                                        child:
                                                            AnimatedRegisterField(
                                                          label: 'Luas Lahan',
                                                          prefixIcon: Icons
                                                              .square_foot_rounded,
                                                          hintText: '0.0',
                                                          controller:
                                                              _landSizeController,
                                                          isNumber: true,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Expanded(
                                                        flex: 2,
                                                        child:
                                                            _buildDropdownUnitField(),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 14),

                                          // Group 3: Info Peta, Terms, CTA (Grouped Reveal)
                                          SlideTransition(
                                            position: _group3Slide,
                                            child: FadeTransition(
                                              opacity: _group3Fade,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  // Map Info Badge (Translucent emerald info surface)
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 14,
                                                      vertical: 10,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                              0xFF093E17)
                                                          .withValues(
                                                              alpha: 0.55),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                      border: Border.all(
                                                        color: const Color(
                                                                0xFF81C784)
                                                            .withValues(
                                                                alpha: 0.30),
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                    child: const Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .info_outline_rounded,
                                                          size: 18,
                                                          color:
                                                              Color(0xFFFBC02D),
                                                        ),
                                                        SizedBox(width: 8),
                                                        Expanded(
                                                          child: Text(
                                                            'Integrasi peta dapat dikembangkan pada versi berikutnya.',
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Inter',
                                                              fontSize: 12.5,
                                                              color: Color(
                                                                  0xFFD5E8D8),
                                                              height: 1.35,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),

                                                  // Terms Checkbox
                                                  InkWell(
                                                    onTap: () {
                                                      setState(() {
                                                        _agreeToTerms =
                                                            !_agreeToTerms;
                                                      });
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        vertical: 4.0,
                                                      ),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          AnimatedContainer(
                                                            duration:
                                                                const Duration(
                                                              milliseconds: 160,
                                                            ),
                                                            width: 22,
                                                            height: 22,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: _agreeToTerms
                                                                  ? const Color(
                                                                      0xFF147A25)
                                                                  : const Color(
                                                                          0xFF052A0E)
                                                                      .withValues(
                                                                          alpha:
                                                                              0.6),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                6,
                                                              ),
                                                              border: Border.all(
                                                                color: _agreeToTerms
                                                                    ? const Color(
                                                                        0xFF4CAF50)
                                                                    : Colors.white
                                                                        .withValues(
                                                                            alpha:
                                                                                0.45),
                                                                width: 1.6,
                                                              ),
                                                            ),
                                                            child: _agreeToTerms
                                                                ? const Icon(
                                                                    Icons
                                                                        .check_rounded,
                                                                    size: 16,
                                                                    color: Colors
                                                                        .white,
                                                                  )
                                                                : null,
                                                          ),
                                                          const SizedBox(
                                                              width: 10),
                                                          const Expanded(
                                                            child: Text.rich(
                                                              TextSpan(
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Inter',
                                                                  fontSize: 13,
                                                                  color: Colors
                                                                      .white,
                                                                  height: 1.4,
                                                                ),
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        'Saya menyetujui ',
                                                                  ),
                                                                  TextSpan(
                                                                    text:
                                                                        'Syarat & Ketentuan',
                                                                    style:
                                                                        TextStyle(
                                                                      color: Color(
                                                                          0xFFFBC02D),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text:
                                                                        ' serta ',
                                                                  ),
                                                                  TextSpan(
                                                                    text:
                                                                        'Kebijakan Privasi',
                                                                    style:
                                                                        TextStyle(
                                                                      color: Color(
                                                                          0xFFFBC02D),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text:
                                                                        '.',
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 22),

                                                  // Primary CTA: "Daftar Sekarang" (Warm rice gold matching Login)
                                                  GestureDetector(
                                                    onTapDown: (_) =>
                                                        setState(() {
                                                      _isCtaPressed = true;
                                                    }),
                                                    onTapUp: (_) =>
                                                        setState(() {
                                                      _isCtaPressed = false;
                                                    }),
                                                    onTapCancel: () =>
                                                        setState(() {
                                                      _isCtaPressed = false;
                                                    }),
                                                    child: AnimatedScale(
                                                      scale: _isCtaPressed
                                                          ? 0.97
                                                          : 1.0,
                                                      duration: const Duration(
                                                        milliseconds: 120,
                                                      ),
                                                      child: SizedBox(
                                                        width: double.infinity,
                                                        height: 52,
                                                        child: ElevatedButton(
                                                          onPressed: _isLoading
                                                              ? null
                                                              : _handleRegister,
                                                          style: ElevatedButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                                const Color(
                                                                    0xFFFBC02D),
                                                            disabledBackgroundColor:
                                                                const Color(
                                                                        0xFFFBC02D)
                                                                    .withValues(
                                                              alpha: 0.5,
                                                            ),
                                                            foregroundColor:
                                                                Colors.black,
                                                            elevation: 4,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 14,
                                                            ),
                                                            shadowColor: Colors
                                                                .black
                                                                .withValues(
                                                              alpha: 0.3,
                                                            ),
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                14,
                                                              ),
                                                            ),
                                                          ),
                                                          child: const Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  'Daftar Sekarang',
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style:
                                                                      TextStyle(
                                                                    fontFamily:
                                                                        'Plus Jakarta Sans',
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        16,
                                                                    color: Color(
                                                                        0xFF142018),
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: 8),
                                                              Icon(
                                                                Icons
                                                                    .arrow_forward_rounded,
                                                                size: 20,
                                                                color: Color(
                                                                    0xFF142018),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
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

                                const SizedBox(height: 24),

                                // Footer: Already have account? Masuk
                                Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Sudah punya akun? ',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            'Masuk',
                                            style: TextStyle(
                                              fontFamily: 'Plus Jakarta Sans',
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Color(0xFFFBC02D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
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

            // Layer 2: Temporary Intro Center Emblem (Choreography Overlay)
            if (!_isIntroComplete)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: SlideTransition(
                      position: _introEmblemSlide,
                      child: FadeTransition(
                        opacity: _introEmblemFade,
                        child: ScaleTransition(
                          scale: _introEmblemScale,
                          child: SizedBox(
                            width: 130,
                            height: 130,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Orbiting Rice Grain Node (Warm rice gold matching Login)
                                FadeTransition(
                                  opacity: _introOrbitFade,
                                  child: RotationTransition(
                                    turns: _introOrbitController,
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Container(
                                        width: 10,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFBC02D),
                                          borderRadius:
                                              BorderRadius.circular(8),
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

                                // Center Verdant Emblem Badge (Deep emerald shield matching Login)
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF093E17),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF4CAF50)
                                          .withValues(alpha: 0.6),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.35),
                                        blurRadius: 18,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(12.0),
                                  child: Image.asset(
                                    'assets/icons/app_icon.png',
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                      Icons.eco_rounded,
                                      color: Color(0xFF81C784),
                                      size: 38,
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
                ),
              ),

            // Layer 3: Central Verdant Submit Loader & Morphing Success Overlay
            VerdantSubmitOverlay(
              state: _motionState,
              onComplete: _onSuccessOverlayFinished,
            ),
          ],
        ),
      ),
    ),
  );
}

  // Section Header Badge Widget (Clean high contrast on dark card)
  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFF073812),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Icon(
            icon,
            size: 15,
            color: const Color(0xFF81C784),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }

  // Styled Dropdown Unit Field for Satuan (Light field with dark text on dark card)
  Widget _buildDropdownUnitField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            'Satuan',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: Colors.white,
              letterSpacing: 0.1,
            ),
          ),
        ),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD2DAD3),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedLandUnit,
              icon: const Icon(
                Icons.arrow_drop_down_rounded,
                color: Color(0xFF68746B),
                size: 24,
              ),
              style: const TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFF142018),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(16),
              items: _landUnits.map((String unit) {
                final isSelected = unit == _selectedLandUnit;
                return DropdownMenuItem<String>(
                  value: unit,
                  child: Text(
                    unit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF0D631B)
                          : const Color(0xFF142018),
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? val) {
                if (val != null) {
                  setState(() {
                    _selectedLandUnit = val;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
