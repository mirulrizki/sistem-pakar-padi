import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/models/models.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/screens/history_screen.dart';
import 'package:app_pakar_padi/screens/history_detail_screen.dart';

class MockHistoryService extends ChangeNotifier implements HistoryService {
  final List<DiagnosisHistory> _mockList = [];

  @override
  List<DiagnosisHistory> get history => List.unmodifiable(_mockList.reversed);

  @override
  void addHistory(DiagnosisHistory item) {
    _mockList.add(item);
    notifyListeners();
  }

  void setHistoryDirect(List<DiagnosisHistory> items) {
    _mockList.clear();
    // items given in oldest to newest, so history returns newest to oldest
    _mockList.addAll(items);
    notifyListeners();
  }

  @override
  Future<void> fetchHistoryFromFirestore() async {}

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
  required String diseaseName,
  required double certaintyFactor,
  String? diseaseImageAsset,
  String? diseaseImageUrl,
}) {
  return DiagnosisResult(
    diseaseName: diseaseName,
    certaintyFactor: certaintyFactor,
    description: 'Deskripsi penyakit $diseaseName.',
    solutions: ['Solusi untuk $diseaseName.'],
    diseaseImageAsset: diseaseImageAsset,
    diseaseImageUrl: diseaseImageUrl,
  );
}

