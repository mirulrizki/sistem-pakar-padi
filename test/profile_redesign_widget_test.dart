import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_pakar_padi/screens/profile_screen.dart';
import 'package:app_pakar_padi/screens/avatar_selection_screen.dart';
import 'package:app_pakar_padi/screens/edit_profile_screen.dart';
import 'package:app_pakar_padi/screens/bantuan_screen.dart';
import 'package:app_pakar_padi/screens/about_app_screen.dart';
import 'package:app_pakar_padi/services/auth_service.dart';
import 'package:app_pakar_padi/services/history_service.dart';
import 'package:app_pakar_padi/models/models.dart';

// Hermetic Mock for AuthService
class MockAuthService implements AuthService {
  Map<String, dynamic>? mockProfile;
  bool logoutCalled = false;
  Duration logoutDelay = Duration.zero;

  @override
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    return mockProfile;
  }

  @override
  Future<void> logout() async {
    if (logoutDelay > Duration.zero) {
      await Future.delayed(logoutDelay);
    }
    logoutCalled = true;
  }

  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Hermetic Mock for HistoryService
class MockHistoryService extends ChangeNotifier implements HistoryService {
  final List<DiagnosisHistory> _mockHistory = [];

  @override
  List<DiagnosisHistory> get history => List.unmodifiable(_mockHistory);

  void setHistory(List<DiagnosisHistory> items) {
    _mockHistory.clear();
    _mockHistory.addAll(items);
    notifyListeners();
  }

