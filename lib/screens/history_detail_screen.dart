import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/history_service.dart';
import '../utils/url_launcher_helper.dart';

/// Detail Riwayat Diagnosa
///
/// Implements the "Verdant Diagnostic Intelligence" redesign for historical snapshots.
/// HARD LOCK: Strictly renders saved data from [history.result] and [history.diagnosisMethod].
/// Does not recalculate certainty factor or refetch current knowledge base data.
class HistoryDetailScreen extends StatefulWidget {
  final DiagnosisHistory history;
  final HistoryService? historyService;

  const HistoryDetailScreen({
    super.key,
    required this.history,
    this.historyService,
  });

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  DiagnosisHistory get history => widget.history;
  HistoryService get _service => widget.historyService ?? HistoryService();

  Future<void> _confirmDelete() async {
    bool isDialogDeleting = false;
    final messenger = ScaffoldMessenger.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (_, setDialogState) {
            return PopScope(
              canPop: !isDialogDeleting,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                title: const Text(
                  'Hapus Riwayat Diagnosa?',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF142018),
                    letterSpacing: -0.3,
                  ),
                ),
                content: Text(
                  'Riwayat diagnosis ${widget.history.result.diseaseName} akan dihapus secara permanen. Tindakan ini tidak dapat dibatalkan.',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xFF5A665D),
                    height: 1.45,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isDialogDeleting
                        ? null
                        : () => Navigator.of(dialogContext).pop(false),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF5A665D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBA1A1A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isDialogDeleting
                        ? null
                        : () async {
                            setDialogState(() {
                              isDialogDeleting = true;
                            });

                            try {
                              await _service.deleteHistory(widget.history.id);
                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop(true);
                              }
                            } catch (e) {
                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop(false);
                              }
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: const [
                                        Icon(
                                          Icons.error_outline_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Gagal menghapus riwayat diagnosa. Silakan coba lagi.',
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: const Color(0xFFBA1A1A),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                    child: isDialogDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Hapus',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!mounted) return;
    if (shouldDelete == true) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = history.result;
    final cf = result.certaintyFactor;
    final formattedCf = '${(cf * 100).toInt()}%';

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
    final hasSolutions = result.solutions.isNotEmpty;
    final hasMedicines =
        result.medicines != null && result.medicines!.isNotEmpty;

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
          'Detail Riwayat',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF1A1C1C),
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF142018)),
            tooltip: 'Opsi Riwayat',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
            color: Colors.white,
            onSelected: (value) {
              if (value == 'delete') {
                _confirmDelete();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: const [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFBA1A1A),
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Hapus Riwayat',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFFBA1A1A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Historical Summary Card
            _buildSummaryCard(result, formattedCf),
            const SizedBox(height: 20),

            // Reference Photo (Conditional)
            if (hasImage) ...[
              _buildReferenceImageCard(context, result),
              const SizedBox(height: 20),
            ],

            // Description (Conditional)
            if (hasDescription) ...[
              _buildSectionCard(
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
              _buildSectionCard(
                title: 'Gejala Terdeteksi',
                icon: Icons.check_circle_outline,
                color: const Color(0xFF0D631B),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: result.detectedSymptoms!
                      .map((s) => _buildBulletItem(s))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Prevention (Conditional)
            if (hasPrevention) ...[
              _buildSectionCard(
                title: 'Langkah Pencegahan',
                icon: Icons.shield_outlined,
                color: const Color(0xFF1B5E20),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: result.prevention!
                      .map((s) => _buildBulletItem(s))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Treatment (Conditional)
            if (hasTreatment) ...[
              _buildSectionCard(
                title: 'Langkah Penanganan',
                icon: Icons.healing_outlined,
                color: const Color(0xFFD32F2F),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: result.treatment!
                      .map((s) => _buildBulletItem(s))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Solutions / Recommendations (Conditional if neither prevention nor treatment was rendered)
            if (!hasPrevention && !hasTreatment && hasSolutions) ...[
              _buildSectionCard(
                title: 'Rekomendasi Penanganan',
                icon: Icons.healing_outlined,
                color: const Color(0xFF1B5E20),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: result.solutions
                      .map((s) => _buildBulletItem(s))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Medicine Snapshot (Conditional)
            if (hasMedicines) ...[
              _buildMedicinesCard(context, result),
              const SizedBox(height: 20),
            ],

            // Existing Note Disclaimer
            _buildNotesCard(),
            const SizedBox(height: 28),

            // Back Action
            _buildBackButton(context),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(DiagnosisResult result, String formattedCf) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.6),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.04),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: CF Badge & Method
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      history.diagnosisMethod == 'Foto'
                          ? Icons.camera_alt_outlined
                          : (history.diagnosisMethod == 'Chatbot'
                              ? Icons.smart_toy_outlined
                              : Icons.psychology_outlined),
                      size: 14,
                      color: const Color(0xFF0D631B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Metode: ${history.diagnosisMethod}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF0D631B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CF: $formattedCf',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Color(0xFF0D631B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Disease Name
          Text(
            result.diseaseName,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 22,
              color: Color(0xFF1A1C1C),
              height: 1.25,
            ),
          ),

          // Local Name (Conditional)
          if (result.localName != null && result.localName!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Nama Lokal: ${result.localName}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFFE65100),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEEEEEE), height: 1),
          const SizedBox(height: 12),

          // Date Row
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 14,
                color: Color(0xFF40493D),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatDate(history.date),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF40493D),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceImageCard(BuildContext context, DiagnosisResult result) {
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

  Widget _buildMedicinesCard(BuildContext context, DiagnosisResult result) {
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
            children: const [
              Icon(Icons.medication_outlined, size: 20, color: Color(0xFF0277BD)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Saran Pengobatan & Prakiraan Harga',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF0277BD),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...result.medicines!.map((m) => _buildMedicineCard(context, m)),
          const SizedBox(height: 12),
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
                Icon(Icons.info_outline, size: 16, color: Color(0xFFE65100)),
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
    );
  }

  Widget _buildMedicineCard(BuildContext context, MedicineRecommendation m) {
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
                  errorBuilder: (context, error, stackTrace) =>
                      _buildImageFallback(),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: m.purchaseLinks.take(3).map((link) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: ElevatedButton.icon(
                    onPressed: () => UrlLauncherHelper.openPurchaseLink(
                      context,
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
          ],
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline, color: Color(0xFF40493D), size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hasil diagnosis ini bersifat pendukung keputusan awal. Petani disarankan tetap melakukan pemeriksaan lapangan lebih lanjut.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: Color(0xFF40493D),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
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

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: Color(0xFF0D631B)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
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
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D631B),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Kembali ke Riwayat',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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
}
