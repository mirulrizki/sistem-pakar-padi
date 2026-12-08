import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/history_service.dart';
import '../utils/url_launcher_helper.dart';
import '../widgets/diagnosis/cf_confidence_ring.dart';

/// Screen A: Hasil Diagnosa
///
/// Implements the "Verdant Diagnostic Intelligence" redesign for diagnosis results.
/// Dynamic data is strictly preserved from [widget.result] and [widget.method].
/// All sections are rendered conditionally to prevent empty cards.
/// Duplicate-save protection is managed via a local [_isSaving] presentation state.
class ResultScreen extends StatefulWidget {
  final DiagnosisResult result;
  final String method;
  final HistoryService? historyService;

  const ResultScreen({
    super.key,
    required this.result,
    required this.method,
    this.historyService,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isSaving = false;

  HistoryService get _historyService =>
      widget.historyService ?? HistoryService();

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await _historyService.saveFromResult(widget.result, widget.method);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hasil diagnosa berhasil disimpan ke Riwayat.',
              style: TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: Color(0xFF0D631B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
              style: const TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _handleDiagnoseAgain() {
    if (widget.method == 'Manual') {
      Navigator.of(context).pop(true);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;

    final hasImage = (result.diseaseImageAsset != null &&
            result.diseaseImageAsset!.trim().isNotEmpty) ||
        (result.diseaseImageUrl != null &&
            result.diseaseImageUrl!.trim().isNotEmpty);

    final hasDescription = result.description.trim().isNotEmpty;
    final hasSymptoms =
        result.detectedSymptoms != null && result.detectedSymptoms!.isNotEmpty;
    final hasPrevention =
        result.prevention != null && result.prevention!.isNotEmpty;
    final hasTreatment =
        result.treatment != null && result.treatment!.isNotEmpty;
    final hasMedicines =
        result.medicines != null && result.medicines!.isNotEmpty;

    Widget content = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero Diagnostic Intelligence Card
          _buildHeroCard(result),
          const SizedBox(height: 20),

          // Dynamic Method Badge
          _buildMethodBadge(),
          const SizedBox(height: 20),

          // Reference Image Card (Conditional)
          if (hasImage) ...[
            _buildReferenceImageCard(result),
            const SizedBox(height: 20),
          ],

          // Description Card (Conditional)
          if (hasDescription) ...[
            _buildSection(
              title: 'Tentang Penyakit',
              icon: Icons.info_outline,
              color: const Color(0xFF0D631B),
              content: Text(
                result.description,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: Color(0xFF40493D),
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Detected Symptoms (Conditional)
          if (hasSymptoms) ...[
            _buildSection(
              title: 'Gejala Terdeteksi',
              icon: Icons.check_circle_outline,
              color: const Color(0xFF0D631B),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: result.detectedSymptoms!
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: Color(0xFF0D631B),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  color: Color(0xFF40493D),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Prevention (Conditional)
          if (hasPrevention) ...[
            _buildSection(
              title: 'Langkah Pencegahan',
              icon: Icons.shield_outlined,
              color: const Color(0xFF1B5E20),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: result.prevention!
                    .map((s) => _buildStepRow(s))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Treatment (Conditional)
          if (hasTreatment) ...[
            _buildSection(
              title: 'Langkah Penanganan',
              icon: Icons.healing_outlined,
              color: const Color(0xFFD32F2F),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: result.treatment!
                    .map((s) => _buildStepRow(s))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Medicines & Estimated Prices (Conditional)
          if (hasMedicines) ...[
            _buildSection(
              title: 'Saran Pengobatan & Prakiraan Harga',
              icon: Icons.medication_outlined,
              color: const Color(0xFF0277BD),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...result.medicines!.map((m) => _buildMedicineCard(m)),
                  const SizedBox(height: 12),
                  // Exact existing product safety disclaimer
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE0B2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Color(0xFFE65100),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Foto, tautan produk, dan informasi harga ditampilkan sebagai referensi. Harga, stok, penjual, kemasan, dan ketersediaan produk dapat berubah sewaktu-waktu. Penggunaan pestisida harus mengikuti label produk yang terdaftar dan rekomendasi petugas pertanian.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Color(0xFFE65100),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
          ],

          // CTA Action Buttons
          _buildActionButtons(),
          const SizedBox(height: 16),
        ],
      ),
    );

    if (!reduceMotion) {
      content = FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: content,
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9F9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0D631B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Hasil Diagnosa',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF1A1C1C),
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: content,
    );
  }

  Widget _buildHeroCard(DiagnosisResult result) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.6),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.05),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Isolated RepaintBoundary CF Confidence Ring
          CFConfidenceRing(
            certaintyFactor: result.certaintyFactor,
            size: 144,
            strokeWidth: 9,
          ),
          const SizedBox(height: 20),

          // Detected Disease Label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF0D631B).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Penyakit Terdeteksi',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Color(0xFF0D631B),
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Disease Name
          Text(
            result.diseaseName,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 24,
              color: Color(0xFF1A1C1C),
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),

          // Local Name (Conditional)
          if (result.localName != null && result.localName!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Nama lokal: ${result.localName}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE65100),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMethodBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  widget.method == 'Foto'
                      ? Icons.camera_alt_outlined
                      : (widget.method == 'Chatbot'
                          ? Icons.smart_toy_outlined
                          : Icons.psychology_outlined),
                  size: 18,
                  color: const Color(0xFF0D631B),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Metode Diagnosa',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: Color(0xFF40493D),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0D631B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.method,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFF0D631B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceImageCard(DiagnosisResult result) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.photo_library_outlined, size: 18, color: Color(0xFF0D631B)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Foto Referensi Gejala',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1A1C1C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFFF3F3F3),
              border: Border.all(color: const Color(0xFFE2E2E2)),
            ),
            clipBehavior: Clip.antiAlias,
            child: (result.diseaseImageAsset != null &&
                    result.diseaseImageAsset!.trim().isNotEmpty)
                ? Image.asset(
                    result.diseaseImageAsset!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildImageFallback(),
                  )
                : Image.network(
                    result.diseaseImageUrl!,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        height: 180,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF0D631B),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _buildImageFallback(),
                  ),
          ),
          if (result.diseaseImageCredit != null &&
              result.diseaseImageCredit!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Sumber foto: ${result.diseaseImageCredit}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: Color(0xFF8C9388),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            if (result.diseaseImageSourceUrl != null &&
                result.diseaseImageSourceUrl!.isNotEmpty)
              GestureDetector(
                onTap: () => UrlLauncherHelper.openPurchaseLink(
                  context,
                  result.diseaseImageSourceUrl!,
                ),
                child: const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Lihat sumber foto',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xFF0D631B),
                      decoration: TextDecoration.underline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Foto referensi gejala penyakit\nGambar digunakan sebagai referensi visual pendukung. Kondisi tanaman di lapangan dapat menunjukkan variasi gejala.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: Color(0xFF8C9388),
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      height: 180,
      color: const Color(0xFFE2E2E2),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.broken_image_outlined,
              color: Color(0xFF8C9388),
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'Foto referensi tidak tersedia',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: Color(0xFF8C9388),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget content,
    Color color = const Color(0xFF1A1C1C),
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildStepRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0),
            child: Icon(Icons.circle, size: 6, color: Color(0xFF40493D)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFF40493D),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatRupiah(int value) {
    String strValue = value.toString();
    String resultStr = '';
    int count = 0;
    for (int i = strValue.length - 1; i >= 0; i--) {
      resultStr = strValue[i] + resultStr;
      count++;
      if (count % 3 == 0 && i != 0) {
        resultStr = '.$resultStr';
      }
    }
    return 'Rp $resultStr';
  }

  String _formatPriceRange(int minPrice, int maxPrice, String unit) {
    if (minPrice == maxPrice) {
      return '${_formatRupiah(minPrice)} / $unit';
    } else {
      return '${_formatRupiah(minPrice)} - ${_formatRupiah(maxPrice)} / $unit';
    }
  }

  Widget _buildMedicineCard(MedicineRecommendation m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (m.imageUrl != null && m.imageUrl!.trim().isNotEmpty) ...[
            Center(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.network(
                  m.imageUrl!,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      height: 100,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0D631B),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      color: const Color(0xFFE2E2E2),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.broken_image_outlined,
                              color: Color(0xFF8C9388),
                              size: 32,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Foto produk tidak tersedia',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                color: Color(0xFF8C9388),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            m.name,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF1A1C1C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            m.description,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF40493D),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE1F5FE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _formatPriceRange(m.minPrice, m.maxPrice, m.unit),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0277BD),
              ),
            ),
          ),
          if (m.purchaseLinks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Referensi Pembelian:',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1A1C1C),
              ),
            ),
            const SizedBox(height: 8),
            Builder(
              builder: (innerContext) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: m.purchaseLinks.take(3).map((link) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: ElevatedButton.icon(
                      onPressed: () => UrlLauncherHelper.openPurchaseLink(
                        innerContext,
                        link.url,
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text(
                        '${link.marketplace} - ${link.storeName}',
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5722),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: _isSaving ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D631B),
            disabledBackgroundColor: const Color(0xFF0D631B).withValues(alpha: 0.6),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Simpan Hasil Diagnosa',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _handleDiagnoseAgain,
          style: TextButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE2E2E2)),
            ),
            backgroundColor: Colors.white,
          ),
          child: const Text(
            'Diagnosa Lagi',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF40493D),
            ),
          ),
        ),
      ],
    );
  }
}
