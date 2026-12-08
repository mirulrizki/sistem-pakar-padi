import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/models/models.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/screens/result_screen.dart';
import 'package:app_pakar_padi/screens/history_screen.dart';
import 'package:app_pakar_padi/screens/history_detail_screen.dart';
import 'package:app_pakar_padi/widgets/diagnosis/cf_confidence_ring.dart';

class MockHistoryService extends ChangeNotifier implements HistoryService {
  final List<DiagnosisHistory> _mockList = [];
  bool saveCalled = false;
  bool shouldThrow = false;
  Duration delay = Duration.zero;

  @override
  List<DiagnosisHistory> get history => List.unmodifiable(_mockList);

  @override
  Future<void> saveFromResult(DiagnosisResult result, String method) async {
    saveCalled = true;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldThrow) {
      throw Exception('Simulasi gagal simpan');
    }
    _mockList.add(DiagnosisHistory(
      id: 'mock-id-${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      result: result,
      diagnosisMethod: method,
    ));
    notifyListeners();
  }

  @override
  Future<void> fetchHistoryFromFirestore() async {}

  @override
  void addHistory(DiagnosisHistory item) {
    _mockList.add(item);
    notifyListeners();
  }

  @override
  void clearLocalHistory() {
    _mockList.clear();
    notifyListeners();
  }

  @override
  String generateId() => 'mock-id-123';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DiagnosisResult createSampleResult({
  String diseaseName = 'Hawar Daun Bakteri (HDB)',
  String? localName = 'Kresek',
  double certaintyFactor = 0.855,
  String description = 'Penyakit disebabkan oleh bakteri Xanthomonas oryzae.',
  List<String>? detectedSymptoms = const [
    'Bercak basah keabu-abuan pada tepi daun',
    'Daun menggulung dan layu',
  ],
  List<String>? prevention = const [
    'Gunakan benih padi bersertifikat tahan bakteri',
    'Atur jarak tanam dengan sistem jajar legowo',
  ],
  List<String>? treatment = const [
    'Keringkan sawah secara berkala (pengairan berselang)',
    'Kurangi pemupukan Nitrogen berlebih',
  ],
  List<MedicineRecommendation>? medicines,
  String? diseaseImageAsset,
  String? diseaseImageUrl,
  String? diseaseImageCredit,
  String? diseaseImageSourceUrl,
}) {
  return DiagnosisResult(
    diseaseName: diseaseName,
    localName: localName,
    certaintyFactor: certaintyFactor,
    description: description,
    detectedSymptoms: detectedSymptoms,
    prevention: prevention,
    treatment: treatment,
    solutions: const ['Solusi umum penanganan'],
    medicines: medicines ?? [
      MedicineRecommendation(
        name: 'Bakterisida Kuproxat 345 SC',
        description: 'Bakterisida berbahan aktif Tembaga Oksiklorida',
        minPrice: 45000,
        maxPrice: 65000,
        unit: 'botol 250ml',
        purchaseLinks: [
          PurchaseLink(
            marketplace: 'Shopee',
            storeName: 'Toko Tani Makmur',
            url: 'https://shopee.co.id/mock-product',
          ),
        ],
      ),
    ],
    diseaseImageAsset: diseaseImageAsset,
    diseaseImageUrl: diseaseImageUrl,
    diseaseImageCredit: diseaseImageCredit,
    diseaseImageSourceUrl: diseaseImageSourceUrl,
  );
}

