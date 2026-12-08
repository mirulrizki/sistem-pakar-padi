import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_pakar_padi/models/models.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/services/auth_service.dart';
import 'package:app_pakar_padi/screens/history_screen.dart';
import 'package:app_pakar_padi/screens/history_detail_screen.dart';
import 'package:app_pakar_padi/screens/profile_screen.dart';

// Hermetic Mock for AuthService
class MockAuthService implements AuthService {
  Map<String, dynamic>? mockProfile = {'name': 'Petani Test', 'role': 'user'};

  @override
  Future<Map<String, dynamic>?> getCurrentUserProfile() async => mockProfile;

  @override
  Future<void> logout() async {}

  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DiagnosisResult createSampleResult({
  required String diseaseName,
  required double certaintyFactor,
  String? diseaseImageAsset,
}) {
  return DiagnosisResult(
    diseaseName: diseaseName,
    certaintyFactor: certaintyFactor,
    description: 'Deskripsi $diseaseName.',
    solutions: ['Solusi untuk $diseaseName.'],
    diseaseImageAsset: diseaseImageAsset,
  );
}

DiagnosisHistory createSampleHistory({
  required String id,
  required String diseaseName,
  required double certaintyFactor,
  DateTime? date,
  String method = 'Manual',
}) {
  return DiagnosisHistory(
    id: id,
    date: date ?? DateTime(2026, 8, 12, 18, 30),
    result: createSampleResult(
      diseaseName: diseaseName,
      certaintyFactor: certaintyFactor,
    ),
    diagnosisMethod: method,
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

  late HistoryService service;

  setUp(() {
    service = HistoryService();
    service.clearLocalHistory();
    service.testUserId = null;
    service.testFirestoreDelete = null;
  });

  tearDown(() {
    service.clearLocalHistory();
    service.testUserId = null;
    service.testFirestoreDelete = null;
  });

  group('HistoryService - deleteHistory Unit & Logic Tests', () {
    test('successful authenticated delete calls Firestore seam and removes local record', () async {
      final item1 = createSampleHistory(id: 'hist-1', diseaseName: 'Blas Padi', certaintyFactor: 0.85);
      final item2 = createSampleHistory(id: 'hist-2', diseaseName: 'Tungro', certaintyFactor: 0.75);

      service.addHistory(item1);
      service.addHistory(item2);

      expect(service.history.length, 2);

      String? deletedUid;
      String? deletedHistoryId;

      service.testUserId = 'user-auth-123';
      service.testFirestoreDelete = (uid, historyId) async {
        deletedUid = uid;
        deletedHistoryId = historyId;
      };

      int notifyCount = 0;
      service.addListener(() {
        notifyCount++;
      });

      await service.deleteHistory('hist-1');

      expect(deletedUid, 'user-auth-123');
      expect(deletedHistoryId, 'hist-1');
      expect(service.history.length, 1);
      expect(service.history.first.id, 'hist-2');
      expect(notifyCount, 1);
    });

    test('failed authenticated delete throws and does NOT remove local record', () async {
      final item1 = createSampleHistory(id: 'hist-fail', diseaseName: 'Hawar Daun', certaintyFactor: 0.90);
      service.addHistory(item1);

      service.testUserId = 'user-fail-123';
      service.testFirestoreDelete = (uid, historyId) async {
        throw Exception('Network error');
      };

      int notifyCount = 0;
      service.addListener(() {
        notifyCount++;
      });

      expect(
        () async => await service.deleteHistory('hist-fail'),
        throwsA(isA<Exception>()),
      );

      expect(service.history.length, 1);
      expect(service.history.first.id, 'hist-fail');
      expect(notifyCount, 0);
    });

    test('guest delete (user == null) removes item locally and triggers notifyListeners', () async {
      final item = createSampleHistory(id: 'guest-hist', diseaseName: 'Bercak Coklat', certaintyFactor: 0.65);
      service.addHistory(item);

      service.testUserId = null;

      int notifyCount = 0;
      service.addListener(() {
        notifyCount++;
      });

      await service.deleteHistory('guest-hist');

      expect(service.history.isEmpty, true);
      expect(notifyCount, 1);
    });

    test('ordering of remaining records is preserved after deletion', () async {
      final itemA = createSampleHistory(id: 'a', diseaseName: 'Record A', certaintyFactor: 0.8, date: DateTime(2026, 8, 10));
      final itemB = createSampleHistory(id: 'b', diseaseName: 'Record B', certaintyFactor: 0.7, date: DateTime(2026, 8, 11));
      final itemC = createSampleHistory(id: 'c', diseaseName: 'Record C', certaintyFactor: 0.9, date: DateTime(2026, 8, 12));

      service.addHistory(itemA);
      service.addHistory(itemB);
      service.addHistory(itemC);

      // history returns newest to oldest: [itemC, itemB, itemA]
      expect(service.history.map((e) => e.id).toList(), ['c', 'b', 'a']);

      // Delete middle item 'b'
      await service.deleteHistory('b');

      expect(service.history.map((e) => e.id).toList(), ['c', 'a']);
    });
  });

  group('HistoryDetailScreen - UI, Dialog & Confirmation UX', () {
    testWidgets('renders overflow menu and shows confirmation dialog with dynamic disease name', (tester) async {
      final history = createSampleHistory(
        id: 'hist-ui-1',
        diseaseName: 'Hawar Daun Bakteri (Xanthomonas)',
        certaintyFactor: 0.81,
      );

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryDetailScreen(
            history: history,
            historyService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Overflow menu ⋮ should be present in AppBar
      final moreButton = find.byIcon(Icons.more_vert);
      expect(moreButton, findsOneWidget);

      // Tap overflow menu
      await tester.tap(moreButton);
      await tester.pumpAndSettle();

      // Popup menu item "Hapus Riwayat" should appear
      expect(find.text('Hapus Riwayat'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      // Tap "Hapus Riwayat"
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();

      // Confirmation dialog should appear
      expect(find.text('Hapus Riwayat Diagnosa?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Hawar Daun Bakteri (Xanthomonas)'),
        ),
        findsOneWidget,
      );
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
    });

    testWidgets('tap Batal closes dialog without deleting record', (tester) async {
      final history = createSampleHistory(
        id: 'hist-ui-cancel',
        diseaseName: 'Tungro Padi',
        certaintyFactor: 0.83,
      );
      service.addHistory(history);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryDetailScreen(
            history: history,
            historyService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();

      // Tap Batal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // Dialog closed, detail screen still open
      expect(find.text('Hapus Riwayat Diagnosa?'), findsNothing);
      expect(find.text('Detail Riwayat'), findsOneWidget);
      expect(service.history.length, 1);
    });

    testWidgets('async deletion shows spinner, disables buttons, and prevents duplicate tap', (tester) async {
      final history = createSampleHistory(
        id: 'hist-async',
        diseaseName: 'Blas Daun',
        certaintyFactor: 0.88,
      );
      service.addHistory(history);

      final completer = Completer<void>();
      int deleteCallCount = 0;

      service.testUserId = 'user-test';
      service.testFirestoreDelete = (uid, historyId) async {
        deleteCallCount++;
        await completer.future;
      };

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryDetailScreen(
            history: history,
            historyService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();

      // Tap Hapus once
      await tester.tap(find.text('Hapus'));
      await tester.pump(); // Advance one frame to rebuild dialog with spinner

      // Spinner should be visible
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Attempt second tap while deleting
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.pump();

      // Only one delete request was dispatched
      expect(deleteCallCount, 1);

      // Now resolve the delete
      completer.complete();
      await tester.pumpAndSettle();

      // DetailScreen has popped
      expect(find.byType(HistoryDetailScreen), findsNothing);
      expect(service.history.isEmpty, true);
    });

    testWidgets('failure keeps HistoryDetailScreen mounted and shows error feedback', (tester) async {
      final history = createSampleHistory(
        id: 'hist-fail-ui',
        diseaseName: 'Busuk Batang',
        certaintyFactor: 0.72,
      );
      service.addHistory(history);

      service.testUserId = 'user-fail';
      service.testFirestoreDelete = (uid, historyId) async {
        throw Exception('Simulated Firestore Failure');
      };

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryDetailScreen(
            history: history,
            historyService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog & tap Hapus
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      // Detail screen remains mounted
      expect(find.text('Detail Riwayat'), findsOneWidget);

      // Error SnackBar should be displayed
      expect(
        find.text('Gagal menghapus riwayat diagnosa. Silakan coba lagi.'),
        findsOneWidget,
      );

      // Local item still exists
      expect(service.history.length, 1);
    });
  });

  group('Integration - HistoryScreen & ProfileScreen Reactivity', () {
    testWidgets('HistoryScreen to Detail delete flow updates list and shows success SnackBar', (tester) async {
      final item1 = createSampleHistory(
        id: 'flow-1',
        diseaseName: 'Hawar Daun Bakteri',
        certaintyFactor: 0.81,
      );
      final item2 = createSampleHistory(
        id: 'flow-2',
        diseaseName: 'Tungro Padi',
        certaintyFactor: 0.83,
        date: DateTime(2026, 8, 11),
      );

      service.addHistory(item2);
      service.addHistory(item1);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: service),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hawar Daun Bakteri'), findsOneWidget);
      expect(find.text('Tungro Padi'), findsOneWidget);

      // Tap on the first card (Hawar Daun Bakteri)
      await tester.tap(find.text('Hawar Daun Bakteri'));
      await tester.pumpAndSettle();

      // Now inside HistoryDetailScreen
      expect(find.text('Detail Riwayat'), findsOneWidget);

      // Tap ⋮ -> Hapus Riwayat -> Hapus
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      // Back on HistoryScreen
      expect(find.text('Detail Riwayat'), findsNothing);
      expect(find.text('Hawar Daun Bakteri'), findsNothing);
      expect(find.text('Tungro Padi'), findsOneWidget);

      // Floating success SnackBar appears
      expect(find.text('Riwayat diagnosa berhasil dihapus.'), findsOneWidget);
    });

    testWidgets('deleting sole history item displays clean Empty State on HistoryScreen', (tester) async {
      final soleItem = createSampleHistory(
        id: 'sole-1',
        diseaseName: 'Penyakit Tunggal',
        certaintyFactor: 0.70,
      );
      service.addHistory(soleItem);

      await tester.pumpWidget(
        createTestableWidget(
          child: HistoryScreen(historyService: service),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Penyakit Tunggal'), findsOneWidget);

      await tester.tap(find.text('Penyakit Tunggal'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Riwayat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      // Empty State appears
      expect(find.text('Belum ada riwayat diagnosa'), findsOneWidget);
      expect(find.byIcon(Icons.history_edu), findsOneWidget);
    });

    testWidgets('ProfileScreen stats dynamically react when history items are deleted', (tester) async {
      final mockAuth = MockAuthService();
      final now = DateTime.now();

      final hist1 = createSampleHistory(
        id: 'p-1',
        diseaseName: 'Hawar Daun',
        certaintyFactor: 0.85,
        date: now,
      );
      final hist2 = createSampleHistory(
        id: 'p-2',
        diseaseName: 'Tungro',
        certaintyFactor: 0.70,
        date: now.subtract(const Duration(days: 3)),
      );
      final hist3 = createSampleHistory(
        id: 'p-3',
        diseaseName: 'Blas Padi',
        certaintyFactor: 0.60,
        date: now.subtract(const Duration(days: 7)),
      );

      service.addHistory(hist3);
      service.addHistory(hist2);
      service.addHistory(hist1);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: service,
            initialProfile: mockAuth.mockProfile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial stats: Diagnosa: 3, Terakhir: Hari ini, Status: 85%
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);

      // Delete newest history (p-1)
      await service.deleteHistory('p-1');
      await tester.pumpAndSettle();

      // Profile updates automatically: Diagnosa: 2, Terakhir: 3 Hari, Status: 70%
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3 Hari'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);

      // Delete remaining 2 records
      await service.deleteHistory('p-2');
      await service.deleteHistory('p-3');
      await tester.pumpAndSettle();

      // Profile updates to empty stats: Diagnosa: 0, Terakhir: -, Status: -
      expect(find.text('0'), findsOneWidget);
      expect(find.text('-'), findsAtLeastNWidgets(2));
    });
  });

  group('Responsive Viewport Verification', () {
    for (final size in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(412, 915),
    ]) {
      testWidgets('dialog and menu render cleanly on ${size.width}x${size.height}', (tester) async {
        final history = createSampleHistory(
          id: 'size-${size.width}',
          diseaseName: 'Hawar Daun Bakteri dan Busuk Batang Tanaman Padi Sawah Irigasi',
          certaintyFactor: 0.81,
        );

        await tester.pumpWidget(
          createTestableWidget(
            surfaceSize: size,
            child: HistoryDetailScreen(
              history: history,
              historyService: service,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus Riwayat'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Riwayat Diagnosa?'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