  @override
  Future<void> fetchHistoryFromFirestore() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget createTestableWidget({
  required Widget child,
  Map<String, WidgetBuilder>? extraRoutes,
  Size surfaceSize = const Size(390, 844),
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: surfaceSize,
      padding: const EdgeInsets.only(top: 44, bottom: 34),
    ),
    child: MaterialApp(
      home: child,
      routes: {
        '/login': (context) => const Scaffold(body: Text('Login Screen Mock')),
        ...?extraRoutes,
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockAuthService mockAuth;
  late MockHistoryService mockHistory;

  setUp(() {
    mockAuth = MockAuthService();
    mockHistory = MockHistoryService();
  });

  group('ProfileScreen Redesign - Visual Hierarchy & Data Binding', () {
    testWidgets('renders dynamic user data properly and excludes hardcoded mockup values',
        (tester) async {
      mockAuth.mockProfile = {
        'name': 'Pak Joko Subagyo',
        'email': 'joko.petani@pertanian.go.id',
        'role': 'user',
        'village': 'Desa Maju Jaya',
        'city': 'Subang',
        'land_size': '2.5',
        'land_unit': 'hektar',
        'avatar_key': 'avatar_1',
      };

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: mockAuth.mockProfile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Profil Saya'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);

      // Verify Hero Card
      expect(find.text('Pak Joko Subagyo'), findsAtLeastNWidgets(1));
      expect(find.text('Petani'), findsOneWidget);
      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
      expect(find.text('Desa Maju Jaya, Subang'), findsAtLeastNWidgets(1));

      // Verify Information Section
      expect(find.text('Informasi Pribadi'), findsOneWidget);
      expect(find.text('joko.petani@pertanian.go.id'), findsOneWidget);
      expect(find.text('2.5 hektar'), findsOneWidget);

      // Verify NO mockup hardcoded fallback strings leaked into production
      expect(find.text('Kevin'), findsNothing);
      expect(find.text('Desa Rancapaku, Tasikmalaya'), findsNothing);
      expect(find.text('1.3 tumbak/bata'), findsNothing);
    });

    testWidgets('gracefully handles empty/null profile with proper fallbacks',
        (tester) async {
      mockAuth.mockProfile = null;

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: const {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fallbacks
      expect(find.text('Pengguna'), findsAtLeastNWidgets(1));
      expect(find.text('Email tidak tersedia'), findsOneWidget);
      expect(find.text('Belum diisi'), findsAtLeastNWidgets(1));
      expect(find.text('-'), findsAtLeastNWidgets(1));
      expect(find.text('Petani'), findsOneWidget); // Role semantic preserved
    });
  });

  group('ProfileScreen Redesign - Statistics Cards', () {
    testWidgets('renders empty history stats (0, -, -)', (tester) async {
      mockAuth.mockProfile = {'name': 'Petani Test'};
      mockHistory.setHistory([]);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: mockAuth.mockProfile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stats labels
      expect(find.text('Diagnosa'), findsOneWidget);
      expect(find.text('Terakhir'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Tingkat keberhasilan'), findsOneWidget);

      // Empty values
      expect(find.text('0'), findsOneWidget);
      // '-' should be present for Terakhir and Status
      expect(find.text('-'), findsAtLeastNWidgets(2));
    });

    testWidgets('renders populated history stats with integer percentage',
        (tester) async {
      mockAuth.mockProfile = {'name': 'Petani Test'};
      final now = DateTime.now();
      mockHistory.setHistory([
        DiagnosisHistory(
          id: 'hist-1',
          date: now.subtract(const Duration(minutes: 10)),
          result: DiagnosisResult(
            diseaseName: 'Hawar Daun Bakteri',
            certaintyFactor: 0.846,
            description: 'Penyakit bakteri',
            solutions: ['Semprot bakterisida'],
            prevention: ['Sanitasi'],
            medicines: [],
          ),
          diagnosisMethod: 'Manual',
        ),
        DiagnosisHistory(
          id: 'hist-2',
          date: now.subtract(const Duration(days: 3)),
          result: DiagnosisResult(
            diseaseName: 'Tungro',
            certaintyFactor: 0.65,
            description: 'Virus tungro',
            solutions: [],
            medicines: [],
          ),
          diagnosisMethod: 'Chatbot',
        ),
      ]);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: mockAuth.mockProfile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Diagnosa count = 2
      expect(find.text('2'), findsOneWidget);

      // Terakhir should be relative time from _getLatestDiagnosisTimeAgo
      expect(find.text('Hari ini'), findsOneWidget);

      // Status CF integer precision = (0.846 * 100).toInt() => 84%
      expect(find.text('84%'), findsOneWidget);
      expect(find.text('Tingkat keberhasilan'), findsOneWidget);
    });
  });

  group('ProfileScreen Redesign - Interactions & Navigation', () {
    testWidgets('tap settings gear displays exact SnackBar message',
        (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gearFinder = find.byIcon(Icons.settings);
      expect(gearFinder, findsOneWidget);
      await tester.tap(gearFinder);
      await tester.pump(); // Start snackbar animation

      expect(find.text('Fitur Pengaturan akan segera hadir.'), findsOneWidget);
    });

    testWidgets('tap avatar or pencil badge navigates to AvatarSelectionScreen',
        (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester', 'avatar_key': 'avatar_1'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap pencil icon on avatar
      final editBadgeFinder = find.byIcon(Icons.edit);
      expect(editBadgeFinder, findsOneWidget);
      await tester.tap(editBadgeFinder);
      await tester.pumpAndSettle();

      expect(find.byType(AvatarSelectionScreen), findsOneWidget);
    });

    testWidgets('tap Edit Profil navigates to EditProfileScreen', (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final editProfileFinder = find.text('Edit Profil');
      await tester.scrollUntilVisible(
        editProfileFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(editProfileFinder, findsOneWidget);
      await tester.tap(editProfileFinder);
      await tester.pumpAndSettle();

      expect(find.byType(EditProfileScreen), findsOneWidget);
    });

    testWidgets('tap Riwayat Diagnosa triggers onNavigate(2)', (tester) async {
      int? navigatedIndex;
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            onNavigate: (index) => navigatedIndex = index,
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final historyFinder = find.text('Riwayat Diagnosa');
      await tester.scrollUntilVisible(
        historyFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(historyFinder, findsOneWidget);
      await tester.tap(historyFinder);
      await tester.pumpAndSettle();

      expect(navigatedIndex, equals(2));
    });

    testWidgets('tap Bantuan navigates to BantuanScreen', (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bantuanFinder = find.text('Bantuan');
      await tester.scrollUntilVisible(
        bantuanFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(bantuanFinder, findsOneWidget);
      await tester.tap(bantuanFinder);
      await tester.pumpAndSettle();

      expect(find.byType(BantuanScreen), findsOneWidget);
    });

    testWidgets('tap Tentang Aplikasi navigates to AboutAppScreen',
        (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final aboutFinder = find.text('Tentang Aplikasi');
      await tester.scrollUntilVisible(
        aboutFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(aboutFinder, findsOneWidget);
      await tester.tap(aboutFinder);
      await tester.pumpAndSettle();

      expect(find.byType(AboutAppScreen), findsOneWidget);
    });

    testWidgets('tap Logout calls authService.logout and navigates to /login without dialog',
        (tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify no dialog is shown before or after
      expect(find.byType(AlertDialog), findsNothing);

      final logoutFinder = find.text('Logout');
      await tester.scrollUntilVisible(
        logoutFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      expect(logoutFinder, findsOneWidget);
      await tester.tap(logoutFinder);
      await tester.pumpAndSettle();

      // Verify no confirmation dialog appeared
      expect(find.byType(AlertDialog), findsNothing);

      // Verify logout was called and navigated to /login
      expect(mockAuth.logoutCalled, isTrue);
      expect(find.text('Login Screen Mock'), findsOneWidget);
    });

    testWidgets('logout double tap is prevented by _isLoggingOut guard',
        (tester) async {
      mockAuth.logoutDelay = const Duration(milliseconds: 500);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: {'name': 'Tester'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final logoutFinder = find.text('Logout');
      await tester.scrollUntilVisible(
        logoutFinder,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(logoutFinder);
      await tester.pump(const Duration(milliseconds: 100));

      // Attempt second tap while logout in progress
      await tester.tap(logoutFinder);
      await tester.pumpAndSettle();

      expect(mockAuth.logoutCalled, isTrue);
      expect(find.text('Login Screen Mock'), findsOneWidget);
    });
  });

  group('ProfileScreen Redesign - Responsiveness & Long Text Robustness', () {
    for (final size in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(412, 915),
    ]) {
      testWidgets('renders cleanly on ${size.width}x${size.height} without overflow',
          (tester) async {
        await tester.pumpWidget(
          createTestableWidget(
            surfaceSize: size,
            child: ProfileScreen(
              authService: mockAuth,
              historyService: mockHistory,
              initialProfile: {
                'name': 'Haji Muhammad Syaiful Anwar Sudarsono',
                'email': 'haji.muhammad.syaiful.anwar.sudarsono@pertanian-indonesia.go.id',
                'village': 'Desa Rancapanggung Karangtengah Kidul',
                'city': 'Kabupaten Bandung Barat',
                'land_size': '15000.75',
                'land_unit': 'meter persegi',
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  });

  group('ProfileScreen Redesign - Approved Mockup Visual Alignment', () {
    testWidgets('faithfully renders hero, pinned topbar, stats cards, and detail items for Kevin',
        (tester) async {
      mockAuth.mockProfile = {
        'name': 'Kevin',
        'email': 'amirulrizki08@gmail.com',
        'role': 'Petani',
        'village': 'Desa Rancapaku',
        'city': 'Tasikmalaya',
        'province': 'Jawa Barat',
        'land_size': '1.3',
        'land_unit': 'tumbak/bata',
        'avatar_key': 'advisor',
      };

      final now = DateTime.now();
      mockHistory.setHistory(
        List.generate(
          12,
          (i) => DiagnosisHistory(
            id: 'mock-diag-$i',
            date: i == 0 ? now : now.subtract(Duration(days: i + 1)),
            result: DiagnosisResult(
              diseaseName: 'Penyakit Padi $i',
              certaintyFactor: 0.84,
              description: 'Deskripsi penyakit $i',
              solutions: ['Solusi $i'],
              prevention: ['Pencegahan $i'],
              medicines: [],
            ),
            diagnosisMethod: 'Manual',
          ),
        ),
      );

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(
            authService: mockAuth,
            historyService: mockHistory,
            initialProfile: mockAuth.mockProfile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pinned Top Bar
      expect(find.text('Profil Saya'), findsOneWidget);
      expect(find.byIcon(Icons.eco_rounded), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);

      // Hero Profile
      expect(find.text('Kevin'), findsAtLeastNWidgets(1));
      expect(find.text('Petani'), findsOneWidget);
      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
      expect(find.text('Desa Rancapaku, Tasikmalaya'), findsOneWidget);
      expect(find.byIcon(Icons.school_rounded), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);

      // 3 Stats Cards
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Diagnosa'), findsOneWidget);
      expect(find.text('Total pemeriksaan\ntanaman padi'), findsOneWidget);

      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('Terakhir'), findsOneWidget);
      expect(find.text('Waktu diagnosa\nterbaru'), findsOneWidget);

      expect(find.text('84%'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Tingkat keberhasilan'), findsOneWidget);

      // Personal Information Card
      expect(find.text('Informasi Pribadi'), findsOneWidget);
      expect(find.text('amirulrizki08@gmail.com'), findsOneWidget);
      expect(
        find.text('Desa Rancapaku, Tasikmalaya, Jawa Barat'),
        findsOneWidget,
      );
      expect(find.text('1.3 tumbak/bata'), findsOneWidget);
    });
  });
}
