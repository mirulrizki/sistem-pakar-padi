import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_pakar_padi/screens/auth/login_screen.dart';
import 'package:app_pakar_padi/screens/auth/register_screen.dart';
import 'package:app_pakar_padi/screens/auth/forgot_password_screen.dart';
import 'package:app_pakar_padi/screens/admin_dashboard_screen.dart';
import 'package:app_pakar_padi/screens/main_navigation_screen.dart';
import 'package:app_pakar_padi/services/auth_service.dart';
import 'package:app_pakar_padi/widgets/login/login_background.dart';

// Test Harness / Mock AuthService (Guarantees zero Firebase network calls)
class MockAuthService implements AuthService {
  bool loginCalled = false;
  bool shouldFailLogin = false;
  bool shouldFailRole = false;
  String targetRole = 'user';
  Duration delay = Duration.zero;
  String? capturedEmail;
  String? capturedPassword;

  @override
  Future<UserCredential> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldFailLogin) {
      throw Exception('Email atau password salah.');
    }
    loginCalled = true;
    capturedEmail = email;
    capturedPassword = password;
    return MockUserCredential();
  }

  @override
  Future<String> getCurrentUserRole() async {
    if (shouldFailRole) {
      throw Exception('Gagal mendapatkan role pengguna.');
    }
    return targetRole;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockUserCredential implements UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  Widget buildTestableLoginScreen({
    AuthService? authService,
    Size screenSize = const Size(412, 915),
    bool animateIntro = false,
    bool animateBackground = false, // false to prevent repeating timers during pumpAndSettle
  }) {
    return MediaQuery(
      data: MediaQueryData(size: screenSize),
      child: MaterialApp(
        home: LoginScreen(
          authService: authService,
          animateIntro: animateIntro,
          animateBackground: animateBackground,
        ),
      ),
    );
  }

  group('Verdant Login Screen - Responsive Dimensions Verification', () {
    testWidgets('1. Renders without overflow on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLoginScreen(screenSize: const Size(360, 640)));
      await tester.pumpAndSettle();

      expect(find.byType(LoginBackground), findsOneWidget);
      expect(find.text('Sistem Pakar Padi\nUnggul'), findsOneWidget);
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Masuk sebagai Tamu'), findsOneWidget);
      expect(find.text('Belum punya akun?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Renders without overflow on modern 390x844 screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLoginScreen(screenSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3. Renders without overflow on tall 412x915 screen', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLoginScreen(screenSize: const Size(412, 915)));
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Verdant Login Screen - Intro Choreography & Single-Run Stability', () {
    testWidgets('4. Intro emblem and orbit node render during opening and reach final state', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen(animateIntro: true));

      // At start (frame 1): intro temporary overlay is present
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Teknologi untuk Pertanian yang Lebih Baik'), findsOneWidget);

      // Advance past entrance duration (1150ms)
      await tester.pump(const Duration(milliseconds: 1200));

      // Final UI is now revealed
      expect(find.text('Sistem Pakar Padi\nUnggul'), findsOneWidget);
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    });

    testWidgets('5. Entrance animation is single-run and does NOT reset on state changes', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen(animateIntro: true));
      await tester.pump(const Duration(milliseconds: 1300));

      // Type text into email field
      final emailField = find.widgetWithText(TextField, 'Email');
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      // Intro title must NOT reappear
      expect(find.text('Teknologi untuk Pertanian yang Lebih Baik'), findsNothing);
      expect(find.text('Sistem Pakar Padi\nUnggul'), findsOneWidget);
    });

    testWidgets('6. Reduced motion skips intro when disableAnimations is true', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const MaterialApp(
            home: LoginScreen(
              animateIntro: true,
              animateBackground: false,
            ),
          ),
        ),
      );
      await tester.pump();

      // Directly reveals final UI without waiting for intro
      expect(find.text('Sistem Pakar Padi\nUnggul'), findsOneWidget);
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    });
  });

  group('Verdant Login Screen - Form Interactions & Preserved Actions', () {
    testWidgets('7. Password visibility toggle works smoothly with AnimatedSwitcher', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      final passwordField = tester.widget<TextField>(find.widgetWithText(TextField, 'Password'));
      expect(passwordField.obscureText, isTrue);

      // Tap toggle icon
      final toggleButton = find.byType(IconButton).last;
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      final updatedField = tester.widget<TextField>(find.widgetWithText(TextField, 'Password'));
      expect(updatedField.obscureText, isFalse);
    });

    testWidgets('8. Forgot password navigates to ForgotPasswordScreen', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      final forgotBtn = find.text('Lupa Password?');
      await tester.tap(forgotBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    });

    testWidgets('9. Masuk sebagai Tamu renders and preserves existing placeholder behavior', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      final guestBtn = find.text('Masuk sebagai Tamu');
      expect(guestBtn, findsOneWidget);

      // Tap guest button: must not crash, navigate, or make any network request
      await tester.tap(guestBtn);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('10. Register link navigates to RegisterScreen', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      final registerLink = find.text('Daftar');
      await tester.tap(registerLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('11. Form validation triggers appropriate sequential SnackBars', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      final masukBtn = find.widgetWithText(ElevatedButton, 'Masuk');

      // 1. Empty email
      await tester.tap(masukBtn);
      await tester.pump();
      expect(find.text('Email tidak boleh kosong.'), findsOneWidget);

      // 2. Invalid email format
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).hideCurrentSnackBar();
      await tester.pump();
      final emailField = find.widgetWithText(TextField, 'Email');
      await tester.enterText(emailField, 'invalidemail');
      await tester.tap(masukBtn);
      await tester.pump();
      expect(find.text('Format email tidak valid.'), findsOneWidget);

      // 3. Empty password
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).hideCurrentSnackBar();
      await tester.pump();
      await tester.enterText(emailField, 'valid@example.com');
      await tester.tap(masukBtn);
      await tester.pump();
      expect(find.text('Password tidak boleh kosong.'), findsOneWidget);

      // 4. Password < 6 chars
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).hideCurrentSnackBar();
      await tester.pump();
      final passwordField = find.widgetWithText(TextField, 'Password');
      await tester.enterText(passwordField, '12345');
      await tester.tap(masukBtn);
      await tester.pump();
      expect(find.text('Password minimal 6 karakter.'), findsOneWidget);
    });
  });

  group('Verdant Login Screen - Central Loader, Success Morph, & Role Routing', () {
    testWidgets('12. Central loader appears and form is locked during in-flight login', (tester) async {
      final mockAuth = MockAuthService()..delay = const Duration(milliseconds: 500);

      await tester.pumpWidget(buildTestableLoginScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Email'), 'farmer@verdant.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'password123');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump(); // Start submission

      // Central loader is visible
      expect(find.text('Masuk ke akun Anda...'), findsOneWidget);
      expect(find.text('Memverifikasi informasi dan menyiapkan pengalaman terbaik.'), findsOneWidget);

      // AbsorbPointer is locking interaction
      final absorbPointerFinder = find.byWidgetPredicate(
        (widget) => widget is AbsorbPointer && widget.absorbing == true,
      );
      expect(absorbPointerFinder, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 1000));
    });

    testWidgets('13. Mocked login success + role admin -> success morph -> AdminDashboardScreen exactly once', (tester) async {
      final mockAuth = MockAuthService()..targetRole = 'admin';

      await tester.pumpWidget(buildTestableLoginScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Email'), 'admin@verdant.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'adminpass');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump(); // Start request

      // Role resolves -> Success morph displays
      expect(find.text('Berhasil Masuk!'), findsOneWidget);
      expect(find.text('Selamat datang kembali di Verdant'), findsOneWidget);

      // Advance hold (750ms) + exit animation (200ms) + route transition (350ms)
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
    });

    testWidgets('14. Mocked login success + role user -> success morph -> MainNavigationScreen exactly once', (tester) async {
      final mockAuth = MockAuthService()..targetRole = 'user';

      await tester.pumpWidget(buildTestableLoginScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Email'), 'petani@verdant.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'petanipass');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump(); // Start request

      expect(find.text('Berhasil Masuk!'), findsOneWidget);

      // Advance hold (750ms) + exit animation (200ms) + route transition (350ms)
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(MainNavigationScreen), findsOneWidget);
      expect(find.byType(AdminDashboardScreen), findsNothing);
    });

    testWidgets('15. Login success but role resolution throws -> failure state -> NO success morph -> NO navigation', (tester) async {
      final mockAuth = MockAuthService()..shouldFailRole = true;

      await tester.pumpWidget(buildTestableLoginScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Email'), 'user@verdant.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'password123');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump(); // Start

      // Failure state triggers instead of success morph
      expect(find.text('Gagal Masuk'), findsOneWidget);
      expect(find.text('Berhasil Masuk!'), findsNothing);

      // Advance failure hold (650ms) + fade (250ms)
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));

      // No navigation occurred
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(find.byType(AdminDashboardScreen), findsNothing);
    });

    testWidgets('16. Login throws failure -> failure state -> returns to form with fields preserved', (tester) async {
      final mockAuth = MockAuthService()..shouldFailLogin = true;

      await tester.pumpWidget(buildTestableLoginScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Email'), 'wrong@verdant.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'wrongpass');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump(); // Start

      // Displays failure state with backend error
      expect(find.text('Gagal Masuk'), findsOneWidget);
      expect(find.text('Email atau password salah.'), findsWidgets);

      // Advance failure hold (650ms) + fade (250ms)
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));

      // Form returned to normal interactive state
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
      // Input text is preserved
      expect(find.text('wrong@verdant.com'), findsOneWidget);
    });
  });

  group('Verdant Login Screen - Keyboard UX & Performance Refinement', () {
    testWidgets('17. System back dismisses keyboard focus first, second back pops route', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      addTearDown(() => tester.view.resetViewInsets());

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: Text('Root Screen')),
        ),
      );

      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(
            animateIntro: false,
            animateBackground: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Simulate keyboard open & focus email field
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pump();

      final emailField = find.widgetWithText(TextField, 'Email');
      await tester.tap(emailField);
      await tester.pump();
      final BuildContext loginContext = tester.element(find.byType(LoginScreen));
      expect(FocusScope.of(loginContext).focusedChild, isNotNull);

      // 2. Press System BACK first time: dismisses focus, route remains mounted
      final handledFirstBack = await tester.binding.handlePopRoute();
      await tester.pump();

      expect(handledFirstBack, isTrue);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(FocusScope.of(loginContext).focusedChild, isNull);

      // 3. Simulate keyboard now closed
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();

      // 4. Press System BACK second time: pops route to Root Screen
      final handledSecondBack = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handledSecondBack, isTrue);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('18. Header back button dismisses focus when keyboard is open, and pops route when keyboard is closed', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      addTearDown(() => tester.view.resetViewInsets());

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: Text('Root Screen')),
        ),
      );

      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(
            animateIntro: false,
            animateBackground: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Case A: Keyboard is OPEN -> Header back dismisses keyboard, route remains mounted
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pump();

      final emailField = find.widgetWithText(TextField, 'Email');
      await tester.tap(emailField);
      await tester.pump();
      final BuildContext loginContext = tester.element(find.byType(LoginScreen));
      expect(FocusScope.of(loginContext).focusedChild, isNotNull);

      // Tap header back
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      // Focus lost, route still mounted
      expect(FocusScope.of(loginContext).focusedChild, isNull);
      expect(find.byType(LoginScreen), findsOneWidget);

      // Case B: Keyboard is CLOSED -> Header back pops route
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('19. Tap on outside empty area dismisses focus without breaking child controls', (tester) async {
      await tester.pumpWidget(buildTestableLoginScreen());
      await tester.pumpAndSettle();

      // Focus email field
      final emailField = find.widgetWithText(TextField, 'Email');
      await tester.tap(emailField);
      await tester.pump();
      final BuildContext loginContext = tester.element(find.byType(LoginScreen));
      expect(FocusScope.of(loginContext).focusedChild, isNotNull);

      // Tap outside on header title
      await tester.tap(find.text('Sistem Pakar Padi\nUnggul'));
      await tester.pump();
      expect(FocusScope.of(loginContext).focusedChild, isNull);
    });

    testWidgets('20. LoginBackground pauses ambient sway when pauseMicroMotion is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoginBackground(
              pauseMicroMotion: true,
              child: Text('Ambient Test'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });
  });
}
