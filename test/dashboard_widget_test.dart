import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/screens/home_screen.dart';
import 'package:app_pakar_padi/screens/main_navigation_screen.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/models/models.dart';

void main() {
  setUp(() {
    HistoryService().clearLocalHistory();
  });

  group('HomeScreen & MainNavigationScreen Comprehensive Tests', () {
    testWidgets('1. HomeScreen renders core components without overflow on 360x640', (tester) async {
      // Set small screen resolution
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 950)); // let entry animation finish

      // Verify Header
      expect(find.text('Sistem Pakar Padi'), findsOneWidget);
      expect(find.text('Cerdas, Akurat, dan Berkelanjutan'), findsOneWidget);

      // Verify Hero Banner
      expect(find.text('SELAMAT DATANG'), findsOneWidget);
      expect(find.text('Rawat Padi\nLebih Cerdas'), findsOneWidget);
      expect(find.text('Mulai Diagnosis'), findsOneWidget);

      // Verify Fitur Utama
      expect(find.text('Fitur Utama'), findsOneWidget);
      expect(find.text('Diagnosa'), findsOneWidget);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.text('Peringatan'), findsOneWidget);
      expect(find.text('Tips & Edukasi'), findsOneWidget);

      // Verify Status Diagnosis Terakhir
      expect(find.text('Status Diagnosis Terakhir'), findsOneWidget);

      // Verify Waspada Musim Ini
      expect(find.text('Waspada Musim Ini'), findsOneWidget);
      expect(find.text('Wereng Batang Cokelat'), findsOneWidget);
      expect(find.text('Tips Pengairan'), findsOneWidget);

      // Verify Safe copy without unsubstantiated claims
      expect(find.textContaining('Peningkatan kasus 15%'), findsNothing);
      expect(find.text('Waspadai serangan wereng pada tanaman padi'), findsOneWidget);

      // Verify Informasi Area Pertanian
      expect(find.text('INFORMASI AREA PERTANIAN'), findsOneWidget);
      expect(find.text('Desa Rancapaku,\nKab. Tasikmalaya'), findsOneWidget);
    });

    testWidgets('2. HomeScreen scrolls smoothly to the bottom', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // Drag to scroll down
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();

      // Check that bottom card is visible after scrolling
      expect(find.text('INFORMASI AREA PERTANIAN'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
    });

    testWidgets('3. Latest Diagnosis displays dynamically when data is present', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Add a test diagnosis history
      final testResult = DiagnosisResult(
        diseaseName: 'Penyakit Blas',
        localName: 'Pyricularia oryzae',
        certaintyFactor: 0.88,
        description: 'Bercak belah ketupat pada daun.',
        solutions: ['Gunakan fungisida'],
      );
      final testHistory = DiagnosisHistory(
        id: 'test_hist_01',
        date: DateTime.now(),
        result: testResult,
        diagnosisMethod: 'Manual',
      );
      HistoryService().addHistory(testHistory);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // Verify dynamic disease name with scientific name in parentheses
      expect(find.text('Penyakit Blas (Pyricularia oryzae)'), findsOneWidget);
      // Verify percentage
      expect(find.text('88%'), findsOneWidget);
      // Verify status label
      expect(find.text('Terdeteksi'), findsOneWidget);
    });

    testWidgets('4. HomeScreen onNavigate callbacks integrate with tabs', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      int navigatedTab = -1;

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (index) {
            navigatedTab = index;
          }),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // 1. Tap Top Header User Avatar (should navigate to Profile, index 3)
      await tester.tap(find.text('Petani Padi'));
      await tester.pumpAndSettle();
      expect(navigatedTab, 3);

      // 2. Tap Riwayat Feature Card (should navigate to Riwayat, index 2)
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(navigatedTab, 2);
    });

    testWidgets('5. Hero Banner "Mulai Diagnosis" opens bottom sheet', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // Tap "Mulai Diagnosis"
      await tester.tap(find.text('Mulai Diagnosis'));
      await tester.pumpAndSettle();

      // Verify bottom sheet options appear
      expect(find.text('Pilih Metode Diagnosa'), findsOneWidget);
      expect(find.text('Diagnosa Manual'), findsOneWidget);
      expect(find.text('Chatbot Diagnosa'), findsOneWidget);
    });

    testWidgets('6. Waspada card opens detail bottom sheet', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // Scroll until Wereng Batang Cokelat is visible
      await tester.ensureVisible(find.text('Wereng Batang Cokelat'));
      await tester.pumpAndSettle();

      // Tap on Wereng Batang Cokelat card
      await tester.tap(find.text('Wereng Batang Cokelat'));
      await tester.pumpAndSettle();

      // Verify modal content
      expect(find.text('PERINGATAN HAMA'), findsOneWidget);
      expect(find.text('Saran Tindakan'), findsOneWidget);
      expect(find.text('Mengerti'), findsOneWidget);

      // Tap Mengerti to dismiss
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();

      expect(find.text('PERINGATAN HAMA'), findsNothing);
    });

    testWidgets('7. HomeScreen renders without overflow on 412x915 (tall modern Android)', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      expect(find.text('Sistem Pakar Padi'), findsOneWidget);
      expect(find.text('SELAMAT DATANG'), findsOneWidget);
      expect(find.text('Fitur Utama'), findsOneWidget);
      expect(find.text('Status Diagnosis Terakhir'), findsOneWidget);
      expect(find.text('Waspada Musim Ini'), findsOneWidget);
      expect(find.text('INFORMASI AREA PERTANIAN'), findsOneWidget);
    });

    testWidgets('8. Area Info card opens detail bottom sheet', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(onNavigate: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 950));

      // Scroll to bottom
      await tester.ensureVisible(find.text('INFORMASI AREA PERTANIAN'));
      await tester.pumpAndSettle();

      // Tap card
      await tester.tap(find.text('INFORMASI AREA PERTANIAN'));
      await tester.pumpAndSettle();

      // Verify bottom sheet appears
      expect(find.text('INFORMASI PENDUKUNG'), findsOneWidget);
      expect(find.text('Informasi Area Pertanian'), findsOneWidget);
      expect(find.text('Fokus Pemantauan'), findsOneWidget);

      // Tap Mengerti to dismiss
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();

      expect(find.text('INFORMASI PENDUKUNG'), findsNothing);
    });
  });
}
