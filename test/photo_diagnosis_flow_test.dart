import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_pakar_padi/models/models.dart';
import 'package:app_pakar_padi/models/vision_models.dart';
import 'package:app_pakar_padi/services/cf_engine.dart';
import 'package:app_pakar_padi/services/knowledge_service.dart';
import 'package:app_pakar_padi/services/symptom_service.dart' as ss;
import 'package:app_pakar_padi/services/vision_service.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/screens/photo_diagnosis_screen.dart';
import 'package:app_pakar_padi/screens/photo_symptom_confirmation_screen.dart';
import 'package:app_pakar_padi/screens/result_screen.dart';
import 'package:app_pakar_padi/screens/history_screen.dart';
import 'package:app_pakar_padi/screens/history_detail_screen.dart';
import 'package:app_pakar_padi/screens/home_screen.dart';

// Mock ImagePicker that can return null (cancel) or an image XFile
class FakeImagePicker extends Fake implements ImagePicker {
  final XFile? nextResult;
  bool pickCalled = false;

  FakeImagePicker({this.nextResult});

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    pickCalled = true;
    return nextResult;
  }
}

// Mock VisionService
class FakeVisionService extends Fake implements VisionService {
  final VisionDiagnosisResponse? nextResponse;
  final Exception? nextException;
  bool diagnoseCalled = false;
  String? passedMimeType;

  FakeVisionService({this.nextResponse, this.nextException});

  @override
  Future<VisionDiagnosisResponse> diagnoseImage({
    dynamic imageFile,
    Uint8List? imageBytes,
    String filename = 'plant_image.jpg',
    String? mimeType,
    required List<dynamic> symptoms,
    Duration? timeout,
  }) async {
    diagnoseCalled = true;
    passedMimeType = mimeType;
    if (nextException != null) {
      throw nextException!;
    }
    return nextResponse!;
  }
}

final kTransparentImage = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
  0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
  0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
  0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
  0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
  0x60, 0x82,
]);

