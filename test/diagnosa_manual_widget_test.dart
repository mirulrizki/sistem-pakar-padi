import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/screens/diagnosa_screen.dart';
import 'package:app_pakar_padi/services/knowledge_service.dart';
import 'package:app_pakar_padi/services/symptom_service.dart' as ss;
import 'package:app_pakar_padi/services/cf_engine.dart';
import 'package:app_pakar_padi/models/models.dart' show Symptom;

KnowledgeBaseData createMockKnowledgeBase() {
  final symptoms = [
    ss.Symptom(id: 'G01', description: 'Bercak coklat belah ketupat pada daun'),
    ss.Symptom(id: 'G02', description: 'Tangkai malai membusuk dan berwarna coklat kehitaman'),
    ss.Symptom(id: 'G03', description: 'Bulir padi hampa atau tidak terisi penuh'),
    ss.Symptom(id: 'G04', description: 'Pinggiran daun menguning dan mengering mulai dari ujung'),
    ss.Symptom(id: 'G05', description: 'Pangkal batang menghitam dan berbau busuk'),
    ss.Symptom(id: 'G06', description: 'Tanaman kerdil dan anakan berkurang drastis'),
    ss.Symptom(id: 'G07', description: 'Bercak oval keabu-abuan dengan tepi coklat gelap pada pelepah'),
    ss.Symptom(id: 'G08', description: 'Daun menggulung secara longitudinal dan kaku memutih'),
    ss.Symptom(id: 'G09', description: 'Garis-garis kuning kecoklatan memanjang sejajar tulang daun'),
    ss.Symptom(id: 'G10', description: 'Daun menguning mulai dari daun muda hingga tua'),
    ss.Symptom(id: 'G11', description: 'Batang mudah patah dan rapuh'),
    ss.Symptom(id: 'G12', description: 'Rebah pada tanaman padi sebelum masa panen'),
    ss.Symptom(id: 'G13', description: 'Anakan padi tumbuh abnormal dan bercabang banyak'),
    ss.Symptom(id: 'G99', description: 'Gejala eksperimental tanaman di luar kategori baku'),
  ];

  final diseases = [
    Disease(
      id: 'P01',
      name: 'Blas (Pyricularia oryzae)',
      localName: 'Blas / Patah Leher',
      description: 'Penyakit jamur merusak daun dan malai.',
      prevention: ['Gunakan benih tahan blas'],
      treatment: ['Fungsida berbahan aktif trisiklazol'],
    ),
    Disease(
      id: 'P02',
      name: 'Hawar Daun Bakteri (Xanthomonas oryzae)',
      localName: 'Kresek',
      description: 'Bakteri merusak jaringan daun.',
      prevention: ['Sanitasi lingkungan'],
      treatment: ['Bakterisida'],
    ),
  ];

  final rules = [
    Rule(diseaseId: 'P01', symptomId: 'G01', cfPakar: 0.8),
    Rule(diseaseId: 'P01', symptomId: 'G02', cfPakar: 0.9),
    Rule(diseaseId: 'P01', symptomId: 'G03', cfPakar: 0.6),
    Rule(diseaseId: 'P02', symptomId: 'G04', cfPakar: 0.8),
    Rule(diseaseId: 'P01', symptomId: 'G05', cfPakar: 0.4),
    Rule(diseaseId: 'P01', symptomId: 'G06', cfPakar: 0.4),
    Rule(diseaseId: 'P01', symptomId: 'G07', cfPakar: 0.6),
    Rule(diseaseId: 'P01', symptomId: 'G08', cfPakar: 0.5),
    Rule(diseaseId: 'P01', symptomId: 'G09', cfPakar: 0.5),
    Rule(diseaseId: 'P01', symptomId: 'G10', cfPakar: 0.4),
    Rule(diseaseId: 'P01', symptomId: 'G11', cfPakar: 0.5),
    Rule(diseaseId: 'P01', symptomId: 'G12', cfPakar: 0.6),
    Rule(diseaseId: 'P01', symptomId: 'G13', cfPakar: 0.5),
    Rule(diseaseId: 'P01', symptomId: 'G99', cfPakar: 0.3),
  ];

  return KnowledgeBaseData(diseases: diseases, symptoms: symptoms, rules: rules);
}

