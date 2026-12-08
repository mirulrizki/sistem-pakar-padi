/// Models for Rice Fertilizer Calculator (Kalkulator Pupuk Padi)
/// Designed strictly for rice (tanaman padi).
library;

/// Supported area units for land measurement
enum AreaUnit {
  hectare('Hektar', 'ha', 1.0),
  acre('Ekar', 'ac', 0.40468564224);

  final String label;
  final String symbol;
  final double toHectaresFactor;

  const AreaUnit(this.label, this.symbol, this.toHectaresFactor);

  /// Converts a given value in this unit to normalized hectares
  double toHectares(double value) => value * toHectaresFactor;

  /// Converts a value in hectares to this unit
  double fromHectares(double hectares) => hectares / toHectaresFactor;
}

/// Primary macronutrients for rice fertilization
enum NutrientType {
  nitrogen('Nitrogen', 'N'),
  phosphate('Fosfat', 'P₂O₅'),
  potassium('Kalium', 'K₂O');

  final String label;
  final String chemicalFormula;

  const NutrientType(this.label, this.chemicalFormula);

  static NutrientType fromString(String str) {
    final lower = str.trim().toLowerCase();
    if (lower == 'nitrogen' || lower == 'n') return NutrientType.nitrogen;
    if (lower == 'phosphate' || lower == 'p2o5' || lower == 'p' || lower == 'fosfat') {
      return NutrientType.phosphate;
    }
    if (lower == 'potassium' || lower == 'k2o' || lower == 'k' || lower == 'kalium') {
      return NutrientType.potassium;
    }
    throw ArgumentError('Tipe nutrisi tidak dikenal: $str');
  }
}

/// Baseline rice nutrient recommendation (Acuan Awal Kebutuhan Nutrisi)
class RiceNutrientRecommendation {
  final double nitrogenKgPerHa;
  final double phosphateKgPerHa;
  final double potassiumKgPerHa;
  final String sourceLabel;
  final String sourceNote;

  const RiceNutrientRecommendation({
    required this.nitrogenKgPerHa,
    required this.phosphateKgPerHa,
    required this.potassiumKgPerHa,
    required this.sourceLabel,
    required this.sourceNote,
  });

  RiceNutrientRecommendation copyWith({
    double? nitrogenKgPerHa,
    double? phosphateKgPerHa,
    double? potassiumKgPerHa,
    String? sourceLabel,
    String? sourceNote,
  }) {
    return RiceNutrientRecommendation(
      nitrogenKgPerHa: nitrogenKgPerHa ?? this.nitrogenKgPerHa,
      phosphateKgPerHa: phosphateKgPerHa ?? this.phosphateKgPerHa,
      potassiumKgPerHa: potassiumKgPerHa ?? this.potassiumKgPerHa,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      sourceNote: sourceNote ?? this.sourceNote,
    );
  }

  factory RiceNutrientRecommendation.fromJson(Map<String, dynamic> json) {
    return RiceNutrientRecommendation(
      nitrogenKgPerHa: (json['nitrogenKgPerHa'] as num).toDouble(),
      phosphateKgPerHa: (json['phosphateKgPerHa'] as num).toDouble(),
      potassiumKgPerHa: (json['potassiumKgPerHa'] as num).toDouble(),
      sourceLabel: json['sourceLabel']?.toString() ?? 'Acuan Awal Kebutuhan Nutrisi',
      sourceNote: json['sourceNote']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nitrogenKgPerHa': nitrogenKgPerHa,
        'phosphateKgPerHa': phosphateKgPerHa,
        'potassiumKgPerHa': potassiumKgPerHa,
        'sourceLabel': sourceLabel,
        'sourceNote': sourceNote,
      };

  @override
  String toString() =>
      'RiceNutrientRecommendation(N: $nitrogenKgPerHa, P2O5: $phosphateKgPerHa, K2O: $potassiumKgPerHa)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RiceNutrientRecommendation &&
          runtimeType == other.runtimeType &&
          nitrogenKgPerHa == other.nitrogenKgPerHa &&
          phosphateKgPerHa == other.phosphateKgPerHa &&
          potassiumKgPerHa == other.potassiumKgPerHa &&
          sourceLabel == other.sourceLabel &&
          sourceNote == other.sourceNote;

  @override
  int get hashCode => Object.hash(
        nitrogenKgPerHa,
        phosphateKgPerHa,
        potassiumKgPerHa,
        sourceLabel,
        sourceNote,
      );
}

/// Controlled configuration exception thrown when JSON asset is missing, malformed, or violates schema rules.
class FertilizerConfigurationException implements Exception {
  final String message;
  final Object? cause;

  const FertilizerConfigurationException(this.message, [this.cause]);