Widget createTestableWidget({
  required Widget child,
  Size surfaceSize = const Size(390, 844),
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: surfaceSize,
      padding: const EdgeInsets.only(top: 44, bottom: 34),
    ),
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockHistoryService mockService;

  setUp(() {
    mockService = MockHistoryService();
  });

  group('HistoryScreen Redesign - Comprehensive Verification', () {
    testWidgets(
        'renders dynamic disease name, date/time, Manual badge, and dynamic CF without "Probabilitas"',
        (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-01',
        date: DateTime(2026, 8, 12, 18, 29),
        result: createSampleResult(
          diseaseName: 'Hawar Daun Bakteri (Xanthomonas)',
          certaintyFactor: 0.81,
        ),
        diagnosisMethod: 'Manual',
      );
      mockService.addHistory(historyItem);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Riwayat Diagnosa'), findsOneWidget);
      expect(find.text('Sistem Pakar Tanaman Padi'), findsOneWidget);

      // Verify Section Title
      expect(find.text('Hasil Diagnosa'), findsOneWidget);
      expect(
        find.text('Lacak kesehatan tanaman padi Anda dari waktu ke waktu.'),
        findsOneWidget,
      );

      // Verify Card Data
      expect(find.text('Hawar Daun Bakteri (Xanthomonas)'), findsOneWidget);
      expect(find.text('12 Agustus 2026 • 18:29'), findsOneWidget);
      expect(find.text('Manual'), findsOneWidget);
      expect(find.text('81%'), findsOneWidget);
      expect(find.text('Tingkat Keyakinan'), findsOneWidget);

      // CRITICAL NEGATIVE ASSERTION: No "Probabilitas" wording anywhere
      expect(find.textContaining('Probabilitas'), findsNothing);

      // Verify "Lihat Detail" affordance is present
      expect(find.text('Lihat Detail'), findsOneWidget);
    });

    testWidgets('renders Chatbot badge correctly', (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-02',
        date: DateTime(2026, 8, 12, 12, 7),
        result: createSampleResult(
          diseaseName: 'Tungro Padi',
          certaintyFactor: 0.83,
        ),
        diagnosisMethod: 'Chatbot',
      );
      mockService.addHistory(historyItem);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tungro Padi'), findsOneWidget);
      expect(find.text('Chatbot'), findsOneWidget);
      expect(find.text('83%'), findsOneWidget);
      expect(find.textContaining('Probabilitas'), findsNothing);
    });

    testWidgets(
        'verifies newest record appears on top (ordering verification)',
        (tester) async {
      // Add Record B first (older: 12:07)
      final recordB = DiagnosisHistory(
        id: 'record-b',
        date: DateTime(2026, 8, 12, 12, 7),
        result: createSampleResult(
          diseaseName: 'Record B (Tungro Padi)',
          certaintyFactor: 0.83,
        ),
        diagnosisMethod: 'Chatbot',
      );

      // Add Record A second (newer: 18:29)
      final recordA = DiagnosisHistory(
        id: 'record-a',
        date: DateTime(2026, 8, 12, 18, 29),
        result: createSampleResult(
          diseaseName: 'Record A (Hawar Daun Bakteri)',
          certaintyFactor: 0.81,
        ),
        diagnosisMethod: 'Manual',
      );

      // In HistoryService, adding recordB then recordA means _history has [recordB, recordA].
      // _history.reversed puts recordA first!
      mockService.addHistory(recordB);
      mockService.addHistory(recordA);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      final recordAFinder = find.text('Record A (Hawar Daun Bakteri)');
      final recordBFinder = find.text('Record B (Tungro Padi)');

      expect(recordAFinder, findsOneWidget);
      expect(recordBFinder, findsOneWidget);

      final recordATop = tester.getTopLeft(recordAFinder).dy;
      final recordBTop = tester.getTopLeft(recordBFinder).dy;

      // Record A (18:29) MUST be rendered above Record B (12:07)
      expect(recordATop, lessThan(recordBTop));
    });

    testWidgets(
        'entire card tap navigates to HistoryDetailScreen cleanly without duplicate events',
        (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-nav-test',
        date: DateTime(2026, 8, 12, 18, 29),
        result: createSampleResult(
          diseaseName: 'Hawar Daun Bakteri (Xanthomonas)',
          certaintyFactor: 0.81,
        ),
        diagnosisMethod: 'Manual',
      );
      mockService.addHistory(historyItem);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on the card title
      await tester.tap(find.text('Hawar Daun Bakteri (Xanthomonas)'));
      await tester.pumpAndSettle();

      // Verifies destination is HistoryDetailScreen
      expect(find.byType(HistoryDetailScreen), findsOneWidget);
      expect(find.text('Detail Riwayat'), findsOneWidget);
    });

    testWidgets('tapping "Lihat Detail" text navigates to HistoryDetailScreen',
        (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-cta-test',
        date: DateTime(2026, 8, 12, 18, 29),
        result: createSampleResult(
          diseaseName: 'Bercak Coklat',
          certaintyFactor: 0.65,
        ),
        diagnosisMethod: 'Manual',
      );
      mockService.addHistory(historyItem);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lihat Detail'));
      await tester.pumpAndSettle();

      expect(find.byType(HistoryDetailScreen), findsOneWidget);
    });

    testWidgets(
        'renders snapshot image asset when present and generic fallback when empty',
        (tester) async {
      final withAsset = DiagnosisHistory(
        id: 'item-asset',
        date: DateTime(2026, 8, 12, 18, 29),
        result: createSampleResult(
          diseaseName: 'Disease With Asset',
          certaintyFactor: 0.90,
          diseaseImageAsset: 'assets/disease_reference_images/P01_blas.jpg',
        ),
        diagnosisMethod: 'Manual',
      );

      final withoutAsset = DiagnosisHistory(
        id: 'item-no-asset',
        date: DateTime(2026, 8, 12, 12, 0),
        result: createSampleResult(
          diseaseName: 'Disease Without Asset',
          certaintyFactor: 0.70,
        ),
        diagnosisMethod: 'Manual',
      );

      mockService.addHistory(withoutAsset);
      mockService.addHistory(withAsset);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Disease With Asset'), findsOneWidget);
      expect(find.text('Disease Without Asset'), findsOneWidget);
      // Both rendered without error
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'empty state renders exact existing copy and has NO invented CTA buttons',
        (tester) async {
      mockService.clearLocalHistory();

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Diagnosa'), findsOneWidget);
      expect(find.text('Belum ada riwayat diagnosa'), findsOneWidget);
      expect(
        find.text('Lacak kesehatan tanaman padi Anda dari waktu ke waktu.'),
        findsAtLeastNWidgets(1),
      );
      expect(find.byIcon(Icons.history_edu), findsOneWidget);

      // CRITICAL NEGATIVE ASSERTION: No invented CTA button ("Diagnosa Sekarang" or similar)
      expect(find.text('Diagnosa Sekarang'), findsNothing);
      expect(find.text('Mulai Diagnosa'), findsNothing);
    });

    testWidgets('respects reduced motion / disableAnimations without throwing',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(() {
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      });

      final item = DiagnosisHistory(
        id: 'motion-item',
        date: DateTime.now(),
        result: createSampleResult(
          diseaseName: 'Motion Check',
          certaintyFactor: 0.88,
        ),
        diagnosisMethod: 'Manual',
      );
      mockService.addHistory(item);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: mockService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Motion Check'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping user avatar triggers onNavigate(3)', (tester) async {
      int? navigatedIndex;

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(
            historyService: mockService,
            onNavigate: (index) => navigatedIndex = index,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on avatar image in header
      final avatarFinder = find.byType(GestureDetector).first;
      await tester.tap(avatarFinder);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 3);
    });

    for (final size in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(412, 915),
    ]) {
      testWidgets('renders cleanly on ${size.width}x${size.height} without overflow',
          (tester) async {
        final item = DiagnosisHistory(
          id: 'size-test-${size.width}',
          date: DateTime.now(),
          result: createSampleResult(
            diseaseName:
                'Hawar Daun Bakteri dan Busuk Batang Tanaman Padi Sawah Irigasi',
            certaintyFactor: 0.815,
          ),
          diagnosisMethod: 'Manual',
        );
        mockService.addHistory(item);

        await tester.pumpWidget(
          createTestableWidget(
            surfaceSize: size,
            child: HistoryScreen(historyService: mockService),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });

      testWidgets(
          'footer caption and "Lihat Detail" CTA do not overlap on ${size.width}x${size.height}',
          (tester) async {
        final item = DiagnosisHistory(
          id: 'footer-overlap-test-${size.width}',
          date: DateTime(2026, 8, 12, 18, 29),
          result: createSampleResult(
            diseaseName: 'Hawar Daun Bakteri (Xanthomonas)',
            certaintyFactor: 0.81,
          ),
          diagnosisMethod: 'Manual',
        );
        mockService.clearLocalHistory();
        mockService.addHistory(item);

        await tester.pumpWidget(
          createTestableWidget(
            surfaceSize: size,
            child: HistoryScreen(historyService: mockService),
          ),
        );
        await tester.pumpAndSettle();

        final captionFinder = find.text('Deteksi penyakit pada tanaman padi');
        final ctaFinder = find.text('Lihat Detail');
        final arrowFinder = find.byIcon(Icons.arrow_forward_rounded);

        expect(captionFinder, findsOneWidget);
        expect(ctaFinder, findsOneWidget);
        expect(arrowFinder, findsOneWidget);

        final captionRight = tester.getTopRight(captionFinder).dx;
        final ctaLeft = tester.getTopLeft(ctaFinder).dx;
        final ctaRight = tester.getTopRight(ctaFinder).dx;
        final arrowLeft = tester.getTopLeft(arrowFinder).dx;

        // Caption right must NOT exceed CTA left (strictly no overlap)
        expect(captionRight, lessThanOrEqualTo(ctaLeft));
        // CTA right must NOT exceed Arrow left (strictly no overlap)
        expect(ctaRight, lessThanOrEqualTo(arrowLeft));
        // No exceptions or overflow
        expect(tester.takeException(), isNull);
      });
    }
  });
}
