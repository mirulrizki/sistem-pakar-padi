import 'package:flutter/material.dart';
import '../services/cf_engine.dart';
import '../services/rule_service.dart';
import '../services/symptom_service.dart';

class AdminRuleScreen extends StatefulWidget {
  const AdminRuleScreen({super.key});

  @override
  State<AdminRuleScreen> createState() => _AdminRuleScreenState();
}

class _AdminRuleScreenState extends State<AdminRuleScreen> {
  final RuleService _ruleService = RuleService();
  List<RuleEntry> _rules = [];
  Map<String, String> _diseaseNames = {}; // diseaseId → name
  Map<String, String> _symptomDescs = {}; // symptomId → description
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        _ruleService.getRules(),
        _ruleService.getDiseases(),
        _ruleService.getSymptoms(),
      ]);
      if (mounted) {
        final rules = results[0] as List<RuleEntry>;
        final diseases = results[1] as List<Disease>;
        final symptoms = results[2] as List<Symptom>;
        setState(() {
          _rules = rules;
          _diseaseNames = {for (var d in diseases) d.id: d.name};
          _symptomDescs = {for (var s in symptoms) s.id: s.description};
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

  void _showRuleFormDialog({RuleEntry? rule}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _RuleFormDialog(
        rule: rule,
        diseaseNames: _diseaseNames,
        symptomDescs: _symptomDescs,
        onSaved: _loadData,
      ),
    );
  }

  void _handleDeleteRule(RuleEntry rule) async {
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
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hapus rule "${rule.ruleId}"?',
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Penyakit: ${rule.diseaseId} — ${_diseaseNames[rule.diseaseId] ?? '-'}\n'
              'Gejala: ${rule.symptomId} — ${_symptomDescs[rule.symptomId] ?? '-'}\n'
              'CF Pakar: ${rule.cfPakar}',
              style: const TextStyle(fontFamily: 'Inter', fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              'Penyakit dan gejala terkait tidak akan ikut terhapus.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: Color(0xFF40493D),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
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
        content: Text('Menghapus rule...'),
        duration: Duration(seconds: 4),
      ),
    );

    try {
      await _ruleService.deleteRule(rule.ruleId);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rule "${rule.ruleId}" berhasil dihapus.'),
            backgroundColor: const Color(0xFF0D631B),
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
        onPressed: () => _showRuleFormDialog(),
        backgroundColor: const Color(0xFF0D631B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Rule',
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
              'Kelola Rule & CF Pakar',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFF0D631B),
                letterSpacing: -0.5,
              ),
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
                onPressed: _loadData,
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

    if (_rules.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.psychology_outlined,
                size: 64,
                color: Color(0xFF8C9388),
              ),
              SizedBox(height: 16),
              Text(
                'Belum Ada Data Rule',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1A1C1C),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Gunakan tombol "Tambah Rule" untuk menambahkan aturan basis pengetahuan baru.',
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
      onRefresh: _loadData,
      color: const Color(0xFF0D631B),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: _rules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildRuleCard(_rules[index]),
      ),
    );
  }

  Widget _buildRuleCard(RuleEntry rule) {
    final diseaseName = _diseaseNames[rule.diseaseId] ?? '(tidak ditemukan)';
    final symptomDesc = _symptomDescs[rule.symptomId] ?? '(tidak ditemukan)';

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFBDEFBE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  rule.ruleId,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF0D631B),
                  ),
                ),
              ),
              const Spacer(),
              // CF Pakar badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'CF: ${rule.cfPakar}',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF856404),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _showRuleFormDialog(rule: rule),
                icon: const Icon(Icons.edit_outlined, size: 20),
                color: const Color(0xFF0D631B),
                tooltip: 'Edit CF',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => _handleDeleteRule(rule),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: const Color(0xFFBA1A1A),
                tooltip: 'Hapus',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Disease info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  rule.diseaseId,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: Color(0xFF0D631B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  diseaseName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF1A1C1C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Symptom info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  rule.symptomId,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  symptomDesc,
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
}

// ─────────────────────────── Form Dialog ───────────────────────────

class _RuleFormDialog extends StatefulWidget {
  final RuleEntry? rule;
  final Map<String, String> diseaseNames;
  final Map<String, String> symptomDescs;
  final VoidCallback onSaved;

  const _RuleFormDialog({
    this.rule,
    required this.diseaseNames,
    required this.symptomDescs,
    required this.onSaved,
  });

  @override
  State<_RuleFormDialog> createState() => _RuleFormDialogState();
}

