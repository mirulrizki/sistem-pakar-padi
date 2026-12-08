import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/fertilizer_models.dart';

/// Pure, deterministic calculation service for Rice Fertilizer Calculator (Kalkulator Pupuk Padi).
/// Strictly handles rice crop fertilization without AI, Vision, Chatbot, or CFEngine dependencies.
/// All domain nutrient presets and fertilizer product fractions are loaded from the single source of truth:
/// assets/data/rice_fertilizer_recommendation.json.
class FertilizerCalculatorService {
  static const String assetPath = 'assets/data/rice_fertilizer_recommendation.json';

  // Exact standard conversion constant: 1 acre = 0.40468564224 hectare
  static const double hectaresPerAcre = 0.40468564224;

  // Max realistic safety boundaries
  static const double maxRealisticAreaHa = 10000.0;
  static const double maxRealisticNutrientKgPerHa = 1000.0;

  // Cached configuration loaded from JSON asset
  static RiceFertilizerConfig? _cachedConfig;

  /// Resets the in-memory cached configuration (used in tests or reloading)
  static void resetCache() {
    _cachedConfig = null;
  }

  /// Sets an explicit configuration in-memory (useful in tests)
  static void setMockConfig(RiceFertilizerConfig config) {
    _cachedConfig = config;
  }

  /// Returns the current cached configuration, or null if not yet loaded.
  static RiceFertilizerConfig? get cachedConfig => _cachedConfig;

  /// Parses and strictly validates raw JSON against domain schema rules.
  /// Throws [FertilizerConfigurationException] if JSON is invalid or domain constraints are violated.
  static RiceFertilizerConfig parseAndValidateConfig(String rawJson) {
    dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (e) {
      throw FertilizerConfigurationException('Format JSON konfigurasi pupuk tidak valid', e);
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FertilizerConfigurationException('Root konfigurasi pupuk harus berupa JSON Object');
    }

    // 1. Validate crop string
    final crop = decoded['crop']?.toString().trim();
    if (crop == null || crop.isEmpty) {
      throw const FertilizerConfigurationException('Field "crop" wajib ada dan tidak boleh kosong');
    }

    final targetYield = decoded['targetYield']?.toString().trim() ?? '';

    // 2. Validate defaultNutrient
    final rawNutrient = decoded['defaultNutrient'];
    if (rawNutrient is! Map<String, dynamic>) {
      throw const FertilizerConfigurationException('Field "defaultNutrient" wajib berupa JSON Object');
    }

    final rawN = rawNutrient['nitrogenKgPerHa'];
    if (rawN is! num || rawN <= 0) {
      throw const FertilizerConfigurationException(
        'Nilai "nitrogenKgPerHa" harus berupa angka lebih besar dari 0',
      );
    }

    final rawP = rawNutrient['phosphateKgPerHa'];
    if (rawP is! num || rawP <= 0) {
      throw const FertilizerConfigurationException(
        'Nilai "phosphateKgPerHa" harus berupa angka lebih besar dari 0',
      );
    }

    final rawK = rawNutrient['potassiumKgPerHa'];
    if (rawK is! num || rawK <= 0) {
      throw const FertilizerConfigurationException(
        'Nilai "potassiumKgPerHa" harus berupa angka lebih besar dari 0',
      );
    }

    final defaultNutrient = RiceNutrientRecommendation(
      nitrogenKgPerHa: rawN.toDouble(),
      phosphateKgPerHa: rawP.toDouble(),
      potassiumKgPerHa: rawK.toDouble(),
      sourceLabel: rawNutrient['sourceLabel']?.toString().trim() ?? 'Acuan Awal Kebutuhan Nutrisi',
      sourceNote: rawNutrient['sourceNote']?.toString().trim() ?? '',
    );

    // 3. Validate fertilizerProducts
    final rawProducts = decoded['fertilizerProducts'];
    if (rawProducts is! List || rawProducts.isEmpty) {
      throw const FertilizerConfigurationException(
        'Field "fertilizerProducts" wajib berupa daftar produk yang tidak kosong',
      );
    }

    final List<FertilizerProduct> products = [];
    for (int i = 0; i < rawProducts.length; i++) {
      final item = rawProducts[i];
      if (item is! Map<String, dynamic>) {
        throw FertilizerConfigurationException('Item produk ke-$i bukan berupa JSON Object');
      }

      final product = FertilizerProduct.fromJson(item);

      // Validate nutrientFraction: > 0 and <= 1.0
      if (product.nutrientFraction <= 0 || product.nutrientFraction > 1.0) {
        throw FertilizerConfigurationException(
          'Fraksi nutrisi untuk ${product.name} (${product.nutrientFraction}) tidak valid (harus > 0 dan <= 1)',
        );
      }

      // Validate bagWeightKg: > 0
      if (product.bagWeightKg <= 0) {
        throw FertilizerConfigurationException(
          'Bobot karung untuk ${product.name} (${product.bagWeightKg}) tidak valid (harus > 0)',
        );
      }

      products.add(product);
    }

    // Verify all 3 required single-nutrient fertilizer products exist
    final hasUrea = products.any((p) => p.nutrientType == NutrientType.nitrogen);
    if (!hasUrea) {
      throw const FertilizerConfigurationException(
        'Produk pupuk tunggal Nitrogen (Urea) tidak ditemukan dalam daftar produk',
      );
    }

    final hasSP36 = products.any((p) => p.nutrientType == NutrientType.phosphate);
    if (!hasSP36) {
      throw const FertilizerConfigurationException(
        'Produk pupuk tunggal Fosfat (SP-36) tidak ditemukan dalam daftar produk',
      );
    }

    final hasKCl = products.any((p) => p.nutrientType == NutrientType.potassium);
    if (!hasKCl) {
      throw const FertilizerConfigurationException(
        'Produk pupuk tunggal Kalium (KCl) tidak ditemukan dalam daftar produk',
      );
    }

    return RiceFertilizerConfig(
      crop: crop,
      targetYield: targetYield,
      defaultNutrient: defaultNutrient,
      fertilizerProducts: products,
    );
  }

