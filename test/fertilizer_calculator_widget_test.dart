import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/models/fertilizer_models.dart';
import 'package:app_pakar_padi/screens/home_screen.dart';
import 'package:app_pakar_padi/screens/fertilizer_calculator_screen.dart';
import 'package:app_pakar_padi/screens/fertilizer_result_screen.dart';
import 'package:app_pakar_padi/services/fertilizer_calculator_service.dart';
import 'package:app_pakar_padi/services/history_service.dart';

void main() {
  late final RiceFertilizerConfig standardConfig;

  setUpAll(() {
    final file = File('assets/data/rice_fertilizer_recommendation.json');
    final jsonStr = file.readAsStringSync();
    standardConfig = FertilizerCalculatorService.parseAndValidateConfig(jsonStr);
    FertilizerCalculatorService.setMockConfig(standardConfig);
  });

  setUp(() {
    FertilizerCalculatorService.setMockConfig(standardConfig);
    HistoryService().clearLocalHistory();
  });

  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  group('Fertilizer Calculator Widget Tests', () {
    testWidgets('1. Dashboard banner exists and navigates to FertilizerCalculatorScreen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget(HomeScreen(onNavigate: (_) {})));
      await tester.pump(const Duration(milliseconds: 950)); // let entry animations complete

      // Verify dashboard banner presence
      expect(find.text('Kalkulator Pupuk Padi'), findsOneWidget);
      expect(find.text('Hitung kebutuhan Urea, SP-36, & KCl sesuai luas sawah Anda.'), findsOneWidget);
      expect(find.text('FITUR BARU'), findsOneWidget);

      // Tap the banner to navigate
      await tester.tap(find.text('Kalkulator Pupuk Padi'));
      await tester.pumpAndSettle();

      // Verify FertilizerCalculatorScreen is presented
      expect(find.byType(FertilizerCalculatorScreen), findsOneWidget);
      expect(
        find.text('Hitung perkiraan kebutuhan pupuk berdasarkan luas lahan dan kebutuhan nutrisi tanaman padi.'),
        findsOneWidget,
      );
    });

    testWidgets('2. Initial nutrient preset and area display render properly', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Title and Subtitle
      expect(find.text('Kalkulator Pupuk Padi'), findsOneWidget);
      expect(find.text('Acuan Kebutuhan Nutrisi'), findsOneWidget);
      expect(find.text('Ubah'), findsOneWidget);

      // Presets (115, 36, 60 kg/ha)
      expect(find.text('115 kg/ha'), findsOneWidget);
      expect(find.text('36 kg/ha'), findsOneWidget);
      expect(find.text('60 kg/ha'), findsOneWidget);

      // Area section
      expect(find.text('Luas Lahan'), findsOneWidget);
      expect(find.text('Hektar (ha)'), findsOneWidget);
      expect(find.text('Ekar (ac)'), findsOneWidget);
      
      final field = tester.widget<TextField>(find.byKey(const Key('area_text_field')));
      expect(field.controller?.text, '1.0');

      // Verify primary CTA button
      expect(find.text('Hitung Kebutuhan Pupuk'), findsOneWidget);
    });

    testWidgets('3. Stepper controls [+] and [-] increment and clamp properly', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Tap [+] (1.0 -> 1.25)
      await tester.tap(find.byKey(const Key('step_plus_button')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '1.25');

      // Tap [+] again (1.25 -> 1.50)
      await tester.tap(find.byKey(const Key('step_plus_button')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '1.50');

      // Tap [-] (1.50 -> 1.25)
      await tester.tap(find.byKey(const Key('step_minus_button')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '1.25');

      // Tap [-] multiple times to reach lowest clamp (0.25)
      await tester.tap(find.byKey(const Key('step_minus_button'))); // 1.0
      await tester.pump();
      await tester.tap(find.byKey(const Key('step_minus_button'))); // 0.75
      await tester.pump();
      await tester.tap(find.byKey(const Key('step_minus_button'))); // 0.50
      await tester.pump();
      await tester.tap(find.byKey(const Key('step_minus_button'))); // 0.25
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '0.25');

      // Tap [-] again at minimum: must NOT go <= 0
      await tester.tap(find.byKey(const Key('step_minus_button')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '0.25');
    });

    testWidgets('4. Quick preset shortcuts set values accurately', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Tap quick chip 2.75
      await tester.tap(find.byKey(const Key('preset_chip_2.75')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '2.75');

      // Tap quick chip 0.5
      await tester.tap(find.byKey(const Key('preset_chip_0.5')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('area_text_field'))).controller?.text, '0.50');
    });

    testWidgets('5. Unit selector toggles between Hektar and Ekar', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Switch to Ekar
      await tester.tap(find.text('Ekar (ac)'));
      await tester.pumpAndSettle();

      // Suffix should reflect ac
      expect(find.text('ac'), findsOneWidget);

      // Switch back to Hektar
      await tester.tap(find.text('Hektar (ha)'));
      await tester.pumpAndSettle();
      expect(find.text('ha'), findsOneWidget);
    });

    testWidgets('6. Edit nutrient bottom sheet allows customization and reset to default', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Tap "Ubah"
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();

      // Verify bottom sheet title
      expect(find.text('Sesuaikan Dosis Nutrisi'), findsOneWidget);
      expect(find.text('Reset ke Acuan Awal'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);

      // Edit N, P, K fields
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(4)); // 1 area field behind + 3 in bottom sheet

      // Enter custom values in bottom sheet fields
      await tester.enterText(fields.at(1), '100');
      await tester.enterText(fields.at(2), '40');
      await tester.enterText(fields.at(3), '50');
      await tester.pump();

      // Tap Simpan
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Verify main screen updated with custom values
      expect(find.text('100 kg/ha'), findsOneWidget);
      expect(find.text('40 kg/ha'), findsOneWidget);
      expect(find.text('50 kg/ha'), findsOneWidget);

      // Open Ubah again and test Reset ke Acuan Awal
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset ke Acuan Awal'));
      await tester.pump();

      // Save reset
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Values restored to 115, 36, 60
      expect(find.text('115 kg/ha'), findsOneWidget);
      expect(find.text('36 kg/ha'), findsOneWidget);
      expect(find.text('60 kg/ha'), findsOneWidget);
    });

    testWidgets('7. Validation error is triggered on empty or invalid area input', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Clear the text field
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();

      // Tap calculate
      await tester.tap(find.text('Hitung Kebutuhan Pupuk'));
      await tester.pump();

      expect(find.text('Luas lahan wajib diisi'), findsOneWidget);

      // Enter invalid zero
      await tester.enterText(find.byType(TextField), '0');
      await tester.pump();
      await tester.tap(find.text('Hitung Kebutuhan Pupuk'));
      await tester.pump();

      expect(find.text('Luas lahan harus lebih besar dari 0'), findsOneWidget);
    });

    testWidgets('8. Calculation navigates to FertilizerResultScreen with exact expected metrics & disclaimer', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Keep default 1.0 ha and default preset
      await tester.tap(find.text('Hitung Kebutuhan Pupuk'));
      await tester.pumpAndSettle();

      // Verify Result Screen
      expect(find.byType(FertilizerResultScreen), findsOneWidget);
      expect(find.text('Hasil Kebutuhan Pupuk'), findsOneWidget);
      expect(find.text('1.00 ha'), findsOneWidget);

      // Verify pure nutrient requirements
      expect(find.text('115.00 kg'), findsOneWidget);
      expect(find.text('36.00 kg'), findsOneWidget);
      expect(find.text('60.00 kg'), findsOneWidget);

      // Verify physical fertilizer outputs
      expect(find.text('250.00 kg'), findsOneWidget);
      expect(find.text('≈ 5.00 karung @50 kg'), findsOneWidget);
      expect(find.text('100.00 kg'), findsNWidgets(2)); // SP-36 and KCl both 100 kg
      expect(find.text('≈ 2.00 karung @50 kg'), findsNWidgets(2));

      // Verify disclaimer text presence
      expect(
        find.textContaining('Hasil merupakan estimasi berdasarkan dosis yang digunakan pada kalkulator'),
        findsOneWidget,
      );

      // Verify action buttons
      expect(find.text('Hitung Ulang'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      // Tap Hitung Ulang pops back to input screen
      await tester.tap(find.text('Hitung Ulang'));
      await tester.pumpAndSettle();

      expect(find.byType(FertilizerCalculatorScreen), findsOneWidget);
    });

    testWidgets('9. Configuration failure displays friendly user-facing error and no stack trace', (tester) async {
      FertilizerCalculatorService.resetCache();

      // Pass failing asset bundle to simulate missing or corrupted JSON configuration
      await tester.pumpWidget(
        buildTestableWidget(
          FertilizerCalculatorScreen(bundle: _FailingAssetBundle()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Verify friendly message
      expect(find.text('Kalkulator Belum Tersedia'), findsOneWidget);
      expect(
        find.text('Kalkulator pupuk belum dapat dimuat.\nSilakan coba buka kembali aplikasi.'),
        findsOneWidget,
      );

      // Verify NO stack traces or internal technical paths exposed to user
      expect(find.textContaining('assets/data/rice_fertilizer_recommendation.json'), findsNothing);
      expect(find.textContaining('FertilizerConfigurationException'), findsNothing);
      expect(find.textContaining('FormatException'), findsNothing);

      // Verify retry button exists
      expect(find.text('Coba Lagi'), findsOneWidget);

      // Restore mock config for subsequent tests
      FertilizerCalculatorService.setMockConfig(standardConfig);
    });

    testWidgets('10. Custom edited nutrient targets calculate correctly and DO NOT revert to defaults', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const FertilizerCalculatorScreen()));
      await tester.pumpAndSettle();

      // Tap "Ubah" to open bottom sheet
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();

      // Input custom nutrients: N = 130, P = 45, K = 75 (indices 1, 2, 3 in bottom sheet)
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(1), '130');
      await tester.enterText(textFields.at(2), '45');
      await tester.enterText(textFields.at(3), '75');
      await tester.pump();

      // Tap "Simpan"
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Verify updated values on main screen
      expect(find.text('130 kg/ha'), findsOneWidget);
      expect(find.text('45 kg/ha'), findsOneWidget);
      expect(find.text('75 kg/ha'), findsOneWidget);

      // Calculate with 1.0 ha
      await tester.tap(find.text('Hitung Kebutuhan Pupuk'));
      await tester.pumpAndSettle();

      // Result screen must use edited values (130, 45, 75)
      expect(find.byType(FertilizerResultScreen), findsOneWidget);
      expect(find.text('130.00 kg'), findsOneWidget);
      expect(find.text('45.00 kg'), findsOneWidget);
      expect(find.text('75.00 kg'), findsOneWidget);

      // Urea: 130 / 0.46 = 282.61 kg
      expect(find.text('282.61 kg'), findsOneWidget);
      // SP-36: 45 / 0.36 = 125.00 kg
      // KCl: 75 / 0.60 = 125.00 kg
      expect(find.text('125.00 kg'), findsNWidgets(2));
    });
  });
}

class _FailingAssetBundle extends Fake implements AssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) {
    return Future.error(Exception('Simulated asset failure'));
  }

  @override
  Future<ByteData> load(String key) {
    return Future.error(Exception('Simulated asset failure'));
  }
}
