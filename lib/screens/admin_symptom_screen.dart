import 'package:flutter/material.dart';
import '../services/symptom_service.dart';

class AdminSymptomScreen extends StatefulWidget {
  const AdminSymptomScreen({super.key});

  @override
  State<AdminSymptomScreen> createState() => _AdminSymptomScreenState();
}

class _AdminSymptomScreenState extends State<AdminSymptomScreen> {
  final SymptomService _symptomService = SymptomService();
  List<Symptom> _symptoms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSymptoms();
  }

  Future<void> _loadSymptoms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _symptomService.getSymptoms();
      if (mounted) {
        setState(() {
          _symptoms = list;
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

  void _showSymptomFormDialog({Symptom? symptom}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          _SymptomFormDialog(symptom: symptom, onSaved: _loadSymptoms),
    );
  }

  void _handleDeleteSymptom(Symptom symptom) async {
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
          'Apakah Anda yakin ingin menghapus gejala "${symptom.id}"?',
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Memeriksa dan menghapus data gejala...'),
        duration: Duration(seconds: 5),
      ),
    );

    try {
      await _symptomService.deleteSymptom(symptom.id);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gejala "${symptom.id}" berhasil dihapus.'),
            backgroundColor: const Color(0xFF0D631B),
          ),
        );
        _loadSymptoms();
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
        onPressed: () => _showSymptomFormDialog(),
        backgroundColor: const Color(0xFF0D631B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Gejala',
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
          const Text(
            'Kelola Gejala',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Color(0xFF0D631B),
              letterSpacing: -0.5,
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
                onPressed: _loadSymptoms,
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

    if (_symptoms.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.assignment_outlined,
                size: 64,
                color: Color(0xFF8C9388),
              ),
              SizedBox(height: 16),
              Text(
                'Belum Ada Data Gejala',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1A1C1C),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Gunakan tombol "Tambah Gejala" untuk memasukkan data gejala baru.',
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
      onRefresh: _loadSymptoms,
      color: const Color(0xFF0D631B),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: _symptoms.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final symptom = _symptoms[index];
          return _buildSymptomCard(symptom);
        },
      ),
    );
  }

  Widget _buildSymptomCard(Symptom symptom) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFBDEFBE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              symptom.id,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF0D631B),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  symptom.description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xFF1A1C1C),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () => _showSymptomFormDialog(symptom: symptom),
                icon: const Icon(Icons.edit_outlined),
                color: const Color(0xFF0D631B),
                tooltip: 'Edit',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
              const SizedBox(height: 4),
              IconButton(
                onPressed: () => _handleDeleteSymptom(symptom),
                icon: const Icon(Icons.delete_outline_rounded),
                color: const Color(0xFFBA1A1A),
                tooltip: 'Hapus',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SymptomFormDialog extends StatefulWidget {
  final Symptom? symptom;
  final VoidCallback onSaved;

  const _SymptomFormDialog({this.symptom, required this.onSaved});

  @override
  State<_SymptomFormDialog> createState() => _SymptomFormDialogState();
}

class _SymptomFormDialogState extends State<_SymptomFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final SymptomService _symptomService = SymptomService();
  late TextEditingController _idController;
  late TextEditingController _descController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.symptom?.id ?? '');
    _descController = TextEditingController(
      text: widget.symptom?.description ?? '',
    );
  }

  @override
  void dispose() {
    _idController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool get _isEditMode => widget.symptom != null;

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final symptomData = Symptom(
      id: _idController.text.trim().toUpperCase(),
      description: _descController.text.trim(),
    );

    try {
      if (_isEditMode) {
        await _symptomService.updateSymptom(symptomData);
      } else {
        await _symptomService.createSymptom(symptomData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Gejala berhasil diperbarui.'
                  : 'Gejala baru berhasil ditambahkan.',
            ),
            backgroundColor: const Color(0xFF0D631B),
          ),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final screenHeight = MediaQuery.of(context).size.height;
    final maxDialogHeight = (screenHeight - viewInsets.bottom - 48).clamp(
      300.0,
      480.0,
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
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _isEditMode ? 'Edit Gejala' : 'Tambah Gejala',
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
                            labelText: 'ID Gejala (misal: G01, G13)',
                            helperText: _isEditMode
                                ? 'ID Gejala bersifat Read-Only (tidak dapat diubah).'
                                : 'Format ID wajib G + 2 digit angka (contoh: G01, G14).',
                            border: const OutlineInputBorder(),
                            filled: _isEditMode,
                            fillColor: const Color(0xFFE2E2E2),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'ID Gejala wajib diisi.';
                            }
                            final clean = val.trim().toUpperCase();
                            if (!RegExp(r'^G\d{2}$').hasMatch(clean)) {
                              return 'Format ID harus G + 2 digit angka (contoh: G01, G14).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Description Field
                        TextFormField(
                          controller: _descController,
                          maxLines: 4,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi Gejala',
                            hintText:
                                'Tulis deskripsi gejala yang jelas dan mudah dipahami petani...',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Deskripsi gejala tidak boleh kosong.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                // Action buttons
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
}