  @override
  String toString() => 'FertilizerConfigurationException: $message';
}

/// Commercial single-nutrient fertilizer product specification
class FertilizerProduct {
  final String name;
  final NutrientType nutrientType;
  final double nutrientFraction;
  final double bagWeightKg;
  final String description;

  const FertilizerProduct({
    required this.name,
    required this.nutrientType,
    required this.nutrientFraction,
    required this.bagWeightKg,
    this.description = '',
  });

  factory FertilizerProduct.fromJson(Map<String, dynamic> json) {
    final nameVal = json['name']?.toString().trim();
    if (nameVal == null || nameVal.isEmpty) {
      throw const FertilizerConfigurationException('Nama produk pupuk tidak boleh kosong');
    }

    final rawType = json['nutrientType']?.toString().trim();
    if (rawType == null || rawType.isEmpty) {
      throw FertilizerConfigurationException('Tipe nutrisi untuk produk $nameVal tidak ditentukan');
    }
    final nutrientType = NutrientType.fromString(rawType);

    final rawFraction = json['nutrientFraction'];
    if (rawFraction is! num) {
      throw FertilizerConfigurationException('Fraksi hara untuk produk $nameVal tidak valid atau bukan angka');
    }
    final fraction = rawFraction.toDouble();

    final rawBagWeight = json['bagWeightKg'];
    if (rawBagWeight is! num) {
      throw FertilizerConfigurationException('Bobot karung untuk produk $nameVal tidak valid atau bukan angka');
    }
    final bagWeight = rawBagWeight.toDouble();

    return FertilizerProduct(
      name: nameVal,
      nutrientType: nutrientType,
      nutrientFraction: fraction,
      bagWeightKg: bagWeight,
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'nutrientType': nutrientType.name,
        'nutrientFraction': nutrientFraction,
        'bagWeightKg': bagWeightKg,
        'description': description,
      };

  @override
  String toString() =>
      'FertilizerProduct(name: $name, type: ${nutrientType.name}, fraction: $nutrientFraction, bag: ${bagWeightKg}kg)';
}

/// Structured single-source configuration loaded from JSON asset
class RiceFertilizerConfig {
  final String crop;
  final String targetYield;
  final RiceNutrientRecommendation defaultNutrient;
  final List<FertilizerProduct> fertilizerProducts;

  const RiceFertilizerConfig({
    required this.crop,
    required this.targetYield,
    required this.defaultNutrient,
    required this.fertilizerProducts,
  });

  FertilizerProduct get urea => fertilizerProducts.firstWhere(
        (p) => p.nutrientType == NutrientType.nitrogen,
        orElse: () => throw const FertilizerConfigurationException(
          'Produk pupuk Nitrogen (Urea) tidak ditemukan dalam konfigurasi',
        ),
      );

  FertilizerProduct get sp36 => fertilizerProducts.firstWhere(
        (p) => p.nutrientType == NutrientType.phosphate,
        orElse: () => throw const FertilizerConfigurationException(
          'Produk pupuk Fosfat (SP-36) tidak ditemukan dalam konfigurasi',
        ),
      );

  FertilizerProduct get kcl => fertilizerProducts.firstWhere(
        (p) => p.nutrientType == NutrientType.potassium,
        orElse: () => throw const FertilizerConfigurationException(
          'Produk pupuk Kalium (KCl) tidak ditemukan dalam konfigurasi',
        ),
      );

  @override
  String toString() =>
      'RiceFertilizerConfig(crop: $crop, defaultNutrient: $defaultNutrient, products: ${fertilizerProducts.length})';
}

/// Deterministic result of fertilizer requirement calculation
class FertilizerCalculationResult {
  final double inputArea;
  final AreaUnit inputUnit;
  final double normalizedHectares;

  // Pure nutrient requirements (kg)
  final double requiredNitrogenKg;
  final double requiredPhosphateKg;
  final double requiredPotassiumKg;

  // Physical fertilizer requirements (kg)
  final double ureaKg;
  final double sp36Kg;
  final double kclKg;

  // Commercial bag estimates
  final double ureaBags;
  final double sp36Bags;
  final double kclBags;

  // Active nutrient recommendation basis
  final RiceNutrientRecommendation recommendationBasis;

  // Configuration basis used for calculation
  final RiceFertilizerConfig? configBasis;

  const FertilizerCalculationResult({
    required this.inputArea,
    required this.inputUnit,
    required this.normalizedHectares,
    required this.requiredNitrogenKg,
    required this.requiredPhosphateKg,
    required this.requiredPotassiumKg,
    required this.ureaKg,
    required this.sp36Kg,
    required this.kclKg,
    required this.ureaBags,
    required this.sp36Bags,
    required this.kclBags,
    required this.recommendationBasis,
    this.configBasis,
  });
}
