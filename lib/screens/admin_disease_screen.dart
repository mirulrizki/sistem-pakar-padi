import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/cf_engine.dart';
import '../services/disease_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDiseaseScreen extends StatefulWidget {
  const AdminDiseaseScreen({super.key});

  @override
  State<AdminDiseaseScreen> createState() => _AdminDiseaseScreenState();
}

class _AdminDiseaseScreenState extends State<AdminDiseaseScreen> {
  final DiseaseService _diseaseService = DiseaseService();
  List<Disease> _diseases = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _marketplaceSeedChecked = false;

  @override
  void initState() {
    super.initState();
    _loadDiseases();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoSeedMarketplaceLinksIfNeeded();
    });
  }

  Future<void> _loadDiseases() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _diseaseService.getDiseases();
      if (mounted) {
        setState(() {
          _diseases = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFFBA1A1A)),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFF0D631B)),
    );
  }

  // TEMPORARY AUTO-SEED MARKETPLACE DATA
  // Remove after Firestore production verification.
  Future<void> _autoSeedMarketplaceLinksIfNeeded() async {
    if (_marketplaceSeedChecked) return;
    _marketplaceSeedChecked = true;

    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      final diseaseIds = ['P01', 'P02', 'P03', 'P04', 'P05'];
      final List<DocumentSnapshot> docs = [];

      // PRE-CHECK
      for (final id in diseaseIds) {
        final doc = await db.collection('diseases').doc(id).get();
        if (!doc.exists) {
          _showError('Gagal auto-seed: Document $id tidak ditemukan');
          return;
        }
        final data = doc.data() as Map<String, dynamic>;
        if (data['medicines'] == null || (data['medicines'] as List).isEmpty) {
          _showError('Gagal auto-seed: medicines pada $id kosong');
          return;
        }
        docs.add(doc);
      }

      final sharedTimestamp = Timestamp.now();
      
      final purchaseLinksMap = {
        'P01': [
          { "storeName": "UD LAYAN TANI", "marketplace": "Shopee", "url": "https://shopee.co.id/FILIA-525-SE-250-ML-FUNGISIDA-FILIA-250ML-i.1115247769.26164359095" },
          { "storeName": "Aidea_crayon", "marketplace": "Shopee", "url": "https://shopee.co.id/Fungisida-filia-525-se-250-ml-i.18276702.1824124724" },
          { "storeName": "kencana tani", "marketplace": "Shopee", "url": "https://shopee.co.id/FILIA-525-SE-250-ML-FUNGISIDA-i.1447985996.29273455462" }
        ],
        'P02': [
          { "storeName": "Vandah Shop", "marketplace": "Shopee", "url": "https://shopee.co.id/Agrept-20-WP-Pembasmi-Layu-Bakteri-Tanaman-50-gram-i.161033569.6078163170" },
          { "storeName": "UD.Mutiara125", "marketplace": "Shopee", "url": "https://shopee.co.id/AGREPT-20-WP-i.931764441.24360773047" },
          { "storeName": "petshop & tani", "marketplace": "Shopee", "url": "https://shopee.co.id/AGREPT-20-WP-BAKTERISIDA-UNTUK-SEMUA-SEJENIS-TANAMAN-50-GRAM-i.252655679.6974544630" }
        ],
        'P03': [
          { "storeName": "Istana_Tani", "marketplace": "Shopee", "url": "https://shopee.co.id/Insektisida-Confidor-5-WP-100-Gram-i.79820379.43155413979" },
          { "storeName": "Mandiritani2", "marketplace": "Shopee", "url": "https://shopee.co.id/%28Insektisida%29CONFIDOR-5WP-100gr-i.1069956079.22481632325" },
          { "storeName": "SINERGI TANI", "marketplace": "Shopee", "url": "https://shopee.co.id/Confidor-5-wp-i.181911112.7027621981" }
        ],
        'P04': [
          { "storeName": "Anggrek_1", "marketplace": "Shopee", "url": "https://shopee.co.id/FUNGISIDA-ACAPELA-SYSTEM-280-SC-100-ML-i.189591895.21989422096" },
          { "storeName": "RUS_TANI21", "marketplace": "Shopee", "url": "https://shopee.co.id/Fungisida-Acapela-System-280-SC-100-ml-bahan-aktif-pikosistrobin-dan-siprokonazol-i.70287828.8435048204" },
          { "storeName": "APOTEK TANI", "marketplace": "Shopee", "url": "https://shopee.co.id/DUPONT-ACAPELA-SYSTEM-280-SC-100-ML-FUNGISIDA-ACAPELA-100ML-i.266572656.6362260510" }
        ],
        'P05': [
          { "storeName": "Triand Mandiri", "marketplace": "Shopee", "url": "https://shopee.co.id/SCORE-250-EC-Kemasan-250-ml-i.40341872.6675655801" },
          { "storeName": "sahabat tani simalungun", "marketplace": "Shopee", "url": "https://shopee.co.id/score-250-EC-250-ml-i.1011270093.40951823378" },
          { "storeName": "Bilqis Store3", "marketplace": "Shopee", "url": "https://shopee.co.id/Score-250-EC-250-ml-Fungisida-i.774495910.28279715816" }
        ]
      };

      bool allSeeded = true;
      for (var doc in docs) {
        final data = doc.data() as Map<String, dynamic>;
        final medicinesList = List<dynamic>.from(data['medicines']);
        final medicine = Map<String, dynamic>.from(medicinesList[0]);
        final purchaseLinks = medicine['purchaseLinks'] != null ? List<dynamic>.from(medicine['purchaseLinks']) : [];
        if (purchaseLinks.length < 3) {
          allSeeded = false;
          break;
        }
        // Basic check if the first URL matches to verify it's the right payload
        final diseaseId = doc.id;
        if (purchaseLinks.isNotEmpty && purchaseLinks[0]['url'] != purchaseLinksMap[diseaseId]![0]['url']) {
          allSeeded = false;
          break;
        }
      }

      if (allSeeded) {
        debugPrint("Marketplace data already seeded.");
        return;
      }

      for (var doc in docs) {
        final data = doc.data() as Map<String, dynamic>;
        final medicinesList = List<Map<String, dynamic>>.from(data['medicines']);
        final updatedMedicine = Map<String, dynamic>.from(medicinesList[0]);
        
        final diseaseId = doc.id;
        updatedMedicine['purchaseLinks'] = purchaseLinksMap[diseaseId];

        if (diseaseId == 'P02') {
          updatedMedicine['minPrice'] = 31000;
          updatedMedicine['priceUpdatedAt'] = sharedTimestamp;
        } else if (diseaseId == 'P03') {
          updatedMedicine['minPrice'] = 21800;
          updatedMedicine['priceUpdatedAt'] = sharedTimestamp;
        }

        medicinesList[0] = updatedMedicine;

        batch.update(doc.reference, {
          'medicines': medicinesList
        });
      }

      await batch.commit();
      _loadDiseases(); // Refresh list to get new prices
      _showSuccess('Data marketplace P01-P05 berhasil dimasukkan otomatis.');
    } catch (e) {
      debugPrint('Gagal memasukkan data marketplace: $e');
      _showError('Gagal memasukkan data marketplace.');
    }
  }

  void _showDiseaseFormDialog({Disease? disease}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DiseaseFormDialog(
        disease: disease,
        onSaved: () {
          _loadDiseases();
        },
      ),
    );
  }

  void _handleDeleteDisease(Disease disease) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Konfirmasi Hapus',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus penyakit "${disease.name}" (${disease.id})?',
          style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(fontFamily: 'Inter', color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(
                fontFamily: 'Inter',
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    // Show progress SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Memeriksa dan menghapus data penyakit...'),
        duration: Duration(seconds: 5),
      ),
    );

    try {
      await _diseaseService.deleteDisease(disease.id);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Penyakit "${disease.id}" berhasil dihapus.'),
            backgroundColor: const Color(0xFF0D631B),
          ),
        );
        _loadDiseases();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        final msg = e.toString().replaceAll('Exception: ', '');
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: const [
                Icon(Icons.warning_amber_rounded, color: Color(0xFFBA1A1A)),
                SizedBox(width: 8),
                Text(
                  'Gagal Menghapus',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            content: Text(
              msg,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Tutup',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: Color(0xFF0D631B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E2E2)),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDiseaseFormDialog(),
        backgroundColor: const Color(0xFF0D631B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Penyakit',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      color: const Color(0xFFF9F9F9),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0D631B)),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Kelola Penyakit',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFF0D631B),
                letterSpacing: -0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0D631B)),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Color(0xFFBA1A1A),
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: Color(0xFF40493D),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadDiseases,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D631B),
                ),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontFamily: 'Inter', color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_diseases.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.bug_report_outlined,
                size: 64,
                color: Color(0xFF8C9388),
              ),
              SizedBox(height: 16),
              Text(
                'Belum Ada Data Penyakit',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1A1C1C),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Gunakan tombol "Tambah Penyakit" untuk memasukkan data penyakit baru.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF40493D),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDiseases,
      color: const Color(0xFF0D631B),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: _diseases.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final disease = _diseases[index];
          return _buildDiseaseCard(disease);
        },
      ),
    );
  }

  Widget _buildDiseaseCard(Disease disease) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFBDEFBE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  disease.id,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF0D631B),
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _showDiseaseFormDialog(disease: disease),
                    icon: const Icon(Icons.edit_outlined),
                    color: const Color(0xFF0D631B),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: () => _handleDeleteDisease(disease),
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: const Color(0xFFBA1A1A),
                    tooltip: 'Hapus',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            disease.name,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF1A1C1C),
            ),
          ),
          if (disease.localName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Nama Lokal: ${disease.localName}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF3C6842),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            disease.description,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF40493D),
              height: 1.4,
            ),
          ),
          if (disease.prevention.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Pencegahan:',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1A1C1C),
              ),
            ),
            const SizedBox(height: 4),
            ...disease.prevention.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 2.0, left: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Color(0xFF40493D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (disease.treatment.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Penanganan / Pengobatan:',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1A1C1C),
              ),
            ),
            const SizedBox(height: 4),
            ...disease.treatment.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 2.0, left: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Color(0xFF40493D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (disease.medicines.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Rekomendasi Obat:',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1A1C1C),
              ),
            ),
            const SizedBox(height: 4),
            ...disease.medicines.map((item) {
              String formatRupiah(int number) {
                String str = number.toString();
                String result = '';
                int count = 0;
                for (int i = str.length - 1; i >= 0; i--) {
                  if (count > 0 && count % 3 == 0) {
                    result = '.$result';
                  }
                  result = str[i] + result;
                  count++;
                }
                return 'Rp$result';
              }

              String priceText = formatRupiah(item.minPrice);
              if (item.minPrice != item.maxPrice) {
                priceText += ' \u2013 ${formatRupiah(item.maxPrice)}';
              }
              priceText += ' / ${item.unit}';

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0, left: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Color(0xFF1A1C1C),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            priceText,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Color(0xFF40493D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _DiseaseFormDialog extends StatefulWidget {
  final Disease? disease;
  final VoidCallback onSaved;

  const _DiseaseFormDialog({this.disease, required this.onSaved});

  @override
  State<_DiseaseFormDialog> createState() => _DiseaseFormDialogState();
}

class _DiseaseFormDialogState extends State<_DiseaseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final DiseaseService _diseaseService = DiseaseService();

  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _localNameController;
  late TextEditingController _descController;
  late TextEditingController _imageUrlController;
  late TextEditingController _imageCreditController;
  late TextEditingController _imageSourceUrlController;

  late List<String> _preventionList;
  late List<String> _treatmentList;
  late List<MedicineRecommendation> _medicinesList;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.disease;
    _idController = TextEditingController(text: d?.id ?? '');
    _nameController = TextEditingController(text: d?.name ?? '');
    _localNameController = TextEditingController(text: d?.localName ?? '');
    _descController = TextEditingController(text: d?.description ?? '');
    _imageUrlController = TextEditingController(text: d?.diseaseImageUrl ?? '');
    _imageCreditController = TextEditingController(text: d?.diseaseImageCredit ?? '');
    _imageSourceUrlController = TextEditingController(text: d?.diseaseImageSourceUrl ?? '');

    _preventionList = d?.prevention != null
        ? List<String>.from(d!.prevention)
        : [];
    _treatmentList = d?.treatment != null
        ? List<String>.from(d!.treatment)
        : [];
    _medicinesList = d?.medicines != null
        ? List<MedicineRecommendation>.from(d!.medicines)
        : [];
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _localNameController.dispose();
    _descController.dispose();
    _imageUrlController.dispose();
    _imageCreditController.dispose();
    _imageSourceUrlController.dispose();
    super.dispose();
  }

  bool get _isEditMode => widget.disease != null;

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final diseaseData = Disease(
      id: _idController.text.trim().toUpperCase(),
      name: _nameController.text.trim(),
      localName: _localNameController.text.trim(),
      description: _descController.text.trim(),
      prevention: _preventionList,
      treatment: _treatmentList,
      medicines: _medicinesList,
      diseaseImageUrl: _imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim(),
      diseaseImageCredit: _imageCreditController.text.trim().isEmpty ? null : _imageCreditController.text.trim(),
      diseaseImageSourceUrl: _imageSourceUrlController.text.trim().isEmpty ? null : _imageSourceUrlController.text.trim(),
    );

    try {
      if (_isEditMode) {
        await _diseaseService.updateDisease(diseaseData);
      } else {
        await _diseaseService.createDisease(diseaseData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Penyakit berhasil diperbarui.'
                  : 'Penyakit baru berhasil ditambahkan.',
            ),
            backgroundColor: const Color(0xFF0D631B),
          ),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  void _showItemInputDialog({
    required String title,
    String? initialText,
    required Function(String) onConfirm,
  }) {
    final controller = TextEditingController(text: initialText ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 2,
          style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
          decoration: const InputDecoration(
            hintText: 'Tulis deskripsi poin di sini...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D631B),
            ),
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                onConfirm(text);
              }
              Navigator.pop(context);
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showMedicineInputDialog({
    String title = 'Tambah Obat',
    MedicineRecommendation? initialMedicine,
    required Function(MedicineRecommendation) onConfirm,
  }) {
    final nameCtrl = TextEditingController(text: initialMedicine?.name ?? '');
    final descCtrl = TextEditingController(text: initialMedicine?.description ?? '');
    final minPriceCtrl = TextEditingController(text: initialMedicine?.minPrice != null && initialMedicine?.minPrice != 0 ? initialMedicine!.minPrice.toString() : '');
    final maxPriceCtrl = TextEditingController(text: initialMedicine?.maxPrice != null && initialMedicine?.maxPrice != 0 ? initialMedicine!.maxPrice.toString() : '');
    final unitCtrl = TextEditingController(text: initialMedicine?.unit ?? '');
    final imageUrlCtrl = TextEditingController(text: initialMedicine?.imageUrl ?? '');

    List<PurchaseLink> localLinks = initialMedicine?.purchaseLinks != null
        ? List.from(initialMedicine!.purchaseLinks)
        : [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Obat / Bahan Aktif')),
                    const SizedBox(height: 8),
                    TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Keterangan Obat')),
                    const SizedBox(height: 8),
                    TextField(controller: minPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Minimum (Rp)')),
                    const SizedBox(height: 8),
                    TextField(controller: maxPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Maksimum (Rp)')),
                    const SizedBox(height: 8),
                    TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Satuan / Kemasan (contoh: botol)')),
                    const SizedBox(height: 8),
                    TextField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'URL Foto Produk (opsional)')),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tautan Pembelian',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (localLinks.length < 3)
                          TextButton.icon(
                            onPressed: () {
                              _showPurchaseLinkDialog(
                                onConfirm: (link) {
                                  setDialogState(() {
                                    localLinks.add(link);
                                  });
                                },
                              );
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Tambah', style: TextStyle(fontSize: 12)),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              foregroundColor: const Color(0xFF0D631B),
                            ),
                          ),
                      ],
                    ),
                    if (localLinks.isEmpty)
                      const Text(
                        'Belum ada tautan',
                        style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                      )
                    else
                      ...localLinks.asMap().entries.map((entry) {
                        int idx = entry.key;
                        PurchaseLink link = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${link.marketplace} - ${link.storeName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Text(link.url, style: const TextStyle(fontSize: 10, color: Colors.blue), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 16, color: Colors.green),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  _showPurchaseLinkDialog(
                                    initialLink: link,
                                    onConfirm: (updatedLink) {
                                      setDialogState(() {
                                        localLinks[idx] = updatedLink;
                                      });
                                    },
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  setDialogState(() {
                                    localLinks.removeAt(idx);
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D631B),
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final desc = descCtrl.text.trim();
                  final minP = int.tryParse(minPriceCtrl.text.trim()) ?? -1;
                  final maxP = int.tryParse(maxPriceCtrl.text.trim()) ?? -1;
                  final unit = unitCtrl.text.trim();
                  final imageUrl = imageUrlCtrl.text.trim();

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama obat wajib diisi!')));
                    return;
                  }
                  if (minP < 0 || maxP < 0) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harga harus angka valid dan >= 0!')));
                    return;
                  }
                  if (maxP < minP) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harga maksimum tidak boleh kurang dari minimum!')));
                    return;
                  }
                  if (unit.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Satuan obat wajib diisi!')));
                    return;
                  }

                  onConfirm(MedicineRecommendation(
                    name: name,
                    description: desc,
                    minPrice: minP,
                    maxPrice: maxP,
                    unit: unit,
                    priceUpdatedAt: DateTime.now(),
                    imageUrl: imageUrl.isEmpty ? null : imageUrl,
                    purchaseLinks: localLinks,
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Simpan', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPurchaseLinkDialog({
    PurchaseLink? initialLink,
    required Function(PurchaseLink) onConfirm,
  }) {
    final storeCtrl = TextEditingController(text: initialLink?.storeName ?? '');
    final marketplaceCtrl = TextEditingController(text: initialLink?.marketplace ?? 'Shopee');
    final urlCtrl = TextEditingController(text: initialLink?.url ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Tautan Penjual',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: storeCtrl, decoration: const InputDecoration(labelText: 'Nama Toko')),
            const SizedBox(height: 8),
            TextField(controller: marketplaceCtrl, decoration: const InputDecoration(labelText: 'Marketplace')),
            const SizedBox(height: 8),
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL Produk')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D631B),
            ),
            onPressed: () {
              final store = storeCtrl.text.trim();
              final market = marketplaceCtrl.text.trim();
              final url = urlCtrl.text.trim();

              if (store.isEmpty || market.isEmpty || url.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi!')));
                return;
              }

              if (!url.startsWith('http://') && !url.startsWith('https://')) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('URL harus berawalan http:// atau https://')));
                return;
              }
              
              if (market.toLowerCase() == 'shopee' && !url.toLowerCase().contains('shopee')) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gunakan link produk Shopee yang valid.')));
                return;
              }

              onConfirm(PurchaseLink(storeName: store, marketplace: market, url: url));
              Navigator.pop(context);
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final screenHeight = MediaQuery.of(context).size.height;
    final maxDialogHeight = (screenHeight - viewInsets.bottom - 48).clamp(
      300.0,
      680.0,
    );

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 500, maxHeight: maxDialogHeight),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _isEditMode ? 'Edit Penyakit' : 'Tambah Penyakit',
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Color(0xFF0D631B),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                // Scrollable form body
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        // ID Field
                        TextFormField(
                          controller: _idController,
                          enabled: !_isEditMode,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            labelText: 'ID Penyakit (misal: P01, P06)',
                            helperText: _isEditMode
                                ? 'ID Penyakit bersifat Read-Only (tidak dapat diubah).'
                                : 'Format ID wajib P + 2 digit angka (contoh: P01, P06).',
                            border: const OutlineInputBorder(),
                            filled: _isEditMode,
                            fillColor: const Color(0xFFE2E2E2),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'ID Penyakit wajib diisi.';
                            }
                            final clean = val.trim().toUpperCase();
                            if (!RegExp(r'^P\d{2}$').hasMatch(clean)) {
                              return 'Format ID harus P + 2 digit angka (contoh: P01, P06).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Nama Penyakit
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Nama Ilmiah / Utama Penyakit',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Nama penyakit wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Nama Lokal
                        TextFormField(
                          controller: _localNameController,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Nama Lokal / Sebutan Petani',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Deskripsi
                        TextFormField(
                          controller: _descController,
                          maxLines: 3,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi Penyakit',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Deskripsi wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // URL Foto Referensi
                        TextFormField(
                          controller: _imageUrlController,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'URL Foto Referensi Penyakit (Opsional)',
                            hintText: 'https://...',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              if (!val.trim().startsWith('http://') && !val.trim().startsWith('https://')) {
                                return 'URL harus berawalan http:// atau https://';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Kredit Foto Referensi
                        TextFormField(
                          controller: _imageCreditController,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Kredit Foto Referensi (Opsional)',
                            hintText: 'Contoh: Nama Fotografer / Institusi - Lisensi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // URL Sumber Foto
                        TextFormField(
                          controller: _imageSourceUrlController,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'URL Sumber Foto Referensi (Opsional)',
                            hintText: 'https://...',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              if (!val.trim().startsWith('http://') && !val.trim().startsWith('https://')) {
                                return 'URL harus berawalan http:// atau https://';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Prevention List Section
                        _buildListSection(
                          title: 'Poin Pencegahan',
                          items: _preventionList,
                          onAdd: () {
                            _showItemInputDialog(
                              title: 'Tambah Poin Pencegahan',
                              onConfirm: (val) {
                                setState(() {
                                  _preventionList.add(val);
                                });
                              },
                            );
                          },
                          onEdit: (index) {
                            _showItemInputDialog(
                              title: 'Edit Poin Pencegahan',
                              initialText: _preventionList[index],
                              onConfirm: (val) {
                                setState(() {
                                  _preventionList[index] = val;
                                });
                              },
                            );
                          },
                          onRemove: (index) {
                            setState(() {
                              _preventionList.removeAt(index);
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        // Treatment List Section
                        _buildListSection(
                          title: 'Poin Penanganan / Pengobatan',
                          items: _treatmentList,
                          onAdd: () {
                            _showItemInputDialog(
                              title: 'Tambah Poin Penanganan',
                              onConfirm: (val) {
                                setState(() {
                                  _treatmentList.add(val);
                                });
                              },
                            );
                          },
                          onEdit: (index) {
                            _showItemInputDialog(
                              title: 'Edit Poin Penanganan',
                              initialText: _treatmentList[index],
                              onConfirm: (val) {
                                setState(() {
                                  _treatmentList[index] = val;
                                });
                              },
                            );
                          },
                          onRemove: (index) {
                            setState(() {
                              _treatmentList.removeAt(index);
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        // Medicine List Section
                        _buildMedicineSection(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                // Action buttons — uses OverflowBar so they wrap on small screens
                const SizedBox(height: 12),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D631B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _isSaving ? null : _saveForm,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _isEditMode ? 'Simpan Perubahan' : 'Tambah',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListSection({
    required String title,
    required List<String> items,
    required VoidCallback onAdd,
    required Function(int) onEdit,
    required Function(int) onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1A1C1C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Tambah Poin',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: const Color(0xFF0D631B),
                ),
              ),
            ],
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Belum ada poin.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${index + 1}. ${items[index]}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: Color(0xFF1A1C1C),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 16),
                        color: const Color(0xFF0D631B),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => onEdit(index),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 16),
                        color: const Color(0xFFBA1A1A),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => onRemove(index),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildMedicineSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Rekomendasi Obat & Harga',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1A1C1C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () {
                  _showMedicineInputDialog(onConfirm: (med) {
                    setState(() { _medicinesList.add(med); });
                  });
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Tambah Obat',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: const Color(0xFF0D631B),
                ),
              ),
            ],
          ),
          if (_medicinesList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Belum ada rekomendasi obat.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _medicinesList.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final med = _medicinesList[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${med.name}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1C1C),
                              ),
                            ),
                            Text(
                              'Harga: Rp ${med.minPrice} - Rp ${med.maxPrice} / ${med.unit}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                color: Color(0xFF40493D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 16),
                        color: const Color(0xFF0D631B),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          _showMedicineInputDialog(
                            title: 'Edit Obat',
                            initialMedicine: med,
                            onConfirm: (updatedMed) {
                              setState(() { _medicinesList[index] = updatedMed; });
                            },
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 16),
                        color: const Color(0xFFBA1A1A),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() { _medicinesList.removeAt(index); });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
