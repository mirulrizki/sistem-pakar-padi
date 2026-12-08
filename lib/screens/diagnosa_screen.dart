import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/cf_engine.dart';
import '../services/knowledge_service.dart';
import '../models/models.dart';
import 'result_screen.dart';

/// Redesigned Manual Diagnosis Screen for Verdant.
/// Aligned with the visual reference mockup and Verdant Agricultural Design Language:
/// - Clean off-white surface (#F8FAF7)
/// - Top header with dynamic back button (when not in tab), title, and user profile avatar
/// - Soft mint guidance card with botanical styling
/// - 3 Dynamic summary status cards (Total Gejala, Status Pilihan, Certainty Factor)
/// - Categorized symptom sections (Daun, Malai, Batang, Pertumbuhan/Hama, Gejala Lainnya)
/// - Modern symptom cards with unselected vs selected contrast, botanical line icons, and + / ✓ buttons
/// - Segmented confidence pills (Tidak Tahu, Sedikit Yakin, Cukup Yakin, Yakin) with zero loss of options
/// - Responsive floating bottom action panel with tab-aware positioning and dynamic scroll padding
/// - 100% preservation of CFEngine calculation, dynamic KnowledgeService data, and ResultScreen navigation
class DiagnosaScreen extends StatefulWidget {
  final bool isTab;
  final Function(int)? onNavigate;
  final List<Symptom>? initialSymptoms;
  final Future<KnowledgeBaseData> Function()? knowledgeBaseLoader;

  const DiagnosaScreen({
    super.key,
    this.isTab = false,
    this.onNavigate,
    this.initialSymptoms,
    this.knowledgeBaseLoader,
  });

  @override
  State<DiagnosaScreen> createState() => _DiagnosaScreenState();
}

