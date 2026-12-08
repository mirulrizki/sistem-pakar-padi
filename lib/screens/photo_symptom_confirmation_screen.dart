import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../models/vision_models.dart';
import '../services/cf_engine.dart';
import '../services/knowledge_service.dart';
import 'result_screen.dart';

/// Item representing a symptom during Photo Diagnosis confirmation
class _ConfirmedSymptomItem {
  final String id;
  final String description;
  final String? aiReason;
  bool isSelected;
  double confidence;
  final bool isFromAi;

  _ConfirmedSymptomItem({
    required this.id,
    required this.description,
    this.aiReason,
    this.isSelected = true,
    this.confidence = 0.8,
    this.isFromAi = true,
  });
}

/// Screen F: Confirmation of AI-detected candidate symptoms, confidence selection,
/// addition of extra symptoms, CFEngine calculation, and navigation to ResultScreen(method: 'Foto').
class PhotoSymptomConfirmationScreen extends StatefulWidget {
  final Uint8List? imageBytes;
  final File? imageFile;
  final VisionDiagnosisResponse visionResponse;
  final KnowledgeBaseData knowledgeBase;

  const PhotoSymptomConfirmationScreen({
    super.key,
    this.imageBytes,
    this.imageFile,
    required this.visionResponse,
    required this.knowledgeBase,
  });

  @override
  State<PhotoSymptomConfirmationScreen> createState() =>
      _PhotoSymptomConfirmationScreenState();
}