  /// Loads the structured recommendation configuration from the local JSON asset.
  /// If asset is missing, malformed, or invalid, throws [FertilizerConfigurationException].
  /// Does NOT silently substitute with hardcoded numbers.
  static Future<RiceFertilizerConfig> loadConfig({
    AssetBundle? bundle,
    bool forceReload = false,
  }) async {
    if (!forceReload && _cachedConfig != null) {
      return _cachedConfig!;
    }

    try {
      final activeBundle = bundle ?? rootBundle;
      final jsonString = await activeBundle.loadString(assetPath);
      final config = parseAndValidateConfig(jsonString);
      _cachedConfig = config;
      return config;
    } on FertilizerConfigurationException {
      rethrow;
    } catch (e) {
      throw FertilizerConfigurationException(
        'Gagal membaca berkas konfigurasi acuan pupuk: $assetPath',
        e,
      );
    }
  }

  /// Normalizes any supported area unit to hectares
  static double normalizeToHectares(double area, AreaUnit unit) {
    if (area <= 0) {
      throw ArgumentError('Luas lahan harus lebih besar dari 0');
    }
    return unit.toHectares(area);
  }

  /// Validates input area
  static String? validateAreaInput(String? text, AreaUnit unit) {
    if (text == null || text.trim().isEmpty) {
      return 'Luas lahan wajib diisi';
    }
    final clean = text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(clean);
    if (parsed == null) {
      return 'Format angka luas lahan tidak valid';
    }
    if (parsed <= 0) {
      return 'Luas lahan harus lebih besar dari 0';
    }
    final normalized = unit.toHectares(parsed);
    if (normalized > maxRealisticAreaHa) {
      return 'Maksimal luas lahan adalah 10.000 ha';
    }
    return null;
  }