void main() {
  group('DiagnosaScreen Comprehensive Verification', () {
    testWidgets('1. Render on 360x640 without overflow (isTab: false)', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            knowledgeBaseLoader: () async => createMockKnowledgeBase(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top bar check: has back button
      expect(find.text('Diagnosa Manual'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.eco_rounded), findsNothing); // not tab mode

      // Guidance card
      expect(find.text('Panduan Pengisian'), findsOneWidget);

      // Summary row (3 cards)
      expect(find.text('14 Gejala'), findsOneWidget);
      expect(find.text('0 Dipilih'), findsOneWidget);
      expect(find.text('Metode CF'), findsOneWidget);

      // First Category Header visible in initial viewport
      expect(find.text('GEJALA DAUN'), findsOneWidget);

      // Bottom floating panel visible above bottom
      expect(find.text('0 gejala dipilih'), findsOneWidget);
      expect(find.text('Proses Diagnosa'), findsOneWidget);

      // Scroll and verify subsequent categories on 360x640
      final scrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(find.text('GEJALA MALAI & GABAH'), 200, scrollable: scrollable);
      expect(find.text('GEJALA MALAI & GABAH'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('GEJALA BATANG'), 200, scrollable: scrollable);
      expect(find.text('GEJALA BATANG'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('GEJALA PERTUMBUHAN & HAMA'), 200, scrollable: scrollable);
      expect(find.text('GEJALA PERTUMBUHAN & HAMA'), findsOneWidget);

      // Fallback category header for G99
      await tester.scrollUntilVisible(find.text('GEJALA LAINNYA'), 200, scrollable: scrollable);
      expect(find.text('GEJALA LAINNYA'), findsOneWidget);
    });

    testWidgets('2. Render on 412x915 without overflow (isTab: true in MainNav environment)', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 24, top: 40);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            extendBody: true,
            body: DiagnosaScreen(
              isTab: true,
              knowledgeBaseLoader: () async => createMockKnowledgeBase(),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  height: 54,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top bar check: in tab mode, shows eco leaf brand icon instead of pop back button
      expect(find.text('Diagnosa Manual'), findsOneWidget);
      expect(find.byIcon(Icons.eco_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

      // Summary cards rendered
      expect(find.text('14 Gejala'), findsOneWidget);
      expect(find.text('0 Dipilih'), findsOneWidget);
      expect(find.text('Metode CF'), findsOneWidget);
    });

    testWidgets('3. In isTab: true, floating bottom panel sits directly above bottom nav with 10-14dp gap', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 34, top: 40);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            extendBody: true,
            body: DiagnosaScreen(
              isTab: true,
              knowledgeBaseLoader: () async => createMockKnowledgeBase(),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  key: const Key('main_bottom_nav_bar'),
                  height: 54,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBarRect = tester.getRect(find.byKey(const Key('main_bottom_nav_bar')));
      final actionPanelRect = tester.getRect(find.byKey(const Key('diagnosa_floating_action_panel')));

      final gap = navBarRect.top - actionPanelRect.bottom;
      expect(actionPanelRect.bottom < navBarRect.top, isTrue,
          reason: 'Diagnosa action panel bottom must be strictly above bottom nav top');
      expect(gap >= 10.0 && gap <= 14.0, isTrue,
          reason: 'Gap between action panel and bottom nav must be 10-14dp (actual: $gap dp)');
    });

    testWidgets('3b. In isTab: true on 412x915 tall screen, panel has 10-14dp gap above bottom nav', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 24, top: 40);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            extendBody: true,
            body: DiagnosaScreen(
              isTab: true,
              knowledgeBaseLoader: () async => createMockKnowledgeBase(),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  key: const Key('main_bottom_nav_bar_412'),
                  height: 54,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBarRect = tester.getRect(find.byKey(const Key('main_bottom_nav_bar_412')));
      final actionPanelRect = tester.getRect(find.byKey(const Key('diagnosa_floating_action_panel')));

      final gap = navBarRect.top - actionPanelRect.bottom;
      expect(actionPanelRect.bottom < navBarRect.top, isTrue);
      expect(gap >= 10.0 && gap <= 14.0, isTrue,
          reason: 'Gap on 412x915 must be 10-14dp (actual: $gap dp)');
    });

    testWidgets('3c. In isTab: false (standalone mode), panel sits near bottom without navbar gap', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 34, top: 40);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            knowledgeBaseLoader: () async => createMockKnowledgeBase(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final actionPanelRect = tester.getRect(find.byKey(const Key('diagnosa_floating_action_panel')));
      final bottomDistance = 844 - actionPanelRect.bottom;

      // In standalone mode with 34dp bottom safe area, distance should be safeArea (34) + 12 = 46dp
      expect(bottomDistance, equals(46.0),
          reason: 'In standalone mode, action panel distance should be safeArea (34) + 12 = 46dp (actual: $bottomDistance dp)');
    });

    testWidgets('3d. In isTab: true on 360x640 compact screen, panel has 10-14dp gap above bottom nav', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = FakeViewPadding.zero;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            extendBody: true,
            body: DiagnosaScreen(
              isTab: true,
              knowledgeBaseLoader: () async => createMockKnowledgeBase(),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  key: const Key('main_bottom_nav_bar_360'),
                  height: 54,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBarRect = tester.getRect(find.byKey(const Key('main_bottom_nav_bar_360')));
      final actionPanelRect = tester.getRect(find.byKey(const Key('diagnosa_floating_action_panel')));

      final gap = navBarRect.top - actionPanelRect.bottom;
      expect(actionPanelRect.bottom < navBarRect.top, isTrue);
      expect(gap >= 10.0 && gap <= 14.0, isTrue,
          reason: 'Gap on 360x640 must be 10-14dp (actual: $gap dp)');
    });

    testWidgets('4. Selection behavior: default confidence 0.8 (Yakin) and all 4 CF User options visible/accessible', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            knowledgeBaseLoader: () async => createMockKnowledgeBase(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial state: 0 dipilih
      expect(find.text('0 Dipilih'), findsOneWidget);
      expect(find.text('0 gejala dipilih'), findsOneWidget);

      // Tap on G01 symptom card
      final g01Card = find.text('Bercak coklat belah ketupat pada daun');
      expect(g01Card, findsOneWidget);
      await tester.tap(g01Card);
      await tester.pumpAndSettle();

      // Verify dynamic summary update
      expect(find.text('1 Dipilih'), findsOneWidget);
      expect(find.text('1 gejala dipilih.'), findsOneWidget);

      // Verify all 4 CF User pills are displayed:
      // Tidak Tahu (0.2), Sedikit Yakin (0.4), Cukup Yakin (0.6), Yakin (0.8)
      expect(find.text('Tidak Tahu'), findsOneWidget);
      expect(find.text('Sedikit Yakin'), findsOneWidget);
      expect(find.text('Cukup Yakin'), findsOneWidget);
      expect(find.text('Yakin'), findsOneWidget);

      // Verify that default confidence on first select is Yakin (0.8)
      // Check that Yakin pill has active style (white text on dark green)
      final yakinText = tester.widget<Text>(find.text('Yakin'));
      expect(yakinText.style?.color, equals(Colors.white));

      // Switch to Sedikit Yakin (0.4)
      await tester.tap(find.text('Sedikit Yakin'));
      await tester.pumpAndSettle();

      final sedikitYakinText = tester.widget<Text>(find.text('Sedikit Yakin'));
      expect(sedikitYakinText.style?.color, equals(Colors.white));

      // Switch to Tidak Tahu (0.2)
      await tester.tap(find.text('Tidak Tahu'));
      await tester.pumpAndSettle();

      final tidakTahuText = tester.widget<Text>(find.text('Tidak Tahu'));
      expect(tidakTahuText.style?.color, equals(Colors.white));

      // Switch to Cukup Yakin (0.6)
      await tester.tap(find.text('Cukup Yakin'));
      await tester.pumpAndSettle();

      final cukupYakinText = tester.widget<Text>(find.text('Cukup Yakin'));
      expect(cukupYakinText.style?.color, equals(Colors.white));

      // Deselect G01 by tapping the card again
      await tester.tap(g01Card);
      await tester.pumpAndSettle();

      expect(find.text('0 Dipilih'), findsOneWidget);
      expect(find.text('0 gejala dipilih'), findsOneWidget);
    });

    testWidgets('5. Last symptom in scroll view is 100% scrollable and not blocked by action panel', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            extendBody: true,
            body: DiagnosaScreen(
              isTab: true,
              knowledgeBaseLoader: () async => createMockKnowledgeBase(),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  height: 54,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to bottom until G99 (the last symptom) is fully in view
      final lastSymptomFinder = find.text('Gejala eksperimental tanaman di luar kategori baku');
      await tester.scrollUntilVisible(
        lastSymptomFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(lastSymptomFinder, findsOneWidget);

      // Verify the last symptom's bounding box does not collide with the action panel
      final actionPanelRect = tester.getRect(find.byKey(const Key('diagnosa_floating_action_panel')));

      final lastSymptomRect = tester.getRect(lastSymptomFinder);
      expect(lastSymptomRect.bottom < actionPanelRect.top, isTrue,
          reason: 'Last symptom card bottom (${lastSymptomRect.bottom}) should scroll above the top edge of the action panel (${actionPanelRect.top})');
    });

    testWidgets('6. Single symptom warning dialog appears when only 1 symptom is selected', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            knowledgeBaseLoader: () async => createMockKnowledgeBase(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Select 1 symptom
      await tester.tap(find.text('Bercak coklat belah ketupat pada daun'));
      await tester.pumpAndSettle();

      // Tap Proses Diagnosa
      await tester.tap(find.text('Proses Diagnosa'));
      await tester.pumpAndSettle();

      // Warning dialog should appear
      expect(find.text('Gejala Masih Sedikit'), findsOneWidget);
      expect(find.text('Diagnosis akan lebih akurat jika Anda memilih lebih dari satu gejala yang sesuai dengan kondisi tanaman padi.'), findsOneWidget);
      expect(find.text('Pilih Gejala Lagi'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);

      // Dismiss with 'Pilih Gejala Lagi'
      await tester.tap(find.text('Pilih Gejala Lagi'));
      await tester.pumpAndSettle();

      // Dialog is dismissed and screen is still active
      expect(find.text('Gejala Masih Sedikit'), findsNothing);
      expect(find.text('1 Dipilih'), findsOneWidget);
    });

    testWidgets('7. CF Engine diagnosis calculation returns identical result to mathematical expectation', (tester) async {
      // Direct CFEngine verification using identical formula
      final mockKb = createMockKnowledgeBase();
      final engine = CFEngine();

      // Test case: G01 (0.8) and G02 (0.8) for Blas (P01)
      // Rule 1: P01 + G01 -> cfPakar = 0.8. CF1 = 0.8 * 0.8 = 0.64
      // Rule 2: P01 + G02 -> cfPakar = 0.9. CF2 = 0.8 * 0.9 = 0.72
      // Combined: CF_combine = 0.64 + 0.72 * (1 - 0.64) = 0.64 + 0.72 * 0.36 = 0.64 + 0.2592 = 0.8992 (89.92%)
      final Map<String, double> userSymptoms = {
        'G01': 0.8,
        'G02': 0.8,
      };

      final result = engine.calculateWithKnowledgeBase(
        userSymptoms: userSymptoms,
        diseases: mockKb.diseases,
        rules: mockKb.rules,
      );

      expect(result, isNotNull);
      expect(result!.diseaseName, equals('Blas (Pyricularia oryzae)'));
      expect(result.certaintyFactor, closeTo(0.8992, 0.001));
    });

    testWidgets('8. Analysis loading modal renders all visual components without overflow on 360x640', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            knowledgeBaseLoader: () async {
              await Future.delayed(const Duration(milliseconds: 150));
              return createMockKnowledgeBase();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Select 2 symptoms to skip single-symptom warning
      await tester.tap(find.text('Bercak coklat belah ketupat pada daun'));
      await tester.pumpAndSettle();
      final g02Finder = find.text('Tangkai malai membusuk dan berwarna coklat kehitaman');
      await tester.scrollUntilVisible(g02Finder, 150, scrollable: find.byType(Scrollable).first);
      await tester.tap(g02Finder);
      await tester.pumpAndSettle();

      // Tap Proses Diagnosa
      await tester.tap(find.text('Proses Diagnosa'));
      await tester.pump(const Duration(milliseconds: 200));

      // Verify modal components appear
      expect(find.text('Menganalisis Gejala'), findsOneWidget);
      expect(
        find.text('Sistem sedang menghitung tingkat keyakinan menggunakan metode Certainty Factor.'),
        findsOneWidget,
      );
      expect(find.text('Membaca\ngejala'), findsOneWidget);
      expect(find.text('Menghitung\nCF'), findsOneWidget);
      expect(find.text('Menentukan\nhasil'), findsOneWidget);

      // Verify modal does not overflow on 360x640
      expect(tester.takeException(), isNull);

      // Pump through the remaining stages until ResultScreen is pushed
      await tester.pumpAndSettle(const Duration(milliseconds: 2000));

      // Verify modal closed and ResultScreen rendered
      expect(find.text('Menganalisis Gejala'), findsNothing);
      expect(find.text('Hasil Diagnosa'), findsOneWidget);
    });

    testWidgets('9. Analysis loading modal on 412x915 tall screen and step transition progression', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            initialSymptoms: [
              Symptom(
                id: 'G01',
                title: 'Gejala G01',
                description: 'Bercak coklat belah ketupat pada daun',
                isSelected: true,
                confidence: 0.8,
              ),
              Symptom(
                id: 'G02',
                title: 'Gejala G02',
                description: 'Tangkai malai membusuk dan berwarna coklat kehitaman',
                isSelected: true,
                confidence: 0.8,
              ),
            ],
            knowledgeBaseLoader: () async {
              await Future.delayed(const Duration(milliseconds: 100));
              return createMockKnowledgeBase();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Proses Diagnosa
      await tester.tap(find.text('Proses Diagnosa'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Menganalisis Gejala'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Settle until ResultScreen
      await tester.pumpAndSettle(const Duration(milliseconds: 2000));
      expect(find.text('Menganalisis Gejala'), findsNothing);
      expect(find.text('Hasil Diagnosa'), findsOneWidget);
    });

    testWidgets('10. Error in loading knowledge base closes dialog safely without getting stuck', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: DiagnosaScreen(
            isTab: false,
            initialSymptoms: [
              Symptom(
                id: 'G01',
                title: 'Gejala G01',
                description: 'Bercak coklat',
                isSelected: true,
                confidence: 0.8,
              ),
              Symptom(
                id: 'G02',
                title: 'Gejala G02',
                description: 'Tangkai malai membusuk',
                isSelected: true,
                confidence: 0.8,
              ),
            ],
            // Simulated loader failure
            knowledgeBaseLoader: () async {
              await Future.delayed(const Duration(milliseconds: 100));
              throw Exception('Network timeout test');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Proses Diagnosa
      await tester.tap(find.text('Proses Diagnosa'));
      await tester.pump(const Duration(milliseconds: 50));

      // Verify modal briefly opened
      expect(find.text('Menganalisis Gejala'), findsOneWidget);

      // Wait for error handling
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Verify modal is closed safely and error SnackBar appears
      expect(find.text('Menganalisis Gejala'), findsNothing);
      expect(
        find.text('Gagal memuat basis pengetahuan. Periksa koneksi dan coba lagi.'),
        findsOneWidget,
      );
    });
  });
}