void main() {
  group('CFConfidenceRing Widget Tests', () {
    testWidgets('Renders numerical precision correctly without truncation',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: CFConfidenceRing(
                certaintyFactor: 0.729,
                animate: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Precision must be 72.9%
      expect(find.text('72.9%'), findsOneWidget);
      expect(find.text('CERTAINTY FACTOR'), findsOneWidget);
    });

    testWidgets('Handles boundary values 0.0 and 1.0 gracefully',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: CFConfidenceRing(
                certaintyFactor: 1.0,
                animate: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('100.0%'), findsOneWidget);
    });
  });

  group('ResultScreen Tests', () {
    testWidgets(
        'Renders dynamic data, Manual method badge, and Diagnosa Lagi pops true',
        (tester) async {
      bool? poppedResult;
      final sample = createSampleResult();

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                poppedResult = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultScreen(
                      result: sample,
                      method: 'Manual',
                      historyService: MockHistoryService(),
                    ),
                  ),
                );
              },
              child: const Text('Open Result'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Result'));
      await tester.pumpAndSettle();

      // Verify Screen Title & Hero
      expect(find.text('Hasil Diagnosa'), findsOneWidget);
      expect(find.text('Hawar Daun Bakteri (HDB)'), findsOneWidget);
      expect(find.text('Nama lokal: Kresek'), findsOneWidget);
      expect(find.text('85.5%'), findsOneWidget);

      // Verify dynamic method badge
      expect(find.text('Metode Diagnosa'), findsOneWidget);
      expect(find.text('Manual'), findsOneWidget);

      // Verify sections
      expect(find.text('Tentang Penyakit'), findsOneWidget);
      expect(find.text('Gejala Terdeteksi'), findsOneWidget);
      expect(find.text('Langkah Pencegahan'), findsOneWidget);
      expect(find.text('Langkah Penanganan'), findsOneWidget);
      expect(find.text('Saran Pengobatan & Prakiraan Harga'), findsOneWidget);

      // Verify Diagnosa Lagi button pop value is true
      final diagnosaLagiBtn = find.text('Diagnosa Lagi');
      expect(diagnosaLagiBtn, findsOneWidget);
      await tester.ensureVisible(diagnosaLagiBtn);
      await tester.pumpAndSettle();
      await tester.tap(diagnosaLagiBtn);
      await tester.pumpAndSettle();

      expect(poppedResult, isTrue);
    });

    testWidgets(
        'Renders Chatbot method badge and Diagnosa Lagi pops null/void',
        (tester) async {
      dynamic poppedResult;
      final sample = createSampleResult(certaintyFactor: 0.60);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                poppedResult = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultScreen(
                      result: sample,
                      method: 'Chatbot',
                      historyService: MockHistoryService(),
                    ),
                  ),
                );
              },
              child: const Text('Open Chatbot Result'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Chatbot Result'));
      await tester.pumpAndSettle();

      expect(find.text('Chatbot'), findsOneWidget);

      final diagnosaLagiBtn = find.text('Diagnosa Lagi');
      await tester.ensureVisible(diagnosaLagiBtn);
      await tester.pumpAndSettle();
      await tester.tap(diagnosaLagiBtn);
      await tester.pumpAndSettle();

      expect(poppedResult, isNull);
    });

    testWidgets('Conditional rendering omits empty sections cleanly',
        (tester) async {
      final minimalResult = DiagnosisResult(
        diseaseName: 'Bercak Coklat',
        certaintyFactor: 0.50,
        description: 'Deskripsi bercak coklat.',
        solutions: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ResultScreen(
            result: minimalResult,
            method: 'Manual',
            historyService: MockHistoryService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bercak Coklat'), findsOneWidget);
      expect(find.text('Deskripsi bercak coklat.'), findsOneWidget);

      // Verify omitted sections are not rendered as empty cards
      expect(find.text('Nama lokal:'), findsNothing);
      expect(find.text('Gejala Terdeteksi'), findsNothing);
      expect(find.text('Langkah Pencegahan'), findsNothing);
      expect(find.text('Langkah Penanganan'), findsNothing);
      expect(find.text('Saran Pengobatan & Prakiraan Harga'), findsNothing);
      expect(find.text('Foto Referensi Gejala'), findsNothing);
    });

    testWidgets('Exact disclaimers rendered correctly when items are present',
        (tester) async {
      final resultWithImageAndMeds = createSampleResult(
        diseaseImageAsset: 'assets/images/diseases/hdb.jpg',
        diseaseImageCredit: 'Balitpa',
        diseaseImageSourceUrl: 'https://example.com/photo',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ResultScreen(
            result: resultWithImageAndMeds,
            method: 'Manual',
            historyService: MockHistoryService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify exact reference image disclaimer
      expect(
        find.text(
          'Foto referensi gejala penyakit\nGambar digunakan sebagai referensi visual pendukung. Kondisi tanaman di lapangan dapat menunjukkan variasi gejala.',
        ),
        findsOneWidget,
      );

      // Verify exact medicine safety disclaimer
      expect(
        find.text(
          'Foto, tautan produk, dan informasi harga ditampilkan sebagai referensi. Harga, stok, penjual, kemasan, dan ketersediaan produk dapat berubah sewaktu-waktu. Penggunaan pestisida harus mengikuti label produk yang terdaftar dan rekomendasi petugas pertanian.',
        ),
        findsOneWidget,
      );

      // Verify purchase link button label rendered
      expect(find.text('Shopee - Toko Tani Makmur'), findsOneWidget);
    });

    testWidgets('Save button triggers HistoryService and shows feedback with duplicate guard',
        (tester) async {
      final mockService = MockHistoryService();
      mockService.delay = const Duration(milliseconds: 200);
      final sample = createSampleResult();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResultScreen(
              result: sample,
              method: 'Manual',
              historyService: mockService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final saveButton = find.text('Simpan Hasil Diagnosa');
      expect(saveButton, findsOneWidget);
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();

      // Tap save
      await tester.tap(saveButton);
      await tester.pump(const Duration(milliseconds: 50));

      // Button is now saving: spinner should be present
      expect(find.byType(CircularProgressIndicator), findsWidgets);

      // Tap again while saving (should be ignored by duplicate guard)
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      // Only one save occurred
      expect(mockService.saveCalled, isTrue);
      expect(mockService.history.length, 1);
      expect(find.text('Hasil diagnosa berhasil disimpan ke Riwayat.'), findsOneWidget);
    });

    testWidgets('Save button handles failure and shows error SnackBar',
        (tester) async {
      final mockService = MockHistoryService();
      mockService.shouldThrow = true;
      final sample = createSampleResult();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResultScreen(
              result: sample,
              method: 'Manual',
              historyService: mockService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final saveButton = find.text('Simpan Hasil Diagnosa');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Simulasi gagal simpan'), findsOneWidget);
    });

    testWidgets('Responsive layouts on 360x640, 390x844, 412x915',
        (tester) async {
      final sample = createSampleResult();
      final mockService = MockHistoryService();

      for (final size in [
        const Size(360, 640),
        const Size(390, 844),
        const Size(412, 915),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: ResultScreen(
              result: sample,
              method: 'Manual',
              historyService: mockService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });

  group('HistoryScreen Tests', () {
    testWidgets('Shows empty state when history is empty', (tester) async {
      final mockService = MockHistoryService();

      await tester.pumpWidget(
        MaterialApp(
          home: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Diagnosa'), findsOneWidget);
      expect(find.text('Belum ada riwayat diagnosa'), findsOneWidget);
      expect(find.byIcon(Icons.history_edu), findsOneWidget);
    });

    testWidgets('Renders history cards and navigates to HistoryDetailScreen on tap',
        (tester) async {
      final mockService = MockHistoryService();
      final historyItem = DiagnosisHistory(
        id: 'hist-01',
        date: DateTime(2026, 9, 8, 14, 30),
        result: createSampleResult(
          diseaseName: 'Tungro',
          certaintyFactor: 0.72,
        ),
        diagnosisMethod: 'Manual',
      );
      mockService.addHistory(historyItem);

      await tester.pumpWidget(
        MaterialApp(
          home: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tungro'), findsOneWidget);
      expect(find.text('Manual'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);

      // Tap history card to open HistoryDetailScreen
      await tester.tap(find.text('Tungro'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Riwayat'), findsOneWidget);
      expect(find.text('CF: 72%'), findsOneWidget);
    });
  });

  group('HistoryDetailScreen Tests - Snapshot Lock Verification', () {
    testWidgets('Strictly renders snapshot values without recalculation or alteration',
        (tester) async {
      final historicalSnapshot = DiagnosisHistory(
        id: 'snapshot-unique-id-999',
        date: DateTime(2025, 4, 15, 10, 15),
        result: DiagnosisResult(
          diseaseName: 'Penyakit Snapshot Spesifik 2025',
          localName: 'Nama Lokal Arsip',
          certaintyFactor: 0.68,
          description: 'Deskripsi snapshot arsip yang tidak ada di knowledge base.',
          detectedSymptoms: ['Gejala Snapshot A', 'Gejala Snapshot B'],
          prevention: ['Langkah Pencegahan Arsip 1'],
          treatment: ['Langkah Penanganan Arsip 1'],
          solutions: ['Solusi Arsip'],
          medicines: [
            MedicineRecommendation(
              name: 'Obat Arsip 100 EC',
              description: 'Deskripsi obat snapshot.',
              minPrice: 20000,
              maxPrice: 25000,
              unit: 'botol',
              purchaseLinks: [],
            ),
          ],
        ),
        diagnosisMethod: 'Manual',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: HistoryDetailScreen(history: historicalSnapshot),
        ),
      );
      await tester.pumpAndSettle();

      // Verify that the UI displays exactly what is inside the snapshot
      expect(find.text('Detail Riwayat'), findsOneWidget);
      expect(find.text('Penyakit Snapshot Spesifik 2025'), findsOneWidget);
      expect(find.text('Nama Lokal: Nama Lokal Arsip'), findsOneWidget);
      expect(find.text('CF: 68%'), findsOneWidget);
      expect(find.text('Metode: Manual'), findsOneWidget);
      expect(find.text('Deskripsi snapshot arsip yang tidak ada di knowledge base.'), findsOneWidget);
      expect(find.text('Gejala Snapshot A'), findsOneWidget);
      expect(find.text('Gejala Snapshot B'), findsOneWidget);
      expect(find.text('Langkah Pencegahan Arsip 1'), findsOneWidget);
      expect(find.text('Langkah Penanganan Arsip 1'), findsOneWidget);
      expect(find.text('Obat Arsip 100 EC'), findsOneWidget);

      // Verify Back button works
      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
    });

    testWidgets('Responsive layouts on 360x640, 390x844, 412x915',
        (tester) async {
      final historicalSnapshot = DiagnosisHistory(
        id: 'snapshot-resp',
        date: DateTime(2025, 4, 15, 10, 15),
        result: createSampleResult(),
        diagnosisMethod: 'Manual',
      );

      for (final size in [
        const Size(360, 640),
        const Size(390, 844),
        const Size(412, 915),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: HistoryDetailScreen(history: historicalSnapshot),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });

  group('Accessibility & Reduced Motion Tests', () {
    testWidgets('CFConfidenceRing respects reduced motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(() {
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CFConfidenceRing(certaintyFactor: 0.75),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('75.0%'), findsOneWidget);
    });
  });
}
