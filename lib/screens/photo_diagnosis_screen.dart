import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/vision_models.dart';
import '../services/knowledge_service.dart';
import '../services/vision_service.dart';
import 'diagnosa_screen.dart';
import 'photo_symptom_confirmation_screen.dart';

/// Screen for Photo Diagnosis: Entry, Native Camera/Gallery Picker, Preview,
/// Animated Analysis Loading, and Invalid/Zero-Symptom States.
class PhotoDiagnosisScreen extends StatefulWidget {
  final ImagePicker? imagePicker;
  final VisionService? visionService;
  final Future<KnowledgeBaseData> Function()? knowledgeBaseLoader;
  final File? initialImageFile;
  final Uint8List? initialImageBytes;

  const PhotoDiagnosisScreen({
    super.key,
    this.imagePicker,
    this.visionService,
    this.knowledgeBaseLoader,
    this.initialImageFile,
    this.initialImageBytes,
  });

  @override
  State<PhotoDiagnosisScreen> createState() => _PhotoDiagnosisScreenState();
}

enum _PhotoDiagnosisView {
  entry,
  preview,
  analyzing,
  invalidPhoto,
  zeroSymptoms,
}

class _PhotoDiagnosisScreenState extends State<PhotoDiagnosisScreen>
    with TickerProviderStateMixin {
  late final ImagePicker _picker;
  late final VisionService _visionService;

  _PhotoDiagnosisView _currentView = _PhotoDiagnosisView.entry;

  File? _imageFile;
  Uint8List? _imageBytes;
  int? _imageSizeBytes;
  String _imageFilename = 'padi_gejala.jpg';
  String? _imageMimeType;

  bool _isAnalyzing = false;
  String? _errorMessage;
  String _qualityNote = '';

  // Loading animation controllers
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  // Timed presentation stages for loading state (~12-14s latency)
  int _loadingStageIndex = 0;
  Timer? _stageTimer;

  static const List<String> _loadingStages = [
    'Menyiapkan foto tanaman padi...',
    'Mengamati kondisi visual tanaman...',
    'Mencocokkan tanda visual dengan gejala padi...',
    'Menyiapkan hasil pengamatan...',
  ];

  @override
  void initState() {
    super.initState();
    _picker = widget.imagePicker ?? ImagePicker();
    _visionService = widget.visionService ?? VisionService();

    // Initialize loading controllers
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // If initial image provided (for testing or external intent)
    if (widget.initialImageFile != null || widget.initialImageBytes != null) {
      _imageFile = widget.initialImageFile;
      _imageBytes = widget.initialImageBytes;
      if (_imageFile != null) {
        try {
          _imageSizeBytes = _imageFile!.lengthSync();
          final parts = _imageFile!.path.split(Platform.pathSeparator);
          if (parts.isNotEmpty) _imageFilename = parts.last;
        } catch (_) {}
      } else if (_imageBytes != null) {
        _imageSizeBytes = _imageBytes!.length;
      }
      _currentView = _PhotoDiagnosisView.preview;
    }
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isAnalyzing) return;

    setState(() {
      _errorMessage = null;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );

      if (picked == null) {
        // User cancelled picker
        return;
      }

      final bytes = await picked.readAsBytes();
      final file = File(picked.path);

      if (!mounted) return;

      debugPrint(
        '[VISION PICKER] name: "${picked.name}", mimeType: "${picked.mimeType}", path: "${picked.path}", size: ${bytes.length} bytes',
      );

      setState(() {
        _imageFile = file;
        _imageBytes = bytes;
        _imageSizeBytes = bytes.length;
        _imageFilename = picked.name.isNotEmpty ? picked.name : 'padi_gejala.jpg';
        _imageMimeType = picked.mimeType;
        _errorMessage = null; // Clear previous errors
        _currentView = _PhotoDiagnosisView.preview;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      String message = 'Gagal mengakses kamera atau galeri.';
      if (e.code == 'camera_access_denied') {
        message = 'Izin kamera ditolak. Silakan aktifkan izin kamera pada Pengaturan aplikasi.';
      } else if (e.code == 'photo_access_denied') {
        message = 'Izin galeri foto ditolak. Silakan aktifkan izin pada Pengaturan aplikasi.';
      }
      _showErrorSnackBar(message);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Terjadi kendala saat memilih foto: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Inter', color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFFD32F2F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _analyzePhoto() async {
    if (_isAnalyzing) return;
    if (_imageBytes == null && _imageFile == null) {
      _showErrorSnackBar('Silakan pilih foto terlebih dahulu.');
      return;
    }

    // Client-side file size validation (<= 2 MB)
    final size = _imageSizeBytes ?? _imageBytes?.length ?? 0;
    if (size > VisionService.maxFileSizeBytes) {
      final mb = (size / (1024 * 1024)).toStringAsFixed(1);
      setState(() {
        _errorMessage =
            'Ukuran foto ($mb MB) melebihi batas 2 MB. Silakan gunakan foto dengan ukuran lebih hemat.';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
      _currentView = _PhotoDiagnosisView.analyzing;
      _loadingStageIndex = 0;
    });

    // Start loading animations
    _rotationController.repeat();
    _pulseController.repeat(reverse: true);

    // Timed presentation stages (0-3s, 3-7s, 7-11s, 11s+)
    _stageTimer?.cancel();
    _stageTimer = Timer.periodic(const Duration(milliseconds: 3500), (timer) {
      if (!mounted) return;
      if (_loadingStageIndex < _loadingStages.length - 1) {
        setState(() {
          _loadingStageIndex++;
        });
      }
    });

    try {
      // 1. Load active symptoms dynamically from Knowledge Base
      final kbData = widget.knowledgeBaseLoader != null
          ? await widget.knowledgeBaseLoader!()
          : await KnowledgeService().loadKnowledgeBase();

      final activeSymptomIds = kbData.rules.map((r) => r.symptomId).toSet();
      final activeSymptoms = kbData.symptoms
          .where((s) => activeSymptomIds.contains(s.id))
          .toList();

      if (activeSymptoms.isEmpty) {
        throw const VisionValidationException('Basis pengetahuan gejala belum tersedia.');
      }

      // 2. Call backend Vision endpoint
      final response = await _visionService.diagnoseImage(
        imageFile: _imageFile,
        imageBytes: _imageBytes,
        filename: _imageFilename,
        mimeType: _imageMimeType,
        symptoms: activeSymptoms,
      );

      _stopLoadingAnimations();

      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _qualityNote = response.qualityNote;
      });

      // 3. Handle visual validity & symptoms
      if (!response.isPlantValid) {
        // SCREEN E: Invalid Photo State
        setState(() {
          _currentView = _PhotoDiagnosisView.invalidPhoto;
        });
        return;
      }

      if (response.detectedSymptoms.isEmpty) {
        // SCREEN E.2: Valid photo but ZERO detected symptoms
        setState(() {
          _currentView = _PhotoDiagnosisView.zeroSymptoms;
        });
        return;
      }

      // SCREEN F: Detected symptoms -> navigate to confirmation screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhotoSymptomConfirmationScreen(
            imageBytes: _imageBytes,
            imageFile: _imageFile,
            visionResponse: response,
            knowledgeBase: kbData,
          ),
        ),
      );
    } on VisionException catch (e) {
      _stopLoadingAnimations();
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _errorMessage = e.message;
        _currentView = _PhotoDiagnosisView.preview;
      });
      // Primary error presentation is the prominent inline error card in preview view.
    } catch (e) {
      _stopLoadingAnimations();
      if (!mounted) return;
      final msg = 'Terjadi kesalahan: $e';
      setState(() {
        _isAnalyzing = false;
        _errorMessage = msg;
        _currentView = _PhotoDiagnosisView.preview;
      });
      // Primary error presentation is the prominent inline error card in preview view.
    }
  }

  void _stopLoadingAnimations() {
    _stageTimer?.cancel();
    if (_rotationController.isAnimating) _rotationController.stop();
    if (_pulseController.isAnimating) _pulseController.stop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isAnalyzing,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _isAnalyzing) {
          _showErrorSnackBar('Sedang menganalisis foto, mohon tunggu beberapa saat...');
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF7),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF8FAF7),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF142018)),
            onPressed: _isAnalyzing
                ? null
                : () {
                    if (_currentView == _PhotoDiagnosisView.preview ||
                        _currentView == _PhotoDiagnosisView.invalidPhoto ||
                        _currentView == _PhotoDiagnosisView.zeroSymptoms) {
                      setState(() {
                        _currentView = _PhotoDiagnosisView.entry;
                        _errorMessage = null;
                      });
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
          ),
          title: const Text(
            'Diagnosa dari Foto',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF142018),
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _buildCurrentView(),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_currentView) {
      case _PhotoDiagnosisView.entry:
        return _buildEntryView();
      case _PhotoDiagnosisView.preview:
        return _buildPreviewView();
      case _PhotoDiagnosisView.analyzing:
        return _buildAnalyzingView();
      case _PhotoDiagnosisView.invalidPhoto:
        return _buildInvalidPhotoView();
      case _PhotoDiagnosisView.zeroSymptoms:
        return _buildZeroSymptomsView();
    }
  }

  // ==============================================================
  // SCREEN A: ENTRY VIEW
  // ==============================================================
  Widget _buildEntryView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Banner Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D631B), Color(0xFF1B8A32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(13, 99, 27, 0.20),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'AI VISION VERDANT',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFCDEFD5),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Foto Gejala\nTanaman Padi',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ambil foto bagian tanaman padi yang menunjukkan gejala untuk dibantu identifikasi secara otomatis oleh AI Vision.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFFE1F5E3),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Guidance Section
          const Text(
            'Panduan Pengambilan Foto',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF142018),
            ),
          ),
          const SizedBox(height: 12),

          _buildGuidanceItem(
            icon: Icons.zoom_in_rounded,
            title: 'Ambil Jarak Dekat (Close-up)',
            subtitle: 'Arahkan kamera dekat ke bercak daun, batang, atau malai yang tampak sakit.',
          ),
          const SizedBox(height: 10),
          _buildGuidanceItem(
            icon: Icons.wb_sunny_outlined,
            title: 'Pencahayaan Cukup',
            subtitle: 'Hindari bayangan gelap dan pastikan daun terlihat terang benderang.',
          ),
          const SizedBox(height: 10),
          _buildGuidanceItem(
            icon: Icons.center_focus_strong_rounded,
            title: 'Fokus dan Tidak Buram',
            subtitle: 'Pusatkan kamera pada gejala daun padi agar tanda visual terbaca tajam.',
          ),

          const SizedBox(height: 32),

          // Action Buttons
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded, size: 20),
              label: const Text(
                'Buka Kamera',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 20, color: Color(0xFF0D631B)),
              label: const Text(
                'Pilih dari Galeri',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D631B),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFBFE5C8), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGuidanceItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECE7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFEDF8EF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0D631B), size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Color(0xFF142018),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF6C746E),
                    height: 1.35,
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
  // SCREEN C: IMAGE PREVIEW VIEW
  // ==============================================================
  Widget _buildPreviewView() {
    final sizeKb = ((_imageSizeBytes ?? 0) / 1024).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tinjau Foto Tanaman',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF142018),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pastikan bagian tanaman padi yang bermasalah terlihat jelas dan tidak buram sebelum dianalisis.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF6C746E),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),

          // Image Preview Container
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 380),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE8ECE7), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(26, 28, 28, 0.08),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                if (_imageBytes != null)
                  Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.image_rounded, size: 48, color: Colors.white70),
                    ),
                  )
                else if (_imageFile != null)
                  Image.file(
                    _imageFile!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.image_rounded, size: 48, color: Colors.white70),
                    ),
                  )
                else
                  const Center(
                    child: Icon(Icons.image_not_supported_rounded, size: 48, color: Colors.grey),
                  ),

                // File Info Badge
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.70),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Ukuran: $sizeKb KB',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0EF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCDFD9)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Color(0xFFD32F2F), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: Color(0xFFB71C1C),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),

          // Actions
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.refresh_rounded, size: 18, color: Color(0xFF40493D)),
                    label: const Text(
                      'Ambil Ulang',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF40493D),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD4DFD6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _analyzePhoto,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text(
                      'Analisis Foto',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D631B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==============================================================
  // SCREEN D: ANALYZING / LOADING VIEW (~12-14s Latency)
  // ==============================================================
  Widget _buildAnalyzingView() {
    final currentStage = _loadingStages[_loadingStageIndex];

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rotating & Pulsing Emerald Analysis Ring
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RotationTransition(
                    turns: _rotationController,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF0D631B).withValues(alpha: 0.20),
                          width: 4,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0D631B),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDF8EF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF0D631B),
                        size: 34,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Dynamic timed presentation stage
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                currentStage,
                key: ValueKey<int>(_loadingStageIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: Color(0xFF142018),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Analisis dapat membutuhkan beberapa detik. Mohon tunggu...',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: Color(0xFF6C746E),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // SCREEN E: INVALID PHOTO VIEW (isPlantValid == false)
  // ==============================================================
  Widget _buildInvalidPhotoView() {
    final note = _qualityNote.isNotEmpty
        ? _qualityNote
        : 'Foto tidak teridentifikasi sebagai tanaman padi atau informasi visual kurang jelas.';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF4E5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.image_not_supported_rounded,
              color: Color(0xFFE65100),
              size: 38,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Foto Belum Dapat Dianalisis',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Color(0xFF142018),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            note,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: Color(0xFF6C746E),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),

          // Helpful Tips Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE8ECE7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Panduan Mengambil Foto yang Baik:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Color(0xFF142018),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '• Pastikan Anda memotret daun, pelepah, atau bagian tanaman padi.\n'
                  '• Ambil foto dari jarak lebih dekat dan hindari foto blur.\n'
                  '• Pastikan tanaman mendapatkan pencahayaan yang cukup terang.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    color: Color(0xFF40493D),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded, size: 19),
              label: const Text(
                'Ambil Foto Lagi',
                style: TextStyle(fontFamily: 'Inter', fontSize: 14.5, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const DiagnosaScreen(isTab: false),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFD4DFD6)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Gunakan Diagnosa Manual',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF40493D),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // SCREEN E.2: ZERO SYMPTOMS VIEW (isPlantValid == true && detectedSymptoms.isEmpty)
  // ==============================================================
  Widget _buildZeroSymptomsView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFEDF8EF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: Color(0xFF0D631B),
              size: 38,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Gejala Visual Belum Terdeteksi',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Color(0xFF142018),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Foto tanaman padi berhasil dikenali, namun AI belum menemukan gejala visual yang cocok dengan katalog penyakit resmi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: Color(0xFF6C746E),
              height: 1.45,
            ),
          ),
          if (_qualityNote.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8ECE7)),
              ),
              child: Text(
                'Catatan: $_qualityNote',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF40493D),
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded, size: 19),
              label: const Text(
                'Ambil Foto Lagi',
                style: TextStyle(fontFamily: 'Inter', fontSize: 14.5, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () async {
                // Open confirmation screen with zero preselected symptoms, allowing user to manually pick symptoms
                try {
                  final kb = widget.knowledgeBaseLoader != null
                      ? await widget.knowledgeBaseLoader!()
                      : await KnowledgeService().loadKnowledgeBase();

                  if (!mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PhotoSymptomConfirmationScreen(
                        imageBytes: _imageBytes,
                        imageFile: _imageFile,
                        visionResponse: VisionDiagnosisResponse(
                          success: true,
                          isPlantValid: true,
                          qualityNote: _qualityNote,
                          detectedSymptoms: const [],
                        ),
                        knowledgeBase: kb,
                      ),
                    ),
                  );
                } catch (e) {
                  _showErrorSnackBar('Gagal memuat basis pengetahuan: $e');
                }
              },
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Color(0xFF0D631B)),
              label: const Text(
                'Tambahkan Gejala Manual',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D631B),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFBFE5C8), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const DiagnosaScreen(isTab: false),
                ),
              );
            },
            child: const Text(
              'Beralih ke Diagnosa Manual Penuh',
              style: TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFF6C746E),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