void main() {
  final testDiseases = [
    Disease(
      id: 'P04',
      name: 'Bercak Coklat',
      localName: 'Bercak Coklat',
      description: 'Penyakit jamur bercak coklat pada daun padi.',
      prevention: ['Gunakan benih sehat'],
      treatment: ['Semprot fungisida'],
      medicines: [],
    ),
    Disease(
      id: 'P01',
      name: 'Blas',
      localName: 'Blas Daun',
      description: 'Penyakit blas pada daun.',
      prevention: ['Sanitasi lahan'],
      treatment: ['Aplikasi fungisida'],
      medicines: [],
    ),
  ];

  final testSymptoms = [
    ss.Symptom(id: 'G01', description: 'Bercak coklat di daun mirip belah ketupat.'),
    ss.Symptom(id: 'G04', description: 'Pinggiran daun menguning dan mengering.'),
    ss.Symptom(id: 'G09', description: 'Bercak coklat kecil bulat seperti biji wijen.'),
  ];

  final testRules = [
    Rule(diseaseId: 'P04', symptomId: 'G09', cfPakar: 0.8),
    Rule(diseaseId: 'P01', symptomId: 'G01', cfPakar: 0.8),
  ];

  KnowledgeBaseData mockKbLoader() {
    return KnowledgeBaseData(
      diseases: testDiseases,
      symptoms: testSymptoms,
      rules: testRules,
    );
  }

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  group('PhotoDiagnosisScreen Flow Widget Tests', () {
    testWidgets('1. Entry state renders hero, guidance cards, and action buttons', (tester) async {
      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Diagnosa dari Foto'), findsOneWidget);
      expect(find.text('Foto Gejala\nTanaman Padi'), findsOneWidget);
      expect(find.text('Buka Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
      expect(find.text('Ambil Jarak Dekat (Close-up)'), findsOneWidget);
      expect(find.text('Pencahayaan Cukup'), findsOneWidget);
    });

    testWidgets('2. Picker cancel stays gracefully on entry screen', (tester) async {
      final fakePicker = FakeImagePicker(nextResult: null);

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          imagePicker: fakePicker,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pilih dari Galeri'));
      await tester.tap(find.text('Pilih dari Galeri'));
      await tester.pumpAndSettle();

      expect(fakePicker.pickCalled, isTrue);
      // Still on entry screen
      expect(find.text('Buka Kamera'), findsOneWidget);
      expect(find.text('Analisis Foto'), findsNothing);
    });

    testWidgets('3. Picking an image shows preview state and does NOT auto-upload', (tester) async {
      final fakePicker = FakeImagePicker(
        nextResult: XFile.fromData(kTransparentImage, name: 'daun_padi.jpg'),
      );
      final fakeVision = FakeVisionService(
        nextResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Foto tajam',
          detectedSymptoms: [],
        ),
      );

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          imagePicker: fakePicker,
          visionService: fakeVision,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pilih dari Galeri'));
      await tester.tap(find.text('Pilih dari Galeri'));
      await tester.pumpAndSettle();

      // Entered preview screen
      expect(find.text('Tinjau Foto Tanaman'), findsOneWidget);
      expect(find.text('Ambil Ulang'), findsOneWidget);
      expect(find.text('Analisis Foto'), findsOneWidget);

      // Vision service NOT called yet!
      expect(fakeVision.diagnoseCalled, isFalse);
    });

    testWidgets('4. Invalid photo response (isPlantValid: false) renders invalid screen', (tester) async {
      final fakeVision = FakeVisionService(
        nextResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: false,
          qualityNote: 'Objek bukan daun padi atau gambar terlalu blur.',
          detectedSymptoms: [],
        ),
      );

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          initialImageBytes: kTransparentImage,
          visionService: fakeVision,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      // Tap Analisis Foto
      await tester.tap(find.text('Analisis Foto'));
      await tester.pump(); // Start loading
      await tester.pump(const Duration(milliseconds: 200));

      expect(fakeVision.diagnoseCalled, isTrue);

      await tester.pumpAndSettle();

      // Should render Screen E (Invalid Photo)
      expect(find.text('Foto Belum Dapat Dianalisis'), findsOneWidget);
      expect(find.text('Objek bukan daun padi atau gambar terlalu blur.'), findsOneWidget);
      expect(find.text('Ambil Foto Lagi'), findsOneWidget);
      expect(find.text('Gunakan Diagnosa Manual'), findsOneWidget);
    });

    testWidgets('5. Valid photo with zero symptoms renders zero-symptoms state', (tester) async {
      final fakeVision = FakeVisionService(
        nextResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Foto daun jelas.',
          detectedSymptoms: [],
        ),
      );

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          initialImageBytes: kTransparentImage,
          visionService: fakeVision,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Analisis Foto'));
      await tester.pump();
      await tester.pumpAndSettle();

      // Should render Screen E.2 (Zero Symptoms)
      expect(find.text('Gejala Visual Belum Terdeteksi'), findsOneWidget);
      expect(find.text('Tambahkan Gejala Manual'), findsOneWidget);
    });

    testWidgets('6. Successful detected symptoms navigates to PhotoSymptomConfirmationScreen', (tester) async {
      final fakeVision = FakeVisionService(
        nextResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Foto makro tajam.',
          detectedSymptoms: [
            VisionSymptomCandidate(code: 'G01', reason: 'Tampak bercak memanjang.'),
            VisionSymptomCandidate(code: 'G09', reason: 'Tampak bercak biji wijen.'),
          ],
        ),
      );

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          initialImageBytes: kTransparentImage,
          visionService: fakeVision,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Analisis Foto'));
      await tester.pump();
      await tester.pumpAndSettle();

      // Should be on Confirmation Screen
      expect(find.text('Gejala Terdeteksi'), findsOneWidget);
      expect(find.text('2 dipilih'), findsOneWidget);
      expect(find.text('G01'), findsOneWidget);
      expect(find.text('G09'), findsOneWidget);
      expect(find.text('Konfirmasi & Diagnosa'), findsOneWidget);
    });

    testWidgets('6b. Analysis error displays single inline error card in preview and NO redundant SnackBar', (tester) async {
      final fakeVision = FakeVisionService(
        nextException: const VisionValidationException(
          'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
          code: 'UNSUPPORTED_MEDIA_TYPE',
        ),
      );

      await tester.pumpWidget(createTestWidget(
        PhotoDiagnosisScreen(
          initialImageBytes: kTransparentImage,
          visionService: fakeVision,
          knowledgeBaseLoader: () async => mockKbLoader(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Analisis Foto'));
      await tester.pump();
      await tester.pumpAndSettle();

      // Returns to preview screen
      expect(find.text('Tinjau Foto Tanaman'), findsOneWidget);
      // Inline error card is displayed exactly once
      expect(find.text('Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.'), findsOneWidget);
      // Verify NO floating SnackBar is displayed (preventing duplicate error display)
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('PhotoSymptomConfirmationScreen Interactions & CF Execution', () {
    testWidgets('7. Candidates are checked by default with confidence 0.8, can uncheck & toggle', (tester) async {
      final confirmationScreen = PhotoSymptomConfirmationScreen(
        imageBytes: kTransparentImage,
        visionResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Daun padi sehat atau ada bercak.',
          detectedSymptoms: [
            VisionSymptomCandidate(code: 'G09', reason: 'Bercak bulat kecil'),
          ],
        ),
        knowledgeBase: mockKbLoader(),
      );

      await tester.pumpWidget(createTestWidget(confirmationScreen));
      await tester.pumpAndSettle();

      expect(find.text('1 dipilih'), findsOneWidget);
      expect(find.text('G09'), findsOneWidget);
      expect(find.text('Interpretasi Keyakinan Pengguna:'), findsOneWidget);

      // Tap on Sedikit Yakin (0.4)
      await tester.tap(find.text('Sedikit Yakin'));
      await tester.pumpAndSettle();

      // Uncheck symptom by tapping on card header
      await tester.tap(find.text('G09'));
      await tester.pumpAndSettle();

      expect(find.text('0 dipilih'), findsOneWidget);

      // Attempting to diagnose with 0 symptoms shows SnackBar
      await tester.tap(find.text('Konfirmasi & Diagnosa'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih minimal satu gejala terlebih dahulu.'), findsOneWidget);
    });

    testWidgets('8. User can add extra symptom via Add Symptom modal', (tester) async {
      final confirmationScreen = PhotoSymptomConfirmationScreen(
        imageBytes: kTransparentImage,
        visionResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Analisis visual.',
          detectedSymptoms: [
            VisionSymptomCandidate(code: 'G09', reason: 'Bercak bulat kecil'),
          ],
        ),
        knowledgeBase: mockKbLoader(),
      );

      await tester.pumpWidget(createTestWidget(confirmationScreen));
      await tester.pumpAndSettle();

      expect(find.text('1 dipilih'), findsOneWidget);

      // Tap Tambah Gejala Lain
      await tester.tap(find.text('Tambah Gejala Lain'));
      await tester.pumpAndSettle();

      expect(find.text('G01'), findsOneWidget);
      expect(find.text('G04'), findsOneWidget);

      // Tap G01 in modal
      await tester.tap(find.text('Bercak coklat di daun mirip belah ketupat.'));
      await tester.pumpAndSettle();

      // Now 2 selected
      expect(find.text('2 dipilih'), findsOneWidget);
    });

    testWidgets('9. CF calculation runs and navigates to ResultScreen with method Foto', (tester) async {
      final confirmationScreen = PhotoSymptomConfirmationScreen(
        imageBytes: kTransparentImage,
        visionResponse: const VisionDiagnosisResponse(
          success: true,
          isPlantValid: true,
          qualityNote: 'Analisis visual.',
          detectedSymptoms: [
            VisionSymptomCandidate(code: 'G09', reason: 'Bercak bulat kecil'),
            VisionSymptomCandidate(code: 'G01', reason: 'Bercak belah ketupat'),
          ],
        ),
        knowledgeBase: mockKbLoader(),
      );

      await tester.pumpWidget(createTestWidget(confirmationScreen));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Konfirmasi & Diagnosa'));
      await tester.pump();
      await tester.pumpAndSettle();

      // ResultScreen should be open
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(find.text('Metode Diagnosa'), findsOneWidget);
      expect(find.text('Foto'), findsOneWidget);
    });
  });

  group('Presentation & Regression Tests for Method Foto Badges', () {
    testWidgets('10. ResultScreen displays Icons.camera_alt_outlined for method Foto', (tester) async {
      final diagnosisResult = DiagnosisResult(
        diseaseName: 'Bercak Coklat',
        certaintyFactor: 80.0,
        description: 'Penyakit jamur.',
        solutions: ['Semprot fungisida'],
      );

      await tester.pumpWidget(createTestWidget(
        ResultScreen(result: diagnosisResult, method: 'Foto'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Metode Diagnosa'), findsOneWidget);
      expect(find.text('Foto'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    });

    testWidgets('11. HistoryScreen displays camera icon for item with diagnosisMethod Foto', (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-1',
        date: DateTime.now(),
        diagnosisMethod: 'Foto',
        result: DiagnosisResult(
          diseaseName: 'Bercak Coklat',
          certaintyFactor: 75.0,
          description: 'Desc',
          solutions: ['Solusi'],
        ),
      );

      HistoryService().addHistory(historyItem);

      await tester.pumpWidget(createTestWidget(
        HistoryScreen(onNavigate: (_) {}),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Foto'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    });

    testWidgets('12. HistoryDetailScreen displays camera icon for method Foto', (tester) async {
      final historyItem = DiagnosisHistory(
        id: 'hist-1',
        date: DateTime.now(),
        diagnosisMethod: 'Foto',
        result: DiagnosisResult(
          diseaseName: 'Bercak Coklat',
          certaintyFactor: 75.0,
          description: 'Desc',
          solutions: ['Solusi'],
        ),
      );

      await tester.pumpWidget(createTestWidget(
        HistoryDetailScreen(history: historyItem),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Metode: Foto'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    });

    testWidgets('13. HomeScreen bottom sheet displays Diagnosa dari Foto as first highlighted option', (tester) async {
      await tester.pumpWidget(createTestWidget(
        HomeScreen(onNavigate: (_) {}),
      ));
      await tester.pumpAndSettle();

      // Tap Mulai Diagnosis in Hero Banner
      await tester.tap(find.text('Mulai Diagnosis'));
      await tester.pumpAndSettle();

      // Bottom sheet is visible
      expect(find.text('Pilih Metode Diagnosa'), findsOneWidget);
      expect(find.text('Diagnosa dari Foto'), findsOneWidget);
      expect(find.text('BARU'), findsOneWidget);
      expect(find.text('Diagnosa Manual'), findsOneWidget);
      expect(find.text('Chatbot Diagnosa'), findsOneWidget);
    });
  });
}