class _DiagnosaScreenState extends State<DiagnosaScreen> {
  bool _isProcessing = false;
  bool _isLoadingSymptoms = true;
  String? _symptomsError;
  List<Symptom> _allSymptoms = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialSymptoms != null && widget.initialSymptoms!.isNotEmpty) {
      _allSymptoms = widget.initialSymptoms!
          .map(
            (s) => Symptom(
              id: s.id,
              title: s.title,
              description: s.description,
              isSelected: s.isSelected,
              confidence: s.confidence,
            ),
          )
          .toList();
      _isLoadingSymptoms = false;
    } else {
      _loadDynamicSymptoms();
    }
  }

  Future<void> _loadDynamicSymptoms() async {
    setState(() {
      _isLoadingSymptoms = true;
      _symptomsError = null;
    });

    try {
      final kbData = widget.knowledgeBaseLoader != null
          ? await widget.knowledgeBaseLoader!()
          : await KnowledgeService().loadKnowledgeBase();

      // Filter active symptoms: only symptoms referenced in at least 1 rule
      final activeSymptomIds = kbData.rules.map((r) => r.symptomId).toSet();

      final activeSymptoms = kbData.symptoms
          .where((s) => activeSymptomIds.contains(s.id))
          .toList();

      // Deterministic sort by ID (G01, G02, G03, ...)
      activeSymptoms.sort((a, b) => a.id.compareTo(b.id));

      if (mounted) {
        setState(() {
          _allSymptoms = activeSymptoms
              .map(
                (s) => Symptom(
                  id: s.id,
                  title: 'Gejala ${s.id}',
                  description: s.description,
                ),
              )
              .toList();
          _isLoadingSymptoms = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _symptomsError =
              'Gagal memuat daftar gejala dari server. Periksa koneksi internet Anda dan coba lagi.';
          _isLoadingSymptoms = false;
        });
      }
    }
  }

  void _resetDiagnosis() {
    setState(() {
      for (var s in _allSymptoms) {
        s.isSelected = false;
        s.confidence = 0.0;
      }
    });
  }

  Future<void> _showDiagnosisLoading([ValueNotifier<int>? stepNotifier]) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.50),
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            elevation: 0,
            child: _CfAnalysisLoadingDialog(stepNotifier: stepNotifier),
          ),
        );
      },
    );
  }

  Future<bool?> _showSingleSymptomWarningDialog() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF4E5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFE65100),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Gejala Masih Sedikit',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF142018),
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Diagnosis akan lebih akurat jika Anda memilih lebih dari satu gejala yang sesuai dengan kondisi tanaman padi.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: Color(0xFF40493D),
              height: 1.45,
            ),
          ),
          actionsPadding: const EdgeInsets.only(right: 16, bottom: 16, left: 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Pilih Gejala Lagi',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFF0D631B),
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Lanjutkan',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _processDiagnosa() async {
    if (_isProcessing) return;

    Map<String, double> userSymptoms = {};

    bool anySelected = false;
    for (var s in _allSymptoms) {
      if (s.isSelected) {
        userSymptoms[s.id] = s.confidence;
        anySelected = true;
      }
    }

    if (!anySelected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih minimal satu gejala terlebih dahulu.',
            style: TextStyle(fontFamily: 'Inter', color: Colors.white),
          ),
          backgroundColor: Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (userSymptoms.length == 1) {
      final shouldContinue = await _showSingleSymptomWarningDialog();
      if (shouldContinue != true) {
        return;
      }
    }

    if (!mounted) return;

    setState(() {
      _isProcessing = true;
    });

    final stepNotifier = ValueNotifier<int>(1);
    final stopwatch = Stopwatch()..start();
    bool dialogOpen = true;

    void closeDialogSafely() {
      if (dialogOpen && mounted) {
        dialogOpen = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    // Show loading dialog with initial Step 1 (Membaca gejala)
    _showDiagnosisLoading(stepNotifier);

    // Yield to allow UI frame to render dialog and start rotation smoothly
    await Future.delayed(const Duration(milliseconds: 80));

    try {
      // Step 1: Membaca gejala & loading basis pengetahuan
      final kbData = widget.knowledgeBaseLoader != null
          ? await widget.knowledgeBaseLoader!()
          : await KnowledgeService().loadKnowledgeBase();

      // Step 2: Menghitung CF (aktif tepat SEBELUM CFEngine dihitung)
      stepNotifier.value = 2;
      // Yield frame render for Step 2 visual state
      await Future.delayed(const Duration(milliseconds: 50));

      final engine = CFEngine();
      final result = engine.calculateWithKnowledgeBase(
        userSymptoms: userSymptoms,
        diseases: kbData.diseases,
        rules: kbData.rules,
      );

      // Step 3: Menentukan hasil (aktif SETELAH DiagnosisResult diperoleh)
      stepNotifier.value = 3;

      // Minimum visible duration (1500ms total) sebagai presentation guard agar animasi & step terlihat jelas
      final elapsed = stopwatch.elapsedMilliseconds;
      const minDuration = 1500;
      if (elapsed < minDuration) {
        await Future.delayed(Duration(milliseconds: minDuration - elapsed));
      }

      // Tandai Step 3 completed dan picu completion pulse pada emblem
      stepNotifier.value = 4;
      // Hold 300ms setelah Step 3 selesai
      await Future.delayed(const Duration(milliseconds: 300));

      // Close loading dialog safely (guaranteed single pop)
      closeDialogSafely();

      setState(() {
        _isProcessing = false;
      });

      if (!mounted) return;

      if (result != null) {
        final shouldReset = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                ResultScreen(result: result, method: 'Manual'),
          ),
        );

        if (shouldReset == true) {
          _resetDiagnosis();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gejala yang dipilih tidak cukup untuk mendeteksi penyakit.',
            ),
          ),
        );
      }
    } catch (e) {
      closeDialogSafely();

      setState(() {
        _isProcessing = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal memuat basis pengetahuan. Periksa koneksi dan coba lagi.',
            style: TextStyle(fontFamily: 'Inter', color: Colors.white),
          ),
          backgroundColor: Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      stepNotifier.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _allSymptoms.where((s) => s.isSelected).length;

    // Responsive bottom positioning & padding calculations:
    // When isTab == true, DiagnosaScreen is the body of MainNavigationScreen (Scaffold with extendBody: true).
    // The parent Scaffold automatically injects the top edge of the floating bottom navigation bar
    // (navBarHeight + navBarBottomMargin + safeAreaBottom) directly into mediaQuery.padding.bottom.
    // Therefore, mediaQuery.padding.bottom is the exact single source of truth for the navbar top edge.
    final mediaQuery = MediaQuery.of(context);
    const double targetGap = 12.0;

    final double bottomNavOffset = widget.isTab
        ? mediaQuery.padding.bottom + targetGap
        : (mediaQuery.padding.bottom > 0
            ? mediaQuery.padding.bottom + targetGap
            : 16.0);

    const double actionPanelHeight = 60.0;
    final double totalBottomScrollPadding = actionPanelHeight + bottomNavOffset + 20.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7), // Clean Verdant off-white
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // 1. Top Header & Scrollable List
            Column(
              children: [
                // Top App Bar
                _buildTopAppBar(context),

                // Main Scrollable Content
                Expanded(
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: 20.0,
                          right: 20.0,
                          top: 14.0,
                          bottom: totalBottomScrollPadding,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // Card panduan pengisian
                            _buildGuidanceCard(),
                            const SizedBox(height: 16),

                            if (_isLoadingSymptoms) ...[
                              const SizedBox(height: 48),
                              const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: Color(0xFF0D631B),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'Memuat daftar gejala tanaman padi...',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13.5,
                                        color: Color(0xFF6C746E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else if (_symptomsError != null) ...[
                              const SizedBox(height: 36),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: 44,
                                      color: Color(0xFFBA1A1A),
                                    ),
                                    const SizedBox(height: 14),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Text(
                                        _symptomsError!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13.5,
                                          color: Color(0xFF40493D),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: _loadDynamicSymptoms,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0D631B),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        elevation: 0,
                                      ),
                                      icon: const Icon(Icons.refresh_rounded, size: 18),
                                      label: const Text(
                                        'Coba Lagi',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Summary card row (3 items)
                              _buildSummaryRow(selectedCount),
                              const SizedBox(height: 8),

                              // Gejala Daun
                              ..._buildSymptomsSection(
                                'GEJALA DAUN',
                                Icons.spa_rounded,
                                'Daun',
                                subtitle: 'Menilai kondisi daun padi',
                              ),

                              // Gejala Malai & Gabah
                              ..._buildSymptomsSection(
                                'GEJALA MALAI & GABAH',
                                Icons.grain_rounded,
                                'Malai',
                                subtitle: 'Kondisi malai & bulir',
                              ),

                              // Gejala Batang
                              ..._buildSymptomsSection(
                                'GEJALA BATANG',
                                Icons.view_agenda_outlined,
                                'Batang',
                                subtitle: 'Kondisi batang & pelepah',
                              ),

                              // Gejala Pertumbuhan & Hama
                              ..._buildSymptomsSection(
                                'GEJALA PERTUMBUHAN & HAMA',
                                Icons.bug_report_outlined,
                                'Pertumbuhan',
                                subtitle: 'Postur & hama tanaman',
                              ),

                              // Gejala Lainnya (Dynamic Firestore Fallback)
                              ..._buildSymptomsSection(
                                'GEJALA LAINNYA',
                                Icons.nature_outlined,
                                'Lainnya',
                                subtitle: 'Gejala tambahan tanaman',
                              ),
                            ],
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 2. Floating Action Bottom Panel
            if (!_isLoadingSymptoms && _symptomsError == null)
              _buildBottomActionPanel(
                context,
                selectedCount: selectedCount,
                bottomNavOffset: bottomNavOffset,
              ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // TOP APP BAR WIDGET
  // ==============================================================
  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAF7),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Back button / Brand icon & Title
          Expanded(
            child: Row(
              children: [
                if (widget.isTab)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDF8EF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Color(0xFF0D631B),
                      size: 22,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE8ECE7), width: 1),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(26, 28, 28, 0.04),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF0D631B),
                        size: 20,
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Diagnosa Manual',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 18.5,
                          color: Color(0xFF142018),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pilih gejala yang terlihat pada tanaman padi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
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

          // Right: User Avatar
          GestureDetector(
            onTap: () => widget.onNavigate?.call(3),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCDEFD5),
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/user_avatar.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.person, color: Color(0xFF0D631B)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // CARD PANDUAN PENGISIAN WIDGET
  // ==============================================================
  Widget _buildGuidanceCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Reserve space on the right for the rice plant foliage illustration
        final double rightSpacing = constraints.maxWidth > 340 ? 68.0 : 42.0;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFEDF8EF),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(26, 28, 28, 0.04),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          // Foreground border covers outer edges completely, eliminating any subpixel seam
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFCDEFD5), width: 1.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // 1. Background illustration with rice leaves & landscape on the right
              // Negative bleed ensures zero subpixel seam at any screen resolution/DPI
              Positioned(
                top: -2,
                bottom: -2,
                left: -2,
                right: -2,
                child: Image.asset(
                  'assets/dashboard/guidance_card_bg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFFEDF8EF),
                  ),
                ),
              ),

              // 2. Soft mint wash on the left to guarantee optimal text contrast
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFFEDF8EF).withValues(alpha: 0.95),
                        const Color(0xFFEDF8EF).withValues(alpha: 0.88),
                        const Color(0xFFEDF8EF).withValues(alpha: 0.25),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.52, 0.76, 1.0],
                    ),
                  ),
                ),
              ),

              // 3. Foreground Content: Info circle badge, Title, and Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Solid dark-green circular badge with bold 'i'
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0D631B),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(13, 99, 27, 0.22),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'i',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Title & Description
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: rightSpacing),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Panduan Pengisian',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.w800,
                                fontSize: 16.5,
                                color: Color(0xFF142018),
                                letterSpacing: -0.2,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Pilih gejala yang sesuai, lalu tentukan tingkat keyakinan berdasarkan kondisi tanaman yang diamati.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF38443A),
                                height: 1.45,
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
      },
    );
  }

  // ==============================================================
  // SUMMARY STATUS ROW (3 CARDS)
  // ==============================================================
  Widget _buildSummaryRow(int selectedCount) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            Icons.format_list_bulleted_rounded,
            '${_allSymptoms.length} Gejala',
            'Total Gejala',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            Icons.check_circle_outline_rounded,
            '$selectedCount Dipilih',
            'Status Pilihan',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            Icons.tune_rounded,
            'Metode CF',
            'Certainty Factor',
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECE8), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.03),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFFEDF8EF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0D631B), size: 15),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF142018),
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 9.5,
                      color: Color(0xFF6C746E),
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
  // SECTION CATEGORY HEADERS & SYMPTOM CARDS
  // ==============================================================
  Widget _buildSectionHeader(String title, IconData icon, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 12.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool showSubtitle =
              constraints.maxWidth >= 360 && subtitle != null && subtitle.isNotEmpty;

          return Row(
            children: [
              Icon(icon, color: const Color(0xFF0D631B), size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: Color(0xFF0D631B),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (showSubtitle) ...[
                Expanded(
                  child: Container(
                    height: 1,
                    color: const Color(0xFFE4EAE5),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10.5,
                    color: Color(0xFF6C746E),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildSymptomsByCategory(String category) {
    List<Symptom> categorySymptoms;
    if (category == 'Daun') {
      const ids = ['G01', 'G04', 'G07', 'G09', 'G10'];
      categorySymptoms = _allSymptoms.where((s) => ids.contains(s.id)).toList();
    } else if (category == 'Malai') {
      const ids = ['G02', 'G03'];
      categorySymptoms = _allSymptoms.where((s) => ids.contains(s.id)).toList();
    } else if (category == 'Batang') {
      const ids = ['G05', 'G11', 'G12'];
      categorySymptoms = _allSymptoms.where((s) => ids.contains(s.id)).toList();
    } else if (category == 'Pertumbuhan') {
      const ids = ['G06', 'G08', 'G13'];
      categorySymptoms = _allSymptoms.where((s) => ids.contains(s.id)).toList();
    } else {
      // Fallback: any symptom not matching defined categories
      const definedIds = {
        'G01', 'G04', 'G07', 'G09', 'G10',
        'G02', 'G03',
        'G05', 'G11', 'G12',
        'G06', 'G08', 'G13',
      };
      categorySymptoms = _allSymptoms
          .where((s) => !definedIds.contains(s.id))
          .toList();
    }

    return categorySymptoms
        .map(
          (symptom) => _SymptomCard(
            symptom: symptom,
            onChanged: (isSelected, confidence) {
              setState(() {
                symptom.isSelected = isSelected;
                symptom.confidence = confidence;
              });
            },
          ),
        )
        .toList();
  }

  List<Widget> _buildSymptomsSection(
    String categoryTitle,
    IconData icon,
    String categoryKey, {
    String? subtitle,
  }) {
    final cards = _buildSymptomsByCategory(categoryKey);
    if (cards.isEmpty) return [];
    return [
      _buildSectionHeader(categoryTitle, icon, subtitle: subtitle),
      ...cards,
    ];
  }

  // ==============================================================
  // FLOATING BOTTOM ACTION PANEL WIDGET
  // ==============================================================
  Widget _buildBottomActionPanel(
    BuildContext context, {
    required int selectedCount,
    required double bottomNavOffset,
  }) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: bottomNavOffset,
      child: Container(
        key: const Key('diagnosa_floating_action_panel'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE7ECE8), width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(26, 28, 28, 0.08),
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left: Status Icon & Dynamic Copy
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selectedCount > 0 ? const Color(0xFFEDF8EF) : const Color(0xFFF2F4F2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.analytics_rounded,
                color: selectedCount > 0 ? const Color(0xFF0D631B) : const Color(0xFF8C9388),
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedCount == 0
                        ? '0 gejala dipilih'
                        : '$selectedCount gejala dipilih.',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: selectedCount == 0 ? const Color(0xFF6C746E) : const Color(0xFF142018),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedCount == 0
                        ? 'Pilih minimal satu gejala'
                        : 'Lanjutkan proses diagnosis.',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10.5,
                      color: Color(0xFF6C746E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right: Interactive Process Button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: selectedCount == 0
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pilih minimal satu gejala terlebih dahulu.',
                              style: TextStyle(fontFamily: 'Inter', color: Colors.white),
                            ),
                            backgroundColor: Color(0xFFD32F2F),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    : (_isProcessing ? null : _processDiagnosa),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: selectedCount > 0
                        ? const LinearGradient(
                            colors: [Color(0xFF0D631B), Color(0xFF167A3F)],
                          )
                        : null,
                    color: selectedCount == 0 ? const Color(0xFFD6DCD7) : null,
                    boxShadow: selectedCount > 0
                        ? [
                            BoxShadow(
                              color: const Color(0xFF0D631B).withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Proses Diagnosa',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: selectedCount > 0 ? Colors.white : const Color(0xFF8C9388),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: selectedCount > 0 ? Colors.white : const Color(0xFF8C9388),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Redesigned Symptom Card Widget
/// Highlights contrast between unselected vs selected states with smooth transitions.
class _SymptomCard extends StatefulWidget {
  final Symptom symptom;
  final Function(bool isSelected, double confidence) onChanged;

  const _SymptomCard({required this.symptom, required this.onChanged});

  @override
  State<_SymptomCard> createState() => _SymptomCardState();
}

class _SymptomCardState extends State<_SymptomCard> {
  double _cardScale = 1.0;

  IconData _getCategoryIcon(String id) {
    if (['G01', 'G04', 'G07', 'G09', 'G10'].contains(id)) {
      return Icons.spa_rounded;
    } else if (['G02', 'G03'].contains(id)) {
      return Icons.grain_rounded;
    } else if (['G05', 'G11', 'G12'].contains(id)) {
      return Icons.view_agenda_outlined;
    } else if (['G06', 'G08', 'G13'].contains(id)) {
      return Icons.bug_report_outlined;
    } else {
      return Icons.nature_outlined;
    }
  }

  void _onCardTap() {
    setState(() {
      _cardScale = 0.98;
    });
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() {
          _cardScale = 1.0;
        });
      }
    });

    if (widget.symptom.isSelected) {
      widget.onChanged(false, 0.0);
    } else {
      // Retain existing behavior: default confidence 0.8 (Yakin) on first select
      widget.onChanged(true, 0.8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSel = widget.symptom.isSelected;
    final icon = _getCategoryIcon(widget.symptom.id);

    return AnimatedScale(
      scale: _cardScale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isSel ? const Color(0xFFF4FAF5) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSel ? const Color(0xFF0D631B) : const Color(0xFFE7ECE8),
            width: isSel ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSel
                  ? const Color(0xFF0D631B).withValues(alpha: 0.06)
                  : const Color.fromRGBO(26, 28, 28, 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clickable card header (Toggles selection)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _onCardTap,
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Botanical Icon
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFFEDF8EF) : const Color(0xFFF2F5F2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: const Color(0xFF0D631B),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Symptom ID & Full Description
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.symptom.id,
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: Color(0xFF0D631B),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.symptom.description,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF142018),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Circle Selection Toggle (+ vs ✓)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFF0D631B) : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel ? const Color(0xFF0D631B) : const Color(0xFFBFE5C8),
                            width: 1.5,
                          ),
                        ),
                        child: isSel
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                            : const Icon(Icons.add_rounded, color: Color(0xFF0D631B), size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Confidence Selector (Active when selected)
            if (isSel) ...[
              Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 1,
                      color: const Color(0xFFE4EAE5),
                      margin: const EdgeInsets.only(bottom: 12),
                    ),
                    const Text(
                      'Tingkat Keyakinan:',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6C746E),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 4 Segmented Confidence Buttons with uniform height and solid responsive grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double gap = 8.0;
                        const double buttonHeight = 38.0;

                        // Mobile: 2 equal columns in 2 rows. Wide/Tablet: 4 columns in 1 row.
                        final bool isWide = constraints.maxWidth >= 480;
                        final double buttonWidth = isWide
                            ? (constraints.maxWidth - (3 * gap)) / 4
                            : (constraints.maxWidth - gap) / 2;

                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: _buildConfidencePill('Tidak Tahu', 0.2),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: _buildConfidencePill('Sedikit Yakin', 0.4),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: _buildConfidencePill('Cukup Yakin', 0.6),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: _buildConfidencePill('Yakin', 0.8),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConfidencePill(String label, double value) {
    final bool isPillActive = widget.symptom.isSelected && widget.symptom.confidence == value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isPillActive) {
            // Deselects if tapped again
            widget.onChanged(false, 0.0);
          } else {
            widget.onChanged(true, value);
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isPillActive ? const Color(0xFF0D631B) : const Color(0xFFF9FBF9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isPillActive ? const Color(0xFF0D631B) : const Color(0xFFD4DFD6),
              width: 1.2,
            ),
            boxShadow: isPillActive
                ? [
                    BoxShadow(
                      color: const Color(0xFF0D631B).withValues(alpha: 0.22),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color.fromRGBO(26, 28, 28, 0.02),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: isPillActive ? FontWeight.bold : FontWeight.w600,
              color: isPillActive ? Colors.white : const Color(0xFF38463B),
            ),
          ),
        ),
      ),
    );
  }
}

/// Redesigned Certainty Factor Analysis Loading Dialog for Verdant
class _CfAnalysisLoadingDialog extends StatefulWidget {
  final ValueNotifier<int>? stepNotifier;

  const _CfAnalysisLoadingDialog({this.stepNotifier});

  @override
  State<_CfAnalysisLoadingDialog> createState() =>
      _CfAnalysisLoadingDialogState();
}

class _CfAnalysisLoadingDialogState extends State<_CfAnalysisLoadingDialog>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  int _currentStep = 1;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.stepNotifier?.value ?? 1;
    widget.stepNotifier?.addListener(_onStepUpdate);

    // Continuous linear rotation for the analysis ring (smooth without stutter)
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Gentle breathing pulse for the center emblem (0.97 <-> 1.0)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _onStepUpdate() {
    if (!mounted) return;
    setState(() {
      _currentStep = widget.stepNotifier?.value ?? _currentStep;
    });

    // If completed (step == 4), stop continuous rotation and pulse emblem
    if (_currentStep == 4) {
      _rotationController.stop();
      _pulseController.stop();
      _pulseController
          .animateTo(
        1.06,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
      )
          .then((_) {
        if (mounted) {
          _pulseController.animateTo(
            1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeIn,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    widget.stepNotifier?.removeListener(_onStepUpdate);
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final modalWidth = math.min(screenWidth - 48, 330.0);

    return Center(
      child: Container(
        width: modalWidth,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.12),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Center Emblem with Continuous Linear Rotating Analysis Ring
            Stack(
              alignment: Alignment.center,
              children: [
                // Rotating Ring
                AnimatedBuilder(
                  animation: _rotationController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(104, 104),
                      painter: _CfAnalysisRingPainter(
                        progress: _rotationController.value,
                      ),
                    );
                  },
                ),

                // Center Emblem with subtle breathing pulse
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFEDF8EF),
                          Color(0xFFE1F2E5),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFFCDE8D3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF0D631B).withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const CustomPaint(
                      size: Size(74, 74),
                      painter: _BotanicalCircuitPainter(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Title
            const Text(
              'Menganalisis Gejala',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w800,
                fontSize: 19,
                color: Color(0xFF142018),
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              _currentStep >= 3
                  ? 'Menentukan hasil diagnosis...'
                  : 'Sistem sedang menghitung tingkat keyakinan menggunakan metode Certainty Factor.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                height: 1.45,
                color: Color(0xFF6C746E),
              ),
            ),
            const SizedBox(height: 24),

            // 3-Step Timeline Indicator
            _buildStepTimeline(_currentStep),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTimeline(int currentStep) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalWidth = constraints.maxWidth;
        final double colWidth = totalWidth / 3;
        final double c1 = colWidth * 0.5;
        final double c2 = colWidth * 1.5;
        final double c3 = colWidth * 2.5;

        const double nodeRadius = 12.0;

        final bool step1Done = currentStep >= 2;
        final bool step2Done = currentStep >= 3;
        final bool step3Done = currentStep >= 4;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Nodes & Connecting Lines Row
            SizedBox(
              height: 24,
              child: Stack(
                children: [
                  // Connecting Line 1 (Node 1 -> Node 2)
                  Positioned(
                    left: c1 + nodeRadius,
                    width: (c2 - nodeRadius) - (c1 + nodeRadius),
                    top: 10.75,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: step1Done
                            ? const Color(0xFF0D631B)
                            : const Color(0xFFDDEEE1),
                        borderRadius: BorderRadius.circular(1.25),
                      ),
                    ),
                  ),

                  // Connecting Line 2 (Node 2 -> Node 3)
                  Positioned(
                    left: c2 + nodeRadius,
                    width: (c3 - nodeRadius) - (c2 + nodeRadius),
                    top: 10.75,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: step2Done
                            ? const Color(0xFF0D631B)
                            : const Color(0xFFDDEEE1),
                        borderRadius: BorderRadius.circular(1.25),
                      ),
                    ),
                  ),

                  // Node 1 (Membaca gejala)
                  Positioned(
                    left: c1 - nodeRadius,
                    top: 0,
                    child: _buildTimelineNode(
                      isCompleted: currentStep >= 1,
                      isActive: currentStep == 1,
                    ),
                  ),

                  // Node 2 (Menghitung CF)
                  Positioned(
                    left: c2 - nodeRadius,
                    top: 0,
                    child: _buildTimelineNode(
                      isCompleted: currentStep >= 2,
                      isActive: currentStep == 2,
                    ),
                  ),

                  // Node 3 (Menentukan hasil)
                  Positioned(
                    left: c3 - nodeRadius,
                    top: 0,
                    child: _buildTimelineNode(
                      isCompleted: step3Done,
                      isActive: currentStep == 3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Step Labels Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Membaca\ngejala',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0D631B),
                      height: 1.25,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Menghitung\nCF',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight:
                          currentStep >= 2 ? FontWeight.w700 : FontWeight.w500,
                      color: currentStep >= 2
                          ? const Color(0xFF0D631B)
                          : const Color(0xFF8C9388),
                      height: 1.25,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Menentukan\nhasil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight:
                          currentStep >= 3 ? FontWeight.w700 : FontWeight.w500,
                      color: currentStep >= 3
                          ? const Color(0xFF0D631B)
                          : const Color(0xFF8C9388),
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTimelineNode({
    required bool isCompleted,
    required bool isActive,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCompleted ? const Color(0xFF0D631B) : Colors.white,
        border: Border.all(
          color: (isCompleted || isActive)
              ? const Color(0xFF0D631B)
              : const Color(0xFFDDEEE1),
          width: 2.2,
        ),
        boxShadow: (isCompleted || isActive)
            ? [
                BoxShadow(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.18),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 14,
              )
            : (isActive
                ? Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF0D631B),
                    ),
                  )
                : null),
      ),
    );
  }
}

/// Continuous Linear Rotating Ring Painter for CF Analysis
class _CfAnalysisRingPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  const _CfAnalysisRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double radius = (size.width - 4.0) / 2;

    // 1. Soft Mint Background Track (Full 360 degree circle)
    final trackPaint = Paint()
      ..color = const Color(0xFFDDEEE1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawCircle(Offset(cx, cy), radius, trackPaint);

    // 2. Rotating Emerald Arc with gap (approx 150 degrees)
    final double startAngle = progress * 2 * math.pi;
    const double sweepAngle = math.pi * 0.83; // ~150 degrees arc

    final arcRect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);
    final arcPaint = Paint()
      ..color = const Color(0xFF0D631B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, arcPaint);

    // 3. Glowing Leading Dot at the tip of the arc
    final double tipAngle = startAngle + sweepAngle;
    final double dotX = cx + radius * math.cos(tipAngle);
    final double dotY = cy + radius * math.sin(tipAngle);

    // Soft glow halo
    final glowPaint = Paint()
      ..color = const Color(0xFF0D631B).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(dotX, dotY), 5.5, glowPaint);

    // Inner crisp dot
    final dotPaint = Paint()
      ..color = const Color(0xFF0D631B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(dotX, dotY), 3.4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _CfAnalysisRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Botanical Leaf + Circuit Vector Painter for Verdant Analysis Emblem
class _BotanicalCircuitPainter extends CustomPainter {
  const _BotanicalCircuitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;

    final fillPaint = Paint()
      ..color = const Color(0xFF0D631B)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF0D631B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final thinStroke = Paint()
      ..color = const Color(0xFF0D631B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Stem circuit path with electronic 90-degree trace
    final stemPath = Path()
      ..moveTo(cx + 6, cy + 18)
      ..lineTo(cx, cy + 18)
      ..lineTo(cx, cy + 5);
    canvas.drawPath(stemPath, strokePaint);

    // Solder pad at stem end
    canvas.drawCircle(Offset(cx + 6, cy + 18), 2.2, fillPaint);

    // Additional branch trace
    final branchTrace = Path()
      ..moveTo(cx, cy + 12)
      ..lineTo(cx - 7, cy + 12)
      ..lineTo(cx - 7, cy + 17);
    canvas.drawPath(branchTrace, thinStroke);
    canvas.drawCircle(Offset(cx - 7, cy + 17), 1.8, fillPaint);

    // Left leaf (pointed oval)
    final leftLeaf = Path()
      ..moveTo(cx, cy + 5)
      ..cubicTo(cx - 18, cy + 2, cx - 22, cy - 14, cx - 8, cy - 18)
      ..cubicTo(cx - 2, cy - 10, cx - 2, cy - 2, cx, cy + 5)
      ..close();
    canvas.drawPath(leftLeaf, fillPaint);

    // Cutout/vein circuit inside left leaf
    final leftVeinPaint = Paint()
      ..color = const Color(0xFFEDF8EF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final leftVein = Path()
      ..moveTo(cx - 3, cy + 1)
      ..lineTo(cx - 11, cy - 8)
      ..lineTo(cx - 7, cy - 13);
    canvas.drawPath(leftVein, leftVeinPaint);
    canvas.drawCircle(
      Offset(cx - 7, cy - 13),
      1.5,
      Paint()
        ..color = const Color(0xFFEDF8EF)
        ..style = PaintingStyle.fill,
    );

    // Right leaf (larger, dominant)
    final rightLeaf = Path()
      ..moveTo(cx, cy + 5)
      ..cubicTo(cx + 6, cy - 4, cx + 22, cy - 8, cx + 18, cy - 22)
      ..cubicTo(cx + 6, cy - 20, cx - 1, cy - 10, cx, cy + 5)
      ..close();
    canvas.drawPath(rightLeaf, fillPaint);

    // Cutout/vein circuit inside right leaf
    final rightVeinPaint = Paint()
      ..color = const Color(0xFFEDF8EF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final rightVein = Path()
      ..moveTo(cx + 2, cy)
      ..lineTo(cx + 10, cy - 9)
      ..lineTo(cx + 14, cy - 16);
    canvas.drawPath(rightVein, rightVeinPaint);
    canvas.drawCircle(
      Offset(cx + 14, cy - 16),
      1.6,
      Paint()
        ..color = const Color(0xFFEDF8EF)
        ..style = PaintingStyle.fill,
    );

    // Second circuit node in right leaf
    final rightSubVein = Path()
      ..moveTo(cx + 8, cy - 7)
      ..lineTo(cx + 5, cy - 12);
    canvas.drawPath(rightSubVein, rightVeinPaint);
    canvas.drawCircle(
      Offset(cx + 5, cy - 12),
      1.3,
      Paint()
        ..color = const Color(0xFFEDF8EF)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