  /// Validates custom nutrient dosage input
  static String? validateNutrientInput(String? text, String fieldLabel) {
    if (text == null || text.trim().isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    final clean = text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(clean);
    if (parsed == null) {
      return 'Format angka $fieldLabel tidak valid';
    }
    if (parsed <= 0) {
      return '$fieldLabel harus lebih besar dari 0';
    }
    if (parsed > maxRealisticNutrientKgPerHa) {
      return '$fieldLabel melebihi batas wajar (maks 1.000 kg/ha)';
    }
    return null;
  }

  /// Calculates pure nutrient requirements and single fertilizer conversions deterministically.
  /// Does NOT round early to preserve internal precision.
  static FertilizerCalculationResult calculate({
    required double area,
    required AreaUnit unit,
    RiceFertilizerConfig? config,
    RiceNutrientRecommendation? recommendation,
    double? customNitrogenKgPerHa,
    double? customPhosphateKgPerHa,
    double? customPotassiumKgPerHa,
  }) {
    if (area <= 0) {
      throw ArgumentError('Luas lahan harus lebih besar dari 0');
    }

    final activeConfig = config ?? _cachedConfig;
    if (activeConfig == null) {
      throw const FertilizerConfigurationException(
        'Konfigurasi acuan pupuk belum dimuat. Panggil loadConfig() terlebih dahulu.',
      );
    }

    final basis = recommendation ?? activeConfig.defaultNutrient;
    final effectiveN = customNitrogenKgPerHa ?? basis.nitrogenKgPerHa;
    final effectiveP2O5 = customPhosphateKgPerHa ?? basis.phosphateKgPerHa;
    final effectiveK2O = customPotassiumKgPerHa ?? basis.potassiumKgPerHa;

    if (effectiveN <= 0 || effectiveP2O5 <= 0 || effectiveK2O <= 0) {
      throw ArgumentError('Dosis nutrisi harus lebih besar dari 0');
    }

    final normalizedHa = unit.toHectares(area);
    if (normalizedHa > maxRealisticAreaHa) {
      throw ArgumentError('Luas lahan melebihi batas maksimal 10.000 ha');
    }

    // 1. Pure nutrient requirements (kg)
    final requiredN = effectiveN * normalizedHa;
    final requiredP2O5 = effectiveP2O5 * normalizedHa;
    final requiredK2O = effectiveK2O * normalizedHa;

    // 2. Physical fertilizer requirements (kg) using fractions from single-source config
    final urea = activeConfig.urea;
    final sp36 = activeConfig.sp36;
    final kcl = activeConfig.kcl;

    final ureaKg = requiredN / urea.nutrientFraction;
    final sp36Kg = requiredP2O5 / sp36.nutrientFraction;
    final kclKg = requiredK2O / kcl.nutrientFraction;

    // 3. Commercial bags using bagWeightKg from single-source config
    final ureaBags = ureaKg / urea.bagWeightKg;
    final sp36Bags = sp36Kg / sp36.bagWeightKg;
    final kclBags = kclKg / kcl.bagWeightKg;

    final effectiveRecommendation = basis.copyWith(
      nitrogenKgPerHa: effectiveN,
      phosphateKgPerHa: effectiveP2O5,
      potassiumKgPerHa: effectiveK2O,
    );

    return FertilizerCalculationResult(
      inputArea: area,
      inputUnit: unit,
      normalizedHectares: normalizedHa,
      requiredNitrogenKg: requiredN,
      requiredPhosphateKg: requiredP2O5,
      requiredPotassiumKg: requiredK2O,
      ureaKg: ureaKg,
      sp36Kg: sp36Kg,
      kclKg: kclKg,
      ureaBags: ureaBags,
      sp36Bags: sp36Bags,
      kclBags: kclBags,
      recommendationBasis: effectiveRecommendation,
      configBasis: activeConfig,
    );
  }
}