class _PhotoSymptomConfirmationScreenState
    extends State<PhotoSymptomConfirmationScreen> {
  final List<_ConfirmedSymptomItem> _symptoms = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeSymptoms();
  }

  void _initializeSymptoms() {
    final kbSymptoms = {for (var s in widget.knowledgeBase.symptoms) s.id: s};
    final seenCodes = <String>{};

    // 1. Process AI candidates (Defense-in-depth: drop codes not in Knowledge Base)
    for (final candidate in widget.visionResponse.detectedSymptoms) {
      final cleanCode = candidate.code.trim().toUpperCase();
      if (kbSymptoms.containsKey(cleanCode) && !seenCodes.contains(cleanCode)) {
        seenCodes.add(cleanCode);
        final kbSymptom = kbSymptoms[cleanCode]!;
        _symptoms.add(
          _ConfirmedSymptomItem(
            id: cleanCode,
            description: kbSymptom.description,
            aiReason: candidate.reason.isNotEmpty ? candidate.reason : null,
            isSelected: true,
            confidence: 0.8, // Default confidence: 0.8 (Yakin)
            isFromAi: true,
          ),
        );
      }
    }
  }

  int get _selectedCount => _symptoms.where((s) => s.isSelected).length;

  void _showAddSymptomBottomSheet() {
    final selectedCodes = _symptoms.map((s) => s.id).toSet();
    final availableSymptoms = widget.knowledgeBase.symptoms
        .where((s) => !selectedCodes.contains(s.id))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    if (availableSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Seluruh gejala dari basis pengetahuan sudah ditambahkan.',
            style: TextStyle(fontFamily: 'Inter', color: Colors.white),
          ),
          backgroundColor: Color(0xFF40493D),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.70,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.only(top: 12, bottom: 20, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Tambah Gejala Lain',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF142018),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih gejala lain yang terlihat pada tanaman padi Anda di lapangan.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: Color(0xFF6C746E),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: availableSymptoms.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final symptom = availableSymptoms[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    leading: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF8EF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        symptom.id,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF0D631B),
                        ),
                      ),
                    ),
                    title: Text(
                      symptom.description,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF142018),
                      ),
                    ),
                    trailing: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF0D631B)),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _symptoms.add(
                          _ConfirmedSymptomItem(
                            id: symptom.id,
                            description: symptom.description,
                            isSelected: true,
                            confidence: 0.8,
                            isFromAi: false,
                          ),
                        );
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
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

  Future<void> _processDiagnosis() async {
    if (_isProcessing) return;

    final selected = _symptoms.where((s) => s.isSelected).toList();

    if (selected.isEmpty) {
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

    if (selected.length == 1) {
      final shouldContinue = await _showSingleSymptomWarningDialog();
      if (shouldContinue != true) return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Build user symptoms map: code -> user confidence
      final Map<String, double> userSymptoms = {};
      for (final s in selected) {
        userSymptoms[s.id] = s.confidence;
      }

      // Reusing CFEngine existing
      final engine = CFEngine();
      final result = engine.calculateWithKnowledgeBase(
        userSymptoms: userSymptoms,
        diseases: widget.knowledgeBase.diseases,
        rules: widget.knowledgeBase.rules,
      );

      setState(() {
        _isProcessing = false;
      });

      if (!mounted) return;

      if (result != null) {
        // Navigate to existing ResultScreen with method: 'Foto'
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              result: result,
              method: 'Foto',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gejala yang dipilih tidak cukup untuk mendeteksi penyakit.',
              style: TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Terjadi kendala saat menghitung diagnosis: $e',
              style: const TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF142018)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Gejala Terdeteksi',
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quality Note & Thumbnail Header Card
                    _buildQualityNoteHeader(),

                    const SizedBox(height: 20),

                    // Section Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kandidat Gejala',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Color(0xFF142018),
                          ),
                        ),
                        Text(
                          '$_selectedCount dipilih',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: Color(0xFF0D631B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Periksa hasil pengamatan AI dan sesuaikan interpretasi keyakinan Anda.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: Color(0xFF6C746E),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // List of Candidate Symptom Cards
                    if (_symptoms.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE8ECE7)),
                        ),
                        child: const Center(
                          child: Text(
                            'Belum ada gejala yang dipilih.\nGunakan tombol di bawah untuk menambah gejala.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: Color(0xFF6C746E),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                    else
                      ..._symptoms.map((symptom) => _buildSymptomCard(symptom)),

                    const SizedBox(height: 14),

                    // Add Other Symptoms Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _showAddSymptomBottomSheet,
                        icon: const Icon(Icons.add_rounded, size: 18, color: Color(0xFF0D631B)),
                        label: const Text(
                          'Tambah Gejala Lain',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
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

                    const SizedBox(height: 100), // Space for floating bottom bar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomActionPanel(),
    );
  }

  Widget _buildQualityNoteHeader() {
    final note = widget.visionResponse.qualityNote.isNotEmpty
        ? widget.visionResponse.qualityNote
        : 'Foto tanaman padi berhasil diidentifikasi.';

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF8EF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD4EDD8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: widget.imageBytes != null
                  ? Image.memory(
                      widget.imageBytes!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.eco_rounded, color: Color(0xFF0D631B)),
                    )
                  : (widget.imageFile != null
                      ? Image.file(
                          widget.imageFile!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.eco_rounded, color: Color(0xFF0D631B)),
                        )
                      : const Icon(Icons.eco_rounded, color: Color(0xFF0D631B))),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.check_circle_rounded, color: Color(0xFF0D631B), size: 15),
                    SizedBox(width: 4),
                    Text(
                      'PENGAMATAN AI VISION',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0D631B),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  note,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF40493D),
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

  Widget _buildSymptomCard(_ConfirmedSymptomItem symptom) {
    final isSel = symptom.isSelected;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSel ? const Color(0xFFF4FAF5) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSel ? const Color(0xFF0D631B) : const Color(0xFFE8ECE7),
          width: isSel ? 1.8 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.03),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Checkbox + Code + Description
          InkWell(
            onTap: () {
              setState(() {
                symptom.isSelected = !symptom.isSelected;
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkbox Circle
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFF0D631B) : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSel ? const Color(0xFF0D631B) : const Color(0xFFBFE5C8),
                        width: 1.5,
                      ),
                    ),
                    child: isSel
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              symptom.id,
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: Color(0xFF0D631B),
                              ),
                            ),
                            if (symptom.isFromAi) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCDEFD5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'AI Terdeteksi',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    color: Color(0xFF0D631B),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          symptom.description,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF142018),
                            height: 1.35,
                          ),
                        ),
                        if (symptom.aiReason != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE8ECE7)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.visibility_outlined, size: 14, color: Color(0xFF6C746E)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    symptom.aiReason!,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11.5,
                                      fontStyle: FontStyle.italic,
                                      color: Color(0xFF505A52),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Confidence Pill Selector (Only active when selected)
          if (isSel) ...[
            Padding(
              padding: const EdgeInsets.only(left: 14.0, right: 14.0, bottom: 14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  const Text(
                    'Interpretasi Keyakinan Pengguna:',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6C746E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildConfidencePill(symptom, 'Tidak Tahu', 0.2),
                      _buildConfidencePill(symptom, 'Sedikit Yakin', 0.4),
                      _buildConfidencePill(symptom, 'Cukup Yakin', 0.6),
                      _buildConfidencePill(symptom, 'Yakin', 0.8),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConfidencePill(
    _ConfirmedSymptomItem symptom,
    String label,
    double value,
  ) {
    final isPillActive = symptom.confidence == value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            symptom.confidence = value;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isPillActive ? const Color(0xFF0D631B) : const Color(0xFFF9FBF9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isPillActive ? const Color(0xFF0D631B) : const Color(0xFFD4DFD6),
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              fontWeight: isPillActive ? FontWeight.bold : FontWeight.w500,
              color: isPillActive ? Colors.white : const Color(0xFF38463B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.08),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Dipilih',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF6C746E),
                  ),
                ),
                Text(
                  '$_selectedCount Gejala',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF142018),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _isProcessing ? null : _processDiagnosis,
            icon: _isProcessing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_circle_rounded, size: 18),
            label: Text(
              _isProcessing ? 'Menghitung...' : 'Konfirmasi & Diagnosa',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D631B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
