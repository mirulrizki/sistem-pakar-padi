import 'package:flutter/material.dart';
import '../models/fertilizer_models.dart';
import '../services/fertilizer_calculator_service.dart';
import 'fertilizer_result_screen.dart';

/// Main screen for Rice Fertilizer Calculator (Kalkulator Pupuk Padi).
/// Strictly tailored for rice crops without multi-crop selectors.
class FertilizerCalculatorScreen extends StatefulWidget {
  final RiceFertilizerConfig? initialConfig;
  final AssetBundle? bundle;

  const FertilizerCalculatorScreen({
    super.key,
    this.initialConfig,
    this.bundle,
  });

  @override
  State<FertilizerCalculatorScreen> createState() => _FertilizerCalculatorScreenState();
}

class _FertilizerCalculatorScreenState extends State<FertilizerCalculatorScreen> {
  AreaUnit _selectedUnit = AreaUnit.hectare;
  late final TextEditingController _areaController;
  final FocusNode _areaFocusNode = FocusNode();

  RiceFertilizerConfig? _config;
  RiceNutrientRecommendation? _recommendation;
  bool _isLoading = true;
  String? _configError;

  String? _areaErrorText;

  static const double _stepDelta = 0.25;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(text: '1.0');
    _loadConfig();
  }

  @override
  void dispose() {
    _areaController.dispose();
    _areaFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    if (widget.initialConfig != null) {
      if (mounted) {
        setState(() {
          _config = widget.initialConfig;
          _recommendation = widget.initialConfig!.defaultNutrient;
          _isLoading = false;
          _configError = null;
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _configError = null;
    });

    try {
      final config = await FertilizerCalculatorService.loadConfig(bundle: widget.bundle);
      if (mounted) {
        setState(() {
          _config = config;
          _recommendation = config.defaultNutrient;
          _isLoading = false;
          _configError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _configError = 'Kalkulator pupuk belum dapat dimuat.\nSilakan coba buka kembali aplikasi.';
        });
      }
    }
  }

  double? _parseCurrentArea() {
    final text = _areaController.text.trim().replaceAll(',', '.');
    return double.tryParse(text);
  }

  void _onStepMinus() {
    final current = _parseCurrentArea() ?? 1.0;
    if (current <= _stepDelta) {
      // Clamped: area cannot be <= 0
      return;
    }
    final next = (current - _stepDelta).clamp(_stepDelta, FertilizerCalculatorService.maxRealisticAreaHa);
    _setAreaValue(next);
  }

  void _onStepPlus() {
    final current = _parseCurrentArea() ?? 1.0;
    final next = (current + _stepDelta).clamp(_stepDelta, FertilizerCalculatorService.maxRealisticAreaHa);
    _setAreaValue(next);
  }

  void _setAreaValue(double value) {
    setState(() {
      // Format cleanly: if integer-like e.g. 1.0 -> '1.0', 1.25 -> '1.25'
      if (value == value.roundToDouble()) {
        _areaController.text = value.toStringAsFixed(1);
      } else {
        _areaController.text = value.toStringAsFixed(2);
      }
      _areaErrorText = null;
    });
  }

  void _onUnitChanged(AreaUnit newUnit) {
    if (_selectedUnit == newUnit) return;
    final currentVal = _parseCurrentArea();

    setState(() {
      if (currentVal != null && currentVal > 0) {
        // Convert the current displayed area to the newly selected unit
        final currentHa = _selectedUnit.toHectares(currentVal);
        final convertedVal = newUnit.fromHectares(currentHa);
        _areaController.text = convertedVal == convertedVal.roundToDouble()
            ? convertedVal.toStringAsFixed(1)
            : convertedVal.toStringAsFixed(2);
      }
      _selectedUnit = newUnit;
      _areaErrorText = null;
    });
  }

  void _showEditNutrientSheet() {
    if (_config == null || _recommendation == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EditNutrientBottomSheet(
        initialRecommendation: _recommendation!,
        defaultRecommendation: _config!.defaultNutrient,
        onSave: (updated) {
          setState(() {
            _recommendation = updated;
          });
        },
      ),
    );
  }

  void _onCalculate() {
    if (_config == null || _recommendation == null) return;
    FocusScope.of(context).unfocus();

    final error = FertilizerCalculatorService.validateAreaInput(
      _areaController.text,
      _selectedUnit,
    );

    if (error != null) {
      setState(() {
        _areaErrorText = error;
      });
      return;
    }

    setState(() {
      _areaErrorText = null;
    });

    final areaVal = _parseCurrentArea()!;
    final result = FertilizerCalculatorService.calculate(
      area: areaVal,
      unit: _selectedUnit,
      config: _config!,
      recommendation: _recommendation,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FertilizerResultScreen(result: result),
      ),
    );
  }

  String _formatNumber(double val) {
    return val == val.roundToDouble() ? val.toStringAsFixed(0) : val.toStringAsFixed(1);
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFF8FAF7),
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF142018)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Kalkulator Pupuk Padi',
        style: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Color(0xFF142018),
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAF7),
        appBar: _buildAppBar(context),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF0D631B),
          ),
        ),
      );
    }

    if (_configError != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAF7),
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDECEA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFC62828),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Kalkulator Belum Tersedia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFF142018),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _configError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: Color(0xFF6C746E),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loadConfig,
                    icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                    label: const Text(
                      'Coba Lagi',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D631B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle
                    const Text(
                      'Hitung perkiraan kebutuhan pupuk berdasarkan luas lahan dan kebutuhan nutrisi tanaman padi.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Color(0xFF6C746E),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section 1: Acuan Kebutuhan Nutrisi
                    _buildNutrientSection(),

                    const SizedBox(height: 22),

                    // Section 2: Luas Lahan Input
                    _buildAreaSection(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Primary CTA
            _buildBottomCta(),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8ECE7)),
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
          // Header + Action "Ubah"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(Icons.science_outlined, color: Color(0xFF0D631B), size: 20),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Acuan Kebutuhan Nutrisi',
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
              GestureDetector(
                onTap: _showEditNutrientSheet,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF8EF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.tune_rounded, size: 14, color: Color(0xFF0D631B)),
                      SizedBox(width: 4),
                      Text(
                        'Ubah',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: Color(0xFF0D631B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // N - P2O5 - K2O Metric Boxes
          Row(
            children: [
              Expanded(
                child: _buildNutrientPill(
                  formula: 'N',
                  name: 'Nitrogen',
                  valueText: '${_formatNumber(_recommendation!.nitrogenKgPerHa)} kg/ha',
                  color: const Color(0xFF0D631B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNutrientPill(
                  formula: 'P₂O₅',
                  name: 'Fosfat',
                  valueText: '${_formatNumber(_recommendation!.phosphateKgPerHa)} kg/ha',
                  color: const Color(0xFF0277BD),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNutrientPill(
                  formula: 'K₂O',
                  name: 'Kalium',
                  valueText: '${_formatNumber(_recommendation!.potassiumKgPerHa)} kg/ha',
                  color: const Color(0xFFE65100),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Helper Text
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFF6C746E)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Nilai dapat disesuaikan berdasarkan rekomendasi penyuluh atau hasil uji tanah.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    color: Color(0xFF6C746E),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientPill({
    required String formula,
    required String name,
    required String valueText,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8ECE7)),
      ),
      child: Column(
        children: [
          Text(
            formula,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valueText,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: Color(0xFF142018),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: Color(0xFF6C746E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _areaErrorText != null ? const Color(0xFFE53935) : const Color(0xFFE8ECE7),
        ),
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
          // Section Title
          const Text(
            'Luas Lahan',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 15.5,
              color: Color(0xFF142018),
              letterSpacing: -0.2,
            ),
          ),

          const SizedBox(height: 14),

          // Unit Selector Segmented Buttons (Hektar vs Ekar)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F5F2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildUnitOption(
                    unit: AreaUnit.hectare,
                    title: 'Hektar (ha)',
                    isSelected: _selectedUnit == AreaUnit.hectare,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildUnitOption(
                    unit: AreaUnit.acre,
                    title: 'Ekar (ac)',
                    isSelected: _selectedUnit == AreaUnit.acre,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Stepper Input Control: [-] [ Field ] [+]
          Row(
            children: [
              // Minus Button
              _buildStepButton(
                key: const Key('step_minus_button'),
                icon: Icons.remove_rounded,
                onTap: _onStepMinus,
                tooltip: 'Kurang 0.25',
              ),

              const SizedBox(width: 12),

              // Numeric Input Field
              Expanded(
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAF7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _areaErrorText != null
                          ? const Color(0xFFE53935)
                          : const Color(0xFFE8ECE7),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: TextField(
                      key: const Key('area_text_field'),
                      controller: _areaController,
                      focusNode: _areaFocusNode,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: Color(0xFF142018),
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        suffixText: _selectedUnit.symbol,
                        suffixStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF6C746E),
                        ),
                      ),
                      onChanged: (_) {
                        if (_areaErrorText != null) {
                          setState(() {
                            _areaErrorText = null;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Plus Button
              _buildStepButton(
                key: const Key('step_plus_button'),
                icon: Icons.add_rounded,
                onTap: _onStepPlus,
                tooltip: 'Tambah 0.25',
              ),
            ],
          ),

          // Error text display
          if (_areaErrorText != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 14, color: Color(0xFFE53935)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _areaErrorText!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFFE53935),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // Preset Quick Shortcuts (0.25, 0.5, 1.0, 1.5, 2.75)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [0.25, 0.5, 1.0, 1.5, 2.75].map((preset) {
              final isCurrent = _parseCurrentArea() == preset;
              return GestureDetector(
                key: Key('preset_chip_$preset'),
                onTap: () => _setAreaValue(preset),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFF0D631B) : const Color(0xFFF3F5F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    preset == preset.roundToDouble()
                        ? preset.toStringAsFixed(1)
                        : preset.toStringAsFixed(2),
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                      color: isCurrent ? Colors.white : const Color(0xFF6C746E),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitOption({
    required AreaUnit unit,
    required String title,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onUnitChanged(unit),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color.fromRGBO(26, 28, 28, 0.06),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
              color: isSelected ? const Color(0xFF0D631B) : const Color(0xFF6C746E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepButton({
    Key? key,
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFEDF8EF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBFE5C8)),
          ),
          child: Icon(icon, color: const Color(0xFF0D631B), size: 24),
        ),
      ),
    );
  }

  Widget _buildBottomCta() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8ECE7))),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _onCalculate,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D631B),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.calculate_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Hitung Kebutuhan Pupuk',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet for adjusting rice nutrient recommendation dosages
class _EditNutrientBottomSheet extends StatefulWidget {
  final RiceNutrientRecommendation initialRecommendation;
  final RiceNutrientRecommendation defaultRecommendation;
  final ValueChanged<RiceNutrientRecommendation> onSave;

  const _EditNutrientBottomSheet({
    required this.initialRecommendation,
    required this.defaultRecommendation,
    required this.onSave,
  });

  @override
  State<_EditNutrientBottomSheet> createState() => _EditNutrientBottomSheetState();
}

class _EditNutrientBottomSheetState extends State<_EditNutrientBottomSheet> {
  late final TextEditingController _nController;
  late final TextEditingController _pController;
  late final TextEditingController _kController;

  String? _nError;
  String? _pError;
  String? _kError;

  @override
  void initState() {
    super.initState();
    _nController = TextEditingController(text: widget.initialRecommendation.nitrogenKgPerHa.toString());
    _pController = TextEditingController(text: widget.initialRecommendation.phosphateKgPerHa.toString());
    _kController = TextEditingController(text: widget.initialRecommendation.potassiumKgPerHa.toString());
  }

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    super.dispose();
  }

  void _onResetToDefault() {
    final def = widget.defaultRecommendation;
    setState(() {
      _nController.text = def.nitrogenKgPerHa.toString();
      _pController.text = def.phosphateKgPerHa.toString();
      _kController.text = def.potassiumKgPerHa.toString();
      _nError = null;
      _pError = null;
      _kError = null;
    });
  }

  void _onSave() {
    final nErr = FertilizerCalculatorService.validateNutrientInput(_nController.text, 'Nitrogen (N)');
    final pErr = FertilizerCalculatorService.validateNutrientInput(_pController.text, 'Fosfat (P₂O₅)');
    final kErr = FertilizerCalculatorService.validateNutrientInput(_kController.text, 'Kalium (K₂O)');

    if (nErr != null || pErr != null || kErr != null) {
      setState(() {
        _nError = nErr;
        _pError = pErr;
        _kError = kErr;
      });
      return;
    }

    final n = double.parse(_nController.text.trim().replaceAll(',', '.'));
    final p = double.parse(_pController.text.trim().replaceAll(',', '.'));
    final k = double.parse(_kController.text.trim().replaceAll(',', '.'));

    final updated = widget.initialRecommendation.copyWith(
      nitrogenKgPerHa: n,
      phosphateKgPerHa: p,
      potassiumKgPerHa: k,
      sourceLabel: 'Dosis Kustom Pengguna',
      sourceNote: 'Disesuaikan berdasarkan rekomendasi penyuluh atau uji tanah.',
    );

    widget.onSave(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sesuaikan Dosis Nutrisi',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF142018),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF6C746E)),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            'Masukkan dosis hara murni (kg/ha) sesuai anjuran penyuluh atau hasil analisis laboratorium tanah.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: Color(0xFF6C746E),
              height: 1.35,
            ),
          ),

          const SizedBox(height: 18),

          // Nutrient Input Fields
          _buildField(
            controller: _nController,
            label: 'Nitrogen (N)',
            color: const Color(0xFF0D631B),
            errorText: _nError,
          ),
          const SizedBox(height: 12),
          _buildField(
            controller: _pController,
            label: 'Fosfat (P₂O₅)',
            color: const Color(0xFF0277BD),
            errorText: _pError,
          ),
          const SizedBox(height: 12),
          _buildField(
            controller: _kController,
            label: 'Kalium (K₂O)',
            color: const Color(0xFFE65100),
            errorText: _kError,
          ),

          const SizedBox(height: 20),

          // Action Buttons: Reset ke Acuan Awal & Simpan
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _onResetToDefault,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Reset ke Acuan Awal',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF6C746E),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D631B),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required Color color,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontFamily: 'Inter',
          color: color,
          fontWeight: FontWeight.w600,
        ),
        suffixText: 'kg/ha',
        suffixStyle: const TextStyle(
          fontFamily: 'Inter',
          color: Color(0xFF6C746E),
        ),
        errorText: errorText,
        filled: true,
        fillColor: const Color(0xFFF8FAF7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8ECE7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8ECE7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: 1.5),
        ),
      ),
    );
  }
}