class _RuleFormDialogState extends State<_RuleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final RuleService _ruleService = RuleService();

  String? _selectedDiseaseId;
  String? _selectedSymptomId;
  late TextEditingController _cfController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.rule != null) {
      _selectedDiseaseId = widget.rule!.diseaseId;
      _selectedSymptomId = widget.rule!.symptomId;
      _cfController = TextEditingController(
        text: widget.rule!.cfPakar.toString(),
      );
    } else {
      _cfController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _cfController.dispose();
    super.dispose();
  }

  bool get _isEditMode => widget.rule != null;

  String get _previewRuleId {
    if (_selectedDiseaseId != null && _selectedSymptomId != null) {
      return '${_selectedDiseaseId}_$_selectedSymptomId';
    }
    return '—';
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final cfInput = double.tryParse(_cfController.text.trim());
    if (cfInput == null || !cfInput.isFinite) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nilai CF Pakar harus berupa angka yang valid.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      if (_isEditMode) {
        await _ruleService.updateRuleCf(
          ruleId: widget.rule!.ruleId,
          cfPakar: cfInput,
        );
      } else {
        await _ruleService.createRule(
          diseaseId: _selectedDiseaseId!,
          symptomId: _selectedSymptomId!,
          cfPakar: cfInput,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'CF Pakar berhasil diperbarui.'
                  : 'Rule baru berhasil ditambahkan.',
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
      560.0,
    );

    final diseaseItems = widget.diseaseNames.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final symptomItems = widget.symptomDescs.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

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
                        _isEditMode ? 'Edit CF Pakar' : 'Tambah Rule Baru',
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
                        // Disease dropdown (create) or read-only chip (edit)
                        if (_isEditMode) ...[
                          _buildReadOnlyField(
                            label: 'Penyakit (Read-Only)',
                            value:
                                '${widget.rule!.diseaseId} — ${widget.diseaseNames[widget.rule!.diseaseId] ?? '-'}',
                          ),
                          const SizedBox(height: 16),
                          _buildReadOnlyField(
                            label: 'Gejala (Read-Only)',
                            value:
                                '${widget.rule!.symptomId} — ${widget.symptomDescs[widget.rule!.symptomId] ?? '-'}',
                          ),
                          const SizedBox(height: 16),
                          _buildReadOnlyField(
                            label: 'Rule ID (Read-Only)',
                            value: widget.rule!.ruleId,
                          ),
                        ] else ...[
                          // Disease dropdown
                          DropdownButtonFormField<String>(
                            initialValue: _selectedDiseaseId,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Penyakit',
                              border: OutlineInputBorder(),
                            ),
                            isExpanded: true,
                            items: diseaseItems.map((e) {
                              return DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                  '${e.key} — ${e.value}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() => _selectedDiseaseId = val);
                            },
                            validator: (val) => val == null
                                ? 'Pilih penyakit terlebih dahulu.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          // Symptom dropdown
                          DropdownButtonFormField<String>(
                            initialValue: _selectedSymptomId,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Gejala',
                              border: OutlineInputBorder(),
                            ),
                            isExpanded: true,
                            items: symptomItems.map((e) {
                              return DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                  '${e.key} — ${e.value}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() => _selectedSymptomId = val);
                            },
                            validator: (val) => val == null
                                ? 'Pilih gejala terlebih dahulu.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          // Rule ID preview
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F3F3),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFE2E2E2),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  'Rule ID: ',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    color: Color(0xFF40493D),
                                  ),
                                ),
                                Text(
                                  _previewRuleId,
                                  style: const TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF0D631B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        // CF Pakar field
                        TextFormField(
                          controller: _cfController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Nilai CF Pakar',
                            hintText: 'contoh: 0.8',
                            helperText:
                                'Masukkan nilai CF Pakar berupa angka (contoh: 0.8, 0.9).',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Nilai CF Pakar wajib diisi.';
                            }
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || !parsed.isFinite) {
                              return 'Masukkan angka yang valid (contoh: 0.8).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        if (_isEditMode)
                          const Text(
                            'Untuk mengubah pasangan penyakit–gejala, hapus rule ini lalu buat rule baru.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              color: Color(0xFF8C9388),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        const SizedBox(height: 8),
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
                              _isEditMode ? 'Simpan CF' : 'Tambah Rule',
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

  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: Color(0xFF40493D),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E2E2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCCCCCC)),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF1A1C1C),
            ),
          ),
        ),
      ],
    );
  }
}
