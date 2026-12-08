import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/models/fertilizer_models.dart';
import 'package:app_pakar_padi/services/fertilizer_calculator_service.dart';

void main() {
  late final RiceFertilizerConfig standardConfig;
  late final String standardJsonContent;

  setUpAll(() {
    final file = File('assets/data/rice_fertilizer_recommendation.json');
    standardJsonContent = file.readAsStringSync();
    standardConfig = FertilizerCalculatorService.parseAndValidateConfig(standardJsonContent);
    FertilizerCalculatorService.setMockConfig(standardConfig);
  });

  group('Fertilizer Models Tests', () {
    test('AreaUnit conversions calculate correctly', () {
      expect(AreaUnit.hectare.toHectares(1.0), 1.0);
      expect(AreaUnit.hectare.toHectares(2.5), 2.5);
      expect(AreaUnit.hectare.fromHectares(2.5), 2.5);

      const acreToHa = 0.40468564224;
      expect(AreaUnit.acre.toHectares(1.0), closeTo(acreToHa, 1e-8));
      expect(AreaUnit.acre.fromHectares(acreToHa), closeTo(1.0, 1e-8));
    });

    test('NutrientType parses strings accurately and throws on unknown', () {
      expect(NutrientType.fromString('N'), NutrientType.nitrogen);
      expect(NutrientType.fromString('nitrogen'), NutrientType.nitrogen);
      expect(NutrientType.fromString('P2O5'), NutrientType.phosphate);
      expect(NutrientType.fromString('Fosfat'), NutrientType.phosphate);
      expect(NutrientType.fromString('K2O'), NutrientType.potassium);
      expect(NutrientType.fromString('kalium'), NutrientType.potassium);

      expect(() => NutrientType.fromString('zinc'), throwsArgumentError);
    });

    test('RiceNutrientRecommendation serialization roundtrip is clean', () {
      final rec = RiceNutrientRecommendation(
        nitrogenKgPerHa: 115.0,
        phosphateKgPerHa: 36.0,
        potassiumKgPerHa: 60.0,
        sourceLabel: 'Acuan Awal',
        sourceNote: 'Catatan uji',
      );

      final json = rec.toJson();
      final fromJson = RiceNutrientRecommendation.fromJson(json);

      expect(fromJson, equals(rec));
      expect(fromJson.nitrogenKgPerHa, 115.0);
      expect(fromJson.phosphateKgPerHa, 36.0);
      expect(fromJson.potassiumKgPerHa, 60.0);
    });

    test('FertilizerProduct serialization and model getters operate accurately', () {
      final prod = FertilizerProduct(
        name: 'Urea',
        nutrientType: NutrientType.nitrogen,
        nutrientFraction: 0.46,
        bagWeightKg: 50.0,
        description: 'Urea description',
      );

      final json = prod.toJson();
      final fromJson = FertilizerProduct.fromJson(json);

      expect(fromJson.name, 'Urea');
      expect(fromJson.nutrientType, NutrientType.nitrogen);
      expect(fromJson.nutrientFraction, 0.46);
      expect(fromJson.bagWeightKg, 50.0);
    });
  });

  group('Single Source JSON Schema Validation Tests', () {
    test('Standard assets JSON parses and validates completely without error', () {
      final config = FertilizerCalculatorService.parseAndValidateConfig(standardJsonContent);
      expect(config.crop, contains('Padi'));
      expect(config.defaultNutrient.nitrogenKgPerHa, 115.0);
      expect(config.defaultNutrient.phosphateKgPerHa, 36.0);
      expect(config.defaultNutrient.potassiumKgPerHa, 60.0);
      expect(config.fertilizerProducts.length, 3);
      expect(config.urea.nutrientFraction, 0.46);
      expect(config.sp36.nutrientFraction, 0.36);
      expect(config.kcl.nutrientFraction, 0.60);
      expect(config.urea.bagWeightKg, 50.0);
    });

    test('Malformed JSON throws FertilizerConfigurationException', () {
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig('{ invalid json:'),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Missing crop throws FertilizerConfigurationException', () {
      const invalidJson = '''
      {
        "crop": "",
        "defaultNutrient": { "nitrogenKgPerHa": 115, "phosphateKgPerHa": 36, "potassiumKgPerHa": 60 },
        "fertilizerProducts": []
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(invalidJson),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Non-positive nutrient in defaultNutrient throws FertilizerConfigurationException', () {
      const invalidN = '''
      {
        "crop": "Padi",
        "defaultNutrient": { "nitrogenKgPerHa": 0, "phosphateKgPerHa": 36, "potassiumKgPerHa": 60 },
        "fertilizerProducts": []
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(invalidN),
        throwsA(isA<FertilizerConfigurationException>()),
      );

      const negativeP = '''
      {
        "crop": "Padi",
        "defaultNutrient": { "nitrogenKgPerHa": 115, "phosphateKgPerHa": -5, "potassiumKgPerHa": 60 },
        "fertilizerProducts": []
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(negativeP),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Missing required product (e.g. KCl) throws FertilizerConfigurationException', () {
      const missingKCl = '''
      {
        "crop": "Padi",
        "defaultNutrient": { "nitrogenKgPerHa": 115, "phosphateKgPerHa": 36, "potassiumKgPerHa": 60 },
        "fertilizerProducts": [
          { "name": "Urea", "nutrientType": "nitrogen", "nutrientFraction": 0.46, "bagWeightKg": 50 },
          { "name": "SP-36", "nutrientType": "phosphate", "nutrientFraction": 0.36, "bagWeightKg": 50 }
        ]
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(missingKCl),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Invalid nutrientFraction (> 1.0 or <= 0) throws FertilizerConfigurationException', () {
      const invalidFraction = '''
      {
        "crop": "Padi",
        "defaultNutrient": { "nitrogenKgPerHa": 115, "phosphateKgPerHa": 36, "potassiumKgPerHa": 60 },
        "fertilizerProducts": [
          { "name": "Urea", "nutrientType": "nitrogen", "nutrientFraction": 1.46, "bagWeightKg": 50 },
          { "name": "SP-36", "nutrientType": "phosphate", "nutrientFraction": 0.36, "bagWeightKg": 50 },
          { "name": "KCl", "nutrientType": "potassium", "nutrientFraction": 0.60, "bagWeightKg": 50 }
        ]
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(invalidFraction),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Invalid bagWeightKg (<= 0) throws FertilizerConfigurationException', () {
      const invalidBag = '''
      {
        "crop": "Padi",
        "defaultNutrient": { "nitrogenKgPerHa": 115, "phosphateKgPerHa": 36, "potassiumKgPerHa": 60 },
        "fertilizerProducts": [
          { "name": "Urea", "nutrientType": "nitrogen", "nutrientFraction": 0.46, "bagWeightKg": 0 },
          { "name": "SP-36", "nutrientType": "phosphate", "nutrientFraction": 0.36, "bagWeightKg": 50 },
          { "name": "KCl", "nutrientType": "potassium", "nutrientFraction": 0.60, "bagWeightKg": 50 }
        ]
      }
      ''';
      expect(
        () => FertilizerCalculatorService.parseAndValidateConfig(invalidBag),
        throwsA(isA<FertilizerConfigurationException>()),
      );
    });

    test('Calling calculate without config and empty cache throws FertilizerConfigurationException', () {
      FertilizerCalculatorService.resetCache();
      expect(
        () => FertilizerCalculatorService.calculate(area: 1.0, unit: AreaUnit.hectare),
        throwsA(isA<FertilizerConfigurationException>()),
      );
      // Restore cached config for subsequent tests
      FertilizerCalculatorService.setMockConfig(standardConfig);
    });
  });

  group('FertilizerCalculatorService Deterministic Calculation Tests', () {
    test('1 hectare with default preset gives exact expected requirements and bags', () {
      final result = FertilizerCalculatorService.calculate(
        area: 1.0,
        unit: AreaUnit.hectare,
        config: standardConfig,
      );

      expect(result.inputArea, 1.0);
      expect(result.inputUnit, AreaUnit.hectare);
      expect(result.normalizedHectares, 1.0);

      // Pure nutrient requirements:
      // N = 115 * 1.0 = 115 kg
      // P2O5 = 36 * 1.0 = 36 kg
      // K2O = 60 * 1.0 = 60 kg
      expect(result.requiredNitrogenKg, closeTo(115.0, 1e-5));
      expect(result.requiredPhosphateKg, closeTo(36.0, 1e-5));
      expect(result.requiredPotassiumKg, closeTo(60.0, 1e-5));

      // Fertilizer conversions:
      // Urea = 115 / 0.46 = 250.0 kg
      // SP-36 = 36 / 0.36 = 100.0 kg
      // KCl = 60 / 0.60 = 100.0 kg
      expect(result.ureaKg, closeTo(250.0, 1e-5));
      expect(result.sp36Kg, closeTo(100.0, 1e-5));
      expect(result.kclKg, closeTo(100.0, 1e-5));

      // Bags estimate (@50 kg/bag):
      // Urea = 250 / 50 = 5.0 bags
      // SP-36 = 100 / 50 = 2.0 bags
      // KCl = 100 / 50 = 2.0 bags
      expect(result.ureaBags, closeTo(5.0, 1e-5));
      expect(result.sp36Bags, closeTo(2.0, 1e-5));
      expect(result.kclBags, closeTo(2.0, 1e-5));
    });

    test('0.5 hectare with default preset calculates exactly half', () {
      final result = FertilizerCalculatorService.calculate(
        area: 0.5,
        unit: AreaUnit.hectare,
        config: standardConfig,
      );

      expect(result.normalizedHectares, 0.5);
      expect(result.requiredNitrogenKg, closeTo(57.5, 1e-5));
      expect(result.requiredPhosphateKg, closeTo(18.0, 1e-5));
      expect(result.requiredPotassiumKg, closeTo(30.0, 1e-5));

      expect(result.ureaKg, closeTo(125.0, 1e-5));
      expect(result.sp36Kg, closeTo(50.0, 1e-5));
      expect(result.kclKg, closeTo(50.0, 1e-5));

      expect(result.ureaBags, closeTo(2.5, 1e-5));
      expect(result.sp36Bags, closeTo(1.0, 1e-5));
      expect(result.kclBags, closeTo(1.0, 1e-5));
    });

    test('0.25 hectare with default preset calculates exactly one-fourth', () {
      final result = FertilizerCalculatorService.calculate(
        area: 0.25,
        unit: AreaUnit.hectare,
        config: standardConfig,
      );

      expect(result.normalizedHectares, 0.25);
      expect(result.requiredNitrogenKg, closeTo(28.75, 1e-5));
      expect(result.requiredPhosphateKg, closeTo(9.0, 1e-5));
      expect(result.requiredPotassiumKg, closeTo(15.0, 1e-5));

      expect(result.ureaKg, closeTo(62.5, 1e-5));
      expect(result.sp36Kg, closeTo(25.0, 1e-5));
      expect(result.kclKg, closeTo(25.0, 1e-5));

      expect(result.ureaBags, closeTo(1.25, 1e-5));
      expect(result.sp36Bags, closeTo(0.5, 1e-5));
      expect(result.kclBags, closeTo(0.5, 1e-5));
    });

    test('Decimal area (2.75 ha) calculates without early truncation', () {
      final result = FertilizerCalculatorService.calculate(
        area: 2.75,
        unit: AreaUnit.hectare,
        config: standardConfig,
      );

      expect(result.normalizedHectares, 2.75);
      // N = 115 * 2.75 = 316.25 kg
      expect(result.requiredNitrogenKg, closeTo(316.25, 1e-5));
      // Urea = 316.25 / 0.46 = 687.5 kg
      expect(result.ureaKg, closeTo(687.5, 1e-5));
      expect(result.ureaBags, closeTo(13.75, 1e-5));

      // SP-36 = (36 * 2.75) / 0.36 = 275.0 kg
      expect(result.sp36Kg, closeTo(275.0, 1e-5));
      expect(result.sp36Bags, closeTo(5.5, 1e-5));

      // KCl = (60 * 2.75) / 0.60 = 275.0 kg
      expect(result.kclKg, closeTo(275.0, 1e-5));
      expect(result.kclBags, closeTo(5.5, 1e-5));
    });

    test('Acre input normalizes to hectares accurately (1 acre = 0.40468564224 ha)', () {
      final result = FertilizerCalculatorService.calculate(
        area: 1.0,
        unit: AreaUnit.acre,
        config: standardConfig,
      );

      expect(result.inputArea, 1.0);
      expect(result.inputUnit, AreaUnit.acre);
      expect(result.normalizedHectares, closeTo(0.40468564224, 1e-8));

      // Urea for 1 acre = (115 * 0.40468564224) / 0.46 = 250 * 0.40468564224 = 101.17141056 kg
      expect(result.ureaKg, closeTo(101.17141056, 1e-4));
      expect(result.ureaBags, closeTo(2.023428, 1e-4));
    });

    test('Custom nutrient dosages override presets properly and DO NOT revert to defaults', () {
      final customRec = RiceNutrientRecommendation(
        nitrogenKgPerHa: 130.0,
        phosphateKgPerHa: 45.0,
        potassiumKgPerHa: 75.0,
        sourceLabel: 'Uji Tanah Khusus',
        sourceNote: 'Dosis kustom petani',
      );

      final result = FertilizerCalculatorService.calculate(
        area: 1.0,
        unit: AreaUnit.hectare,
        config: standardConfig,
        recommendation: customRec,
      );

      // Must strictly use custom edited values (130, 45, 75), NOT JSON defaults (115, 36, 60)
      expect(result.requiredNitrogenKg, closeTo(130.0, 1e-5));
      expect(result.requiredPhosphateKg, closeTo(45.0, 1e-5));
      expect(result.requiredPotassiumKg, closeTo(75.0, 1e-5));

      // Urea = 130 / 0.46 = 282.608695...
      expect(result.ureaKg, closeTo(282.608695, 1e-4));
      // SP-36 = 45 / 0.36 = 125.0
      expect(result.sp36Kg, closeTo(125.0, 1e-4));
      // KCl = 75 / 0.60 = 125.0
      expect(result.kclKg, closeTo(125.0, 1e-4));
      expect(result.recommendationBasis.sourceLabel, 'Uji Tanah Khusus');
    });

    test('Direct custom parameter overrides recommendation object properly', () {
      final result = FertilizerCalculatorService.calculate(
        area: 1.0,
        unit: AreaUnit.hectare,
        config: standardConfig,
        customNitrogenKgPerHa: 100.0,
        customPhosphateKgPerHa: 40.0,
        customPotassiumKgPerHa: 50.0,
      );

      expect(result.requiredNitrogenKg, closeTo(100.0, 1e-5));
      expect(result.requiredPhosphateKg, closeTo(40.0, 1e-5));
      expect(result.requiredPotassiumKg, closeTo(50.0, 1e-5));

      // Urea: 100 / 0.46 = 217.391304...
      expect(result.ureaKg, closeTo(217.391304, 1e-4));
      // SP-36: 40 / 0.36 = 111.111111...
      expect(result.sp36Kg, closeTo(111.111111, 1e-4));
      // KCl: 50 / 0.60 = 83.333333...
      expect(result.kclKg, closeTo(83.333333, 1e-4));
    });

    test('Throws ArgumentError on invalid non-positive area or nutrient inputs', () {
      expect(
        () => FertilizerCalculatorService.calculate(area: 0, unit: AreaUnit.hectare, config: standardConfig),
        throwsArgumentError,
      );
      expect(
        () => FertilizerCalculatorService.calculate(area: -1.5, unit: AreaUnit.hectare, config: standardConfig),
        throwsArgumentError,
      );
      expect(
        () => FertilizerCalculatorService.calculate(
          area: 1.0,
          unit: AreaUnit.hectare,
          config: standardConfig,
          customNitrogenKgPerHa: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => FertilizerCalculatorService.calculate(
          area: 1.0,
          unit: AreaUnit.hectare,
          config: standardConfig,
          customPhosphateKgPerHa: -10,
        ),
        throwsArgumentError,
      );
      expect(
        () => FertilizerCalculatorService.calculate(
          area: 15000.0,
          unit: AreaUnit.hectare,
          config: standardConfig,
        ),
        throwsArgumentError,
      );
    });

    test('Validation helpers reject invalid strings and accept valid formats', () {
      expect(FertilizerCalculatorService.validateAreaInput('', AreaUnit.hectare), isNotNull);
      expect(FertilizerCalculatorService.validateAreaInput('abc', AreaUnit.hectare), isNotNull);
      expect(FertilizerCalculatorService.validateAreaInput('0', AreaUnit.hectare), isNotNull);
      expect(FertilizerCalculatorService.validateAreaInput('-2', AreaUnit.hectare), isNotNull);
      expect(FertilizerCalculatorService.validateAreaInput('15000', AreaUnit.hectare), isNotNull);

      expect(FertilizerCalculatorService.validateAreaInput('1.0', AreaUnit.hectare), isNull);
      expect(FertilizerCalculatorService.validateAreaInput('0,5', AreaUnit.hectare), isNull);
      expect(FertilizerCalculatorService.validateAreaInput('2.75', AreaUnit.acre), isNull);

      expect(FertilizerCalculatorService.validateNutrientInput('', 'N'), isNotNull);
      expect(FertilizerCalculatorService.validateNutrientInput('-5', 'N'), isNotNull);
      expect(FertilizerCalculatorService.validateNutrientInput('1500', 'N'), isNotNull);
      expect(FertilizerCalculatorService.validateNutrientInput('115.0', 'N'), isNull);
    });
  });
}
