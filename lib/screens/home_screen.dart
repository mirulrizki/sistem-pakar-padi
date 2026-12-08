import 'package:flutter/material.dart';
import 'diagnosa_screen.dart';
import 'chatbot_screen.dart';
import 'photo_diagnosis_screen.dart';
import 'waspada_musim_screen.dart';
import 'fertilizer_calculator_screen.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import '../models/models.dart';

/// Redesigned Home Dashboard for Verdant.
/// Faithfully aligned with the visual reference:
/// - Clean off-white surface (#F8FAF7)
/// - Premium emerald agricultural hero with sunrise & futuristic HUD
/// - Real botanical / agricultural assets (non-emoji, professional 3D renders)
/// - Exact typography with Flutter Text widgets
/// - Dynamic user profile (name, avatar) from Firestore
/// - Dynamic latest diagnosis history from Firestore
/// - 100% preservation of all existing actions, bottom sheets, and navigation
class HomeScreen extends StatefulWidget {
  final Function(int) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _entryController;
  late Animation<double> _headerFade;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  late Animation<double> _featuresFade;
  late Animation<Offset> _featuresSlide;
  late Animation<double> _statusFade;
  late Animation<Offset> _statusSlide;
  late Animation<double> _waspadaFade;
  late Animation<Offset> _waspadaSlide;
  late Animation<double> _areaFade;
  late Animation<Offset> _areaSlide;

  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _headerFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    _heroFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.1, 0.55, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(begin: const Offset(0.0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.1, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _featuresFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.25, 0.7, curve: Curves.easeOut),
    );
    _featuresSlide = Tween<Offset>(begin: const Offset(0.0, 0.06), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.25, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _statusFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.4, 0.82, curve: Curves.easeOut),
    );
    _statusSlide = Tween<Offset>(begin: const Offset(0.0, 0.06), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.4, 0.82, curve: Curves.easeOutCubic),
      ),
    );

    _waspadaFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.55, 0.92, curve: Curves.easeOut),
    );
    _waspadaSlide = Tween<Offset>(begin: const Offset(0.0, 0.05), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.55, 0.92, curve: Curves.easeOutCubic),
      ),
    );

    _areaFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOut),
    );
    _areaSlide = Tween<Offset>(begin: const Offset(0.0, 0.05), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.68, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entryController.forward();

    // Listen to history changes
    HistoryService().addListener(_onHistoryChanged);
    _loadHistory();
    _loadUserProfile();
  }

  @override
  void dispose() {
    HistoryService().removeListener(_onHistoryChanged);
    _entryController.dispose();
    super.dispose();
  }

  void _loadHistory() async {
    try {
      await HistoryService().fetchHistoryFromFirestore();
    } catch (e) {
      debugPrint('Gagal memuat riwayat: $e');
    }
  }

  void _loadUserProfile() async {
    try {
      final profile = await AuthService().getCurrentUserProfile();
      if (mounted) {
        setState(() {
          _userProfile = profile;
        });
      }
    } catch (e) {
      debugPrint('Gagal memuat profil pengguna: $e');
    }
  }

  void _onHistoryChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  DiagnosisHistory? _getLatestHistory() {
    final list = HistoryService().history;
    if (list.isEmpty) return null;
    return list.first;
  }

  String _formatLastChecked(DateTime createdAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final difference = today.difference(target).inDays;

    if (difference <= 0) {
      return 'Hari ini';
    } else {
      return '$difference Hari lalu';
    }
  }

  double _getProgressValue(DiagnosisHistory? history) {
    if (history == null) return 0.0;
    return history.result.certaintyFactor.clamp(0.0, 1.0);
  }

  String _getStatusLabel(DiagnosisHistory? history) {
    if (history == null) return 'Belum Diperiksa';
    if (_isHealthy(history.result.diseaseName)) {
      return 'Sehat';
    } else {
      return 'Terdeteksi';
    }
  }

  bool _isHealthy(String diseaseName) {
    final lower = diseaseName.toLowerCase();
    return lower == 'tanaman sehat' || lower == 'sehat';
  }

  String _resolveDiseaseAsset(String diseaseName, String? assetPath) {
    if (assetPath != null && assetPath.isNotEmpty) return assetPath;
    final lower = diseaseName.toLowerCase();
    if (lower.contains('blas')) return 'assets/disease_reference_images/P01_blas.jpg';
    if (lower.contains('hawar')) return 'assets/disease_reference_images/P02_hawar_daun_bakteri.jpg';
    if (lower.contains('tungro')) return 'assets/disease_reference_images/P03_tungro.jpg';
    if (lower.contains('bercak')) return 'assets/disease_reference_images/P04_bercak_coklat.jpg';
    if (lower.contains('busuk')) return 'assets/disease_reference_images/P05_busuk_batang.jpg';
    return 'assets/dashboard/feature_diagnosa.jpg';
  }

  void _showDiagnosaBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 24, left: 24, right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Pilih Metode Diagnosa',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFF142018),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih cara yang ingin digunakan untuk memulai diagnosis penyakit tanaman padi.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFF6C746E),
              ),
            ),
            const SizedBox(height: 28),
            _buildDiagnosisOption(
              context,
              title: 'Diagnosa dari Foto',
              description: 'Foto daun/tanaman padi untuk deteksi gejala visual otomatis.',
              icon: Icons.camera_alt_rounded,
              isHighlighted: true,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PhotoDiagnosisScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            _buildDiagnosisOption(
              context,
              title: 'Diagnosa Manual',
              description: 'Pilih gejala tanaman padi secara langsung dari daftar gejala.',
              icon: Icons.checklist_rounded,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DiagnosaScreen(isTab: false),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            _buildDiagnosisOption(
              context,
              title: 'Chatbot Diagnosa',
              description: 'Ceritakan gejala tanaman padi melalui percakapan cerdas interaktif.',
              icon: Icons.chat_bubble_outline_rounded,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChatbotScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosisOption(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isHighlighted ? const Color(0xFFF4FAF5) : Colors.white,
          border: Border.all(
            color: isHighlighted ? const Color(0xFFBFE5C8) : const Color(0xFFE8ECE7),
            width: isHighlighted ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isHighlighted
                  ? const Color(0xFF0D631B).withValues(alpha: 0.06)
                  : const Color.fromRGBO(26, 28, 28, 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isHighlighted ? const Color(0xFFCDEFD5) : const Color(0xFFEDF8EF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF0D631B), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isHighlighted)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF142018),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D631B),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'BARU',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.bold,
                              fontSize: 9.5,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF142018),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF6C746E),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF6C746E)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latestHistory = _getLatestHistory();
    final userName = (_userProfile?['name'] as String?)?.trim();
    final displayName = (userName != null && userName.isNotEmpty) ? userName : 'Petani Padi';

    return Material(
      color: const Color(0xFFF8FAF7), // Clean off-white surface
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Top Header
            FadeTransition(
              opacity: _headerFade,
              child: _buildTopHeader(displayName),
            ),

            // 2. Scrollable Body Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // Hero Banner Section
                    FadeTransition(
                      opacity: _heroFade,
                      child: SlideTransition(
                        position: _heroSlide,
                        child: _buildHeroBanner(context),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Fitur Utama (4 Cards Grid)
                    FadeTransition(
                      opacity: _featuresFade,
                      child: SlideTransition(
                        position: _featuresSlide,
                        child: _buildFeaturesSection(context),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Dedicated Feature Banner: Kalkulator Pupuk Padi
                    FadeTransition(
                      opacity: _featuresFade,
                      child: SlideTransition(
                        position: _featuresSlide,
                        child: _buildFertilizerCalculatorBanner(context),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Status Diagnosis Terakhir Section
                    FadeTransition(
                      opacity: _statusFade,
                      child: SlideTransition(
                        position: _statusSlide,
                        child: _buildLatestDiagnosisSection(context, latestHistory),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Waspada Musim Ini Section
                    FadeTransition(
                      opacity: _waspadaFade,
                      child: SlideTransition(
                        position: _waspadaSlide,
                        child: _buildWaspadaSection(context),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Informasi Area Pertanian Section
                    FadeTransition(
                      opacity: _areaFade,
                      child: SlideTransition(
                        position: _areaSlide,
                        child: _buildAreaInfoCard(context),
                      ),
                    ),

                    // Space to comfortably clear the floating bottom navigation bar
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // TOP HEADER WIDGET
  // ==============================================================
  Widget _buildTopHeader(String displayName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAF7),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Brand Logo & Title
          Expanded(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/icons/app_icon.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.eco_rounded, color: Color(0xFF0D631B), size: 30),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Sistem Pakar Padi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF142018),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Cerdas, Akurat, dan Berkelanjutan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: Color(0xFF6C746E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right: User Profile Avatar & Greeting
          GestureDetector(
            onTap: () => widget.onNavigate(3), // Navigate to Profile tab
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFCDEFD5), width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/user_avatar.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.person, color: Color(0xFF0D631B)),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Hallo,',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        color: Color(0xFF6C746E),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 80),
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: Color(0xFF142018),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF6C746E)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // HERO BANNER WIDGET
  // ==============================================================
  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 205),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(11, 93, 42, 0.16),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/dashboard/hero_banner.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
        ),
      ),
      child: Stack(
        children: [
          // Subtle Dark Emerald Gradient overlay on the left for crisp text contrast
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF06230C).withValues(alpha: 0.88),
                    const Color(0xFF0B5D2A).withValues(alpha: 0.65),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Overline
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'SELAMAT DATANG',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      color: Color(0xFFCDEFD5),
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Headline
                const Text(
                  'Rawat Padi\nLebih Cerdas',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    fontSize: 26,
                    color: Colors.white,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                const Text(
                  'Deteksi gejala lebih dini,\ndukung hasil panen yang lebih baik.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: Color(0xFFE1F5E3),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),

                // CTA Button
                _InteractiveScaleCard(
                  onTap: () => _showDiagnosaBottomSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.12),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco_rounded, size: 15, color: Color(0xFF0D631B)),
                        const SizedBox(width: 6),
                        const Flexible(
                          child: Text(
                            'Mulai Diagnosis',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: Color(0xFF0D631B),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0D631B),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // FITUR UTAMA (4 CARDS SECTION)
  // ==============================================================
  Widget _buildFeaturesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: const [
            Text(
              'Fitur Utama',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF142018),
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Layanan inti pertanian padi Anda',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: Color(0xFF6C746E),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 2x2 Grid of Feature Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 14) / 2;

            return Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _buildFeatureCard(
                        title: 'Diagnosa',
                        subtitle: 'Periksa gejala\npada tanaman padi',
                        imageAsset: 'assets/dashboard/feature_diagnosa.jpg',
                        bgColor: const Color(0xFFEDF8EF),
                        borderColor: const Color(0xFFD4EDD8),
                        buttonBgColor: const Color(0xFF167A3F),
                        onTap: () => _showDiagnosaBottomSheet(context),
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: cardWidth,
                      child: _buildFeatureCard(
                        title: 'Riwayat',
                        subtitle: 'Lihat hasil\ndiagnosis Anda',
                        imageAsset: 'assets/dashboard/feature_riwayat.jpg',
                        bgColor: const Color(0xFFFFF9E6),
                        borderColor: const Color(0xFFFDEEC1),
                        buttonBgColor: const Color(0xFFD99B16),
                        onTap: () => widget.onNavigate(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _buildFeatureCard(
                        title: 'Peringatan',
                        subtitle: 'Waspada penyakit\ndi musim ini',
                        imageAsset: 'assets/dashboard/feature_peringatan.jpg',
                        bgColor: const Color(0xFFFDF0EF),
                        borderColor: const Color(0xFFFCDFD9),
                        buttonBgColor: const Color(0xFFD94D43),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WaspadaMusimScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: cardWidth,
                      child: _buildFeatureCard(
                        title: 'Tips & Edukasi',
                        subtitle: 'Panduan budidaya\nuntuk hasil optimal',
                        imageAsset: 'assets/dashboard/feature_tips.jpg',
                        bgColor: const Color(0xFFEBF8F5),
                        borderColor: const Color(0xFFD0F0E8),
                        buttonBgColor: const Color(0xFF169E83),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WaspadaMusimScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required String imageAsset,
    required Color bgColor,
    required Color borderColor,
    required Color buttonBgColor,
    required VoidCallback onTap,
  }) {
    return _InteractiveScaleCard(
      onTap: onTap,
      child: Container(
        height: 168,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(26, 28, 28, 0.04),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Botanical 3D Realistic Asset
            Expanded(
              child: Center(
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.eco_rounded, color: Color(0xFF0D631B), size: 36),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Bottom: Title, Subtitle, and Action Arrow
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: Color(0xFF142018),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10.5,
                          color: Color(0xFF6C746E),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: buttonBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // DEDICATED FEATURE BANNER: KALKULATOR PUPUK PADI
  // ==============================================================
  Widget _buildFertilizerCalculatorBanner(BuildContext context) {
    return _InteractiveScaleCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FertilizerCalculatorScreen(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEDF8EF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBFE5C8), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(13, 99, 27, 0.06),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left: Themed Calculator Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFCDEFD5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.calculate_rounded,
                color: Color(0xFF0D631B),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),

            // Middle: Title with "BARU" badge + Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Flexible(
                        child: Text(
                          'Kalkulator Pupuk Padi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF142018),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D631B),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'FITUR BARU',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Hitung kebutuhan Urea, SP-36, & KCl sesuai luas sawah Anda.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      color: Color(0xFF6C746E),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right: Arrow Button
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF0D631B),
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // STATUS DIAGNOSIS TERAKHIR WIDGET
  // ==============================================================
  Widget _buildLatestDiagnosisSection(BuildContext context, DiagnosisHistory? latestHistory) {
    final progress = _getProgressValue(latestHistory);
    final statusLabel = _getStatusLabel(latestHistory);
    final percentageText = '${(progress * 100).toInt()}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: const [
                  Icon(Icons.eco_rounded, size: 18, color: Color(0xFF0D631B)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Status Diagnosis Terakhir',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                        color: Color(0xFF142018),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_outlined, size: 11, color: Color(0xFF6C746E)),
                const SizedBox(width: 4),
                Text(
                  latestHistory != null
                      ? _formatLastChecked(latestHistory.date)
                      : 'Belum ada data',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF6C746E),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Card Container
        _InteractiveScaleCard(
          onTap: () {
            if (latestHistory != null) {
              widget.onNavigate(2); // Go to history
            } else {
              _showDiagnosaBottomSheet(context);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE8ECE7), width: 1.0),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(26, 28, 28, 0.05),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: latestHistory != null
                ? Row(
                    children: [
                      // Disease Thumbnail Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          _resolveDiseaseAsset(
                            latestHistory.result.diseaseName,
                            latestHistory.result.diseaseImageAsset,
                          ),
                          width: 66,
                          height: 66,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.eco_rounded, color: Color(0xFF0D631B), size: 40),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Diagnosis Result Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hasil terakhir:',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: Color(0xFF6C746E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (latestHistory.result.localName != null &&
                                      latestHistory.result.localName!.isNotEmpty)
                                  ? '${latestHistory.result.diseaseName} (${latestHistory.result.localName})'
                                  : latestHistory.result.diseaseName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                                color: Color(0xFF142018),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Progress Bar + Percentage + Status Badge
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 6,
                                      backgroundColor: const Color(0xFFE8ECE7),
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF167A3F),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  percentageText,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF142018),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDF8EF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                      color: Color(0xFF0D631B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Chevron Button
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F5F2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: Color(0xFF6C746E),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEDF8EF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.psychology_rounded, color: Color(0xFF0D631B), size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Belum Ada Pemeriksaan',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                                color: Color(0xFF142018),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Mulai diagnosis tanaman padi Anda untuk memantau kesehatan tanaman.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                color: Color(0xFF6C746E),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, color: Color(0xFF0D631B), size: 20),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // WASPADA MUSIM INI WIDGET
  // ==============================================================
  Widget _buildWaspadaSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: const [
                  Icon(Icons.shield_outlined, size: 18, color: Color(0xFF0D631B)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Waspada Musim Ini',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16.5,
                        color: Color(0xFF142018),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WaspadaMusimScreen(),
                  ),
                );
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: const [
                  Text(
                    'Lihat Semua',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      color: Color(0xFF0D631B),
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF0D631B)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Two Modern Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 12) / 2;

            return Row(
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _buildWaspadaCard(
                    title: 'Wereng Batang Cokelat',
                    subtitle: 'Waspadai serangan wereng pada tanaman padi',
                    imageAsset: 'assets/dashboard/wereng_coklat.jpg',
                    bgColor: const Color(0xFFFDF1E7),
                    borderColor: const Color(0xFFFFCCBC),
                    onTap: () => _showWaspadaDetail(
                      context,
                      title: 'Wereng Batang Cokelat',
                      category: 'Peringatan Hama',
                      detail:
                          'Wereng batang cokelat merupakan salah satu hama utama tanaman padi. Petani disarankan memeriksa pangkal rumpun padi dan permukaan air sawah secara teratur.',
                      advice: [
                        'Periksa tanaman pada pagi atau sore hari.',
                        'Bersihkan gulma di sekitar area sawah.',
                        'Hindari penggunaan pupuk nitrogen berlebihan.',
                        'Lakukan pengendalian terpadu sesuai anjuran penyuluh.',
                      ],
                      icon: Icons.bug_report_rounded,
                      color: const Color(0xFFC0392B),
                      bgColor: const Color(0xFFFFEBEE),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: cardWidth,
                  child: _buildWaspadaCard(
                    title: 'Tips Pengairan',
                    subtitle: 'Menjaga kelembapan tanah di musim kemarau',
                    imageAsset: 'assets/dashboard/tips_pengairan.jpg',
                    bgColor: const Color(0xFFEDF8EF),
                    borderColor: const Color(0xFFC8E6C9),
                    onTap: () => _showWaspadaDetail(
                      context,
                      title: 'Tips Pengairan Berkala',
                      category: 'Perawatan Tanaman',
                      detail:
                          'Pengairan yang teratur membantu menjaga pertumbuhan tanaman padi secara optimal. Pengaturan tinggi air yang tepat mendukung pembentukan anakan produktif.',
                      advice: [
                        'Jaga tinggi air agar tidak berlebihan pada fase anakan.',
                        'Lakukan pengeringan berkala untuk aerasi perakaran.',
                        'Periksa saluran drainase sawah secara rutin.',
                        'Sesuaikan suplai air dengan fase pertumbuhan tanaman.',
                      ],
                      icon: Icons.water_drop_rounded,
                      color: const Color(0xFF0D631B),
                      bgColor: const Color(0xFFE8F5E9),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildWaspadaCard({
    required String title,
    required String subtitle,
    required String imageAsset,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return _InteractiveScaleCard(
      onTap: onTap,
      child: Container(
        height: 104,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 0.9),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(26, 28, 28, 0.03),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imageAsset,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.image_outlined, color: Color(0xFF6C746E)),
              ),
            ),
            const SizedBox(width: 10),

            // Texts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: Color(0xFF142018),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      color: Color(0xFF6C746E),
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),

            // Chevron
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: Color(0xFF6C746E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // INFORMASI AREA PERTANIAN WIDGET
  // ==============================================================
  Widget _buildAreaInfoCard(BuildContext context) {
    return _InteractiveScaleCard(
      onTap: () => _showAreaInfoBottomSheet(context),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 155),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(26, 28, 28, 0.08),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/map_location.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Dark Emerald Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color.fromRGBO(6, 35, 12, 0.92),
                      Color.fromRGBO(13, 99, 27, 0.65),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.65, 1.0],
                  ),
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.location_on, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'INFORMASI AREA PERTANIAN',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            fontSize: 10.5,
                            color: Colors.white70,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Desa Rancapaku,\nKab. Tasikmalaya',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Bersama wujudkan pertanian padi yang lebih baik.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Detail',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  // ==============================================================
  // BOTTOM SHEETS (EXISTING LOGIC PRESERVED 100%)
  // ==============================================================
  void _showWaspadaDetail(
    BuildContext context, {
    required String title,
    required String category,
    required String detail,
    required List<String> advice,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 24, left: 24, right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: color,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Color(0xFF142018),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              detail,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                color: Color(0xFF40493D),
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Saran Tindakan',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF142018),
              ),
            ),
            const SizedBox(height: 12),
            ...advice.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF0D631B),
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          color: Color(0xFF40493D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D631B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Mengerti',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showAreaInfoBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 24, left: 24, right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEDF8EF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF0D631B),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INFORMASI PENDUKUNG',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF0D631B),
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'Informasi Area Pertanian',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Color(0xFF142018),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Lokasi: Desa Rancapaku, Tasikmalaya\n\n'
              'Informasi ini digunakan sebagai gambaran umum kondisi area pertanian pada studi kasus aplikasi pakar padi.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                color: Color(0xFF40493D),
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Fokus Pemantauan',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF142018),
              ),
            ),
            const SizedBox(height: 12),
            ...[
              'Kondisi daun dan anakan tanaman padi',
              'Kondisi batang dan pangkal rumpun tanaman',
              'Sistem pengairan dan drainase sawah',
              'Kelembapan tanah dan cuaca lokal',
              'Potensi hama musiman',
            ].map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.adjust_rounded,
                      color: Color(0xFF0D631B),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          color: Color(0xFF40493D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D631B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Mengerti',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Interactive scale card for tactile micro-interaction feedback when tapped.
class _InteractiveScaleCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _InteractiveScaleCard({required this.child, required this.onTap});

  @override
  State<_InteractiveScaleCard> createState() => _InteractiveScaleCardState();
}

class _InteractiveScaleCardState extends State<_InteractiveScaleCard> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = 0.97;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _scale = 1.0;
    });
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
