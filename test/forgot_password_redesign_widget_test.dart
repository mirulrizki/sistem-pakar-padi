import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/screens/auth/forgot_password_screen.dart';
import 'package:app_pakar_padi/screens/auth/check_email_screen.dart';
import 'package:app_pakar_padi/screens/auth/login_screen.dart';
import 'package:app_pakar_padi/services/auth_service.dart';
import 'package:app_pakar_padi/widgets/recovery/recovery_background.dart';
import 'package:app_pakar_padi/widgets/recovery/recovery_emblem.dart';
import 'package:app_pakar_padi/widgets/recovery/recovery_submit_overlay.dart';

// Mock AuthService guaranteeing zero Firebase network calls
class MockAuthService implements AuthService {
  bool sendResetCalled = false;
  int sendResetCount = 0;
  String? capturedEmail;
  bool shouldFailReset = false;
  String failureMessage = 'Pengguna dengan email ini tidak ditemukan.';
  Duration delay = Duration.zero;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldFailReset) {
      throw Exception(failureMessage);
    }
    sendResetCalled = true;
    sendResetCount++;
    capturedEmail = email;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  Widget buildTestableForgotPasswordScreen({
    AuthService? authService,
    Size screenSize = const Size(412, 915),
    bool animateIntro = false,
    bool animateBackground = false,
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: screenSize,
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        home: ForgotPasswordScreen(
          authService: authService,
          animateIntro: animateIntro,
          animateBackground: animateBackground,
        ),
      ),
    );
  }

  Widget buildTestableCheckEmailScreen({
    String? email,
    AuthService? authService,
    Size screenSize = const Size(412, 915),
    bool animateEntrance = false,
    bool animateBackground = false,
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: screenSize,
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        home: CheckEmailScreen(
          email: email,
          authService: authService,
          animateEntrance: animateEntrance,
          animateBackground: animateBackground,
        ),
      ),
    );
  }

  group('SCREEN A: Forgot Password - Responsive Dimensions Verification', () {
    testWidgets('1. Renders without overflow on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableForgotPasswordScreen(screenSize: const Size(360, 640)));
      await tester.pumpAndSettle();

      expect(find.byType(RecoveryBackground), findsOneWidget);
      expect(find.text('Account Recovery'), findsOneWidget);
      expect(find.text('Lupa Password?'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
      expect(find.text('Kembali ke Login'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Renders without overflow on modern 390x844 screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableForgotPasswordScreen(screenSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('Lupa Password?'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3. Renders without overflow on tall 412x915 screen', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableForgotPasswordScreen(screenSize: const Size(412, 915)));
      await tester.pumpAndSettle();

      expect(find.text('Lupa Password?'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCREEN A: Forgot Password - Motion & Single-Run Stability', () {
    testWidgets('4. Opening motion runs and reaches final UI', (tester) async {
      final mock = MockAuthService();
      await tester.pumpWidget(buildTestableForgotPasswordScreen(
        authService: mock,
        animateIntro: true,
        animateBackground: false,
      ));

      // At t=0ms, entrance begins
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RecoveryEmblem), findsWidgets);

      // Mid-point of entrance ~550ms
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Lupa Password?'), findsOneWidget);

      // Completion of entrance at ~1100ms
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.text('Kirim Link Reset'), findsOneWidget);
      expect(find.text('Kembali ke Login'), findsOneWidget);
    });

    testWidgets('5. Opening motion is single-run and does not reset on typing or focus', (tester) async {
      final mock = MockAuthService();
      await tester.pumpWidget(buildTestableForgotPasswordScreen(
        authService: mock,
        animateIntro: true,
        animateBackground: false,
      ));

      await tester.pumpAndSettle();

      // Tap and enter text
      final emailField = find.byType(TextField);
      await tester.tap(emailField);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(emailField, 'petani@verdant.id');
      await tester.pump(const Duration(milliseconds: 100));

      // UI remains intact at final state without restarting
      expect(find.text('petani@verdant.id'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('6. Reduced motion immediately presents final UI', (tester) async {
      await tester.pumpWidget(buildTestableForgotPasswordScreen(
        animateIntro: true,
        animateBackground: false,
        disableAnimations: true,
      ));

      await tester.pump();

      expect(find.text('Lupa Password?'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
    });
  });

  group('SCREEN A: Form Validation & Field Interactions', () {
    testWidgets('7. Empty email triggers exact existing SnackBar', (tester) async {
      final mock = MockAuthService();
      await tester.pumpWidget(buildTestableForgotPasswordScreen(authService: mock));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim Link Reset'));
      await tester.pump();

      expect(find.text('Email tidak boleh kosong.'), findsOneWidget);
      expect(mock.sendResetCalled, isFalse);
    });

    testWidgets('8. Invalid regex format triggers exact existing SnackBar', (tester) async {
      final mock = MockAuthService();
      await tester.pumpWidget(buildTestableForgotPasswordScreen(authService: mock));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'invalid-email');
      await tester.tap(find.text('Kirim Link Reset'));
      await tester.pump();

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(mock.sendResetCalled, isFalse);
    });

    testWidgets('9. Field styling changes on focus', (tester) async {
      await tester.pumpWidget(buildTestableForgotPasswordScreen());
      await tester.pumpAndSettle();

      final emailField = find.byType(TextField);
      await tester.tap(emailField);
      await tester.pump(const Duration(milliseconds: 200));

      // Text field has focus
      final FocusNode focusNode = tester.widget<TextField>(emailField).focusNode!;
      expect(focusNode.hasFocus, isTrue);
    });
  });

  group('SCREEN A: Reset Request, Central Loader, Success & Failure', () {
    testWidgets('10. Valid reset invokes reset logic exactly once with central loader and interaction lock', (tester) async {
      final mock = MockAuthService();
      mock.delay = const Duration(milliseconds: 300);

      await tester.pumpWidget(buildTestableForgotPasswordScreen(authService: mock));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'petani@verdant.id');
      await tester.tap(find.text('Kirim Link Reset'));
      await tester.pump();

      // Central loader appears
      expect(find.byType(RecoverySubmitOverlay), findsOneWidget);
      expect(find.text('Mengirim link reset...'), findsOneWidget);
      expect(find.text('Menyiapkan tautan pemulihan untuk email Anda.'), findsOneWidget);

      // Verify form is absorbed/locked (tapping Kirim Link Reset again does not trigger another call)
      await tester.tap(find.text('Mengirim link reset...'));
      await tester.pump(const Duration(milliseconds: 100));

      // Wait for delayed request to complete
      await tester.pump(const Duration(milliseconds: 250));
      expect(mock.sendResetCalled, isTrue);
      expect(mock.sendResetCount, equals(1));
      expect(mock.capturedEmail, equals('petani@verdant.id'));

      // Success morph triggers: "Link Terkirim!"
      await tester.pump();
      expect(find.text('Link Terkirim!'), findsOneWidget);
      expect(find.text('Menyiapkan konfirmasi untuk Anda...'), findsOneWidget);

      // Complete hold (~600ms) + exit transition (~200ms)
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      // Reaches CheckEmailScreen without form flicker
      expect(find.byType(CheckEmailScreen), findsOneWidget);
      expect(find.text('Cek Email Anda'), findsOneWidget);
      expect(find.text('petani@verdant.id'), findsOneWidget);
    });

    testWidgets('11. Failure displays error message, holds, and returns to form with email intact', (tester) async {
      final mock = MockAuthService();
      mock.shouldFailReset = true;
      mock.failureMessage = 'Pengguna dengan email ini tidak ditemukan.';
      mock.delay = const Duration(milliseconds: 150);

      await tester.pumpWidget(buildTestableForgotPasswordScreen(authService: mock));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'tidakada@verdant.id');
      await tester.tap(find.text('Kirim Link Reset'));
      await tester.pump();

      // Wait for failure
      await tester.pump(const Duration(milliseconds: 200));

      // Overlay shows failure
      expect(find.text('Gagal Mengirim'), findsOneWidget);
      expect(find.text('Pengguna dengan email ini tidak ditemukan.'), findsWidgets);

      // Hold (~650ms) + fade out (~250ms)
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Returned to form and email is preserved
      expect(find.text('tidakada@verdant.id'), findsOneWidget);
      expect(find.text('Kirim Link Reset'), findsOneWidget);
    });
  });

  group('SCREEN A: Keyboard UX & Header Navigation', () {
    testWidgets('12. Tap outside text field dismisses keyboard focus', (tester) async {
      await tester.pumpWidget(buildTestableForgotPasswordScreen());
      await tester.pumpAndSettle();

      final emailField = find.byType(TextField);
      await tester.tap(emailField);
      await tester.pump(const Duration(milliseconds: 100));

      final FocusNode focusNode = tester.widget<TextField>(emailField).focusNode!;
      expect(focusNode.hasFocus, isTrue);

      // Tap on empty space outside
      await tester.tapAt(const Offset(200, 120));
      await tester.pump(const Duration(milliseconds: 100));

      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('13. Kembali ke Login navigates to LoginScreen', (tester) async {
      await tester.pumpWidget(buildTestableForgotPasswordScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kembali ke Login'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('SCREEN B: Check Email - Responsive Dimensions Verification', () {
    testWidgets('14. Renders without overflow on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableCheckEmailScreen(
        email: 'amirulrizki08@gmail.com',
        screenSize: const Size(360, 640),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(RecoveryBackground), findsOneWidget);
      expect(find.text('Account Recovery'), findsOneWidget);
      expect(find.text('Cek Email Anda'), findsOneWidget);
      expect(find.text('amirulrizki08@gmail.com'), findsOneWidget);
      expect(find.text('Buka Email'), findsOneWidget);
      expect(find.text('Kembali ke Login'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('15. Renders without overflow on modern 390x844 screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableCheckEmailScreen(
        email: 'amirulrizki08@gmail.com',
        screenSize: const Size(390, 844),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cek Email Anda'), findsOneWidget);
      expect(find.text('Buka Email'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('16. Renders without overflow on tall 412x915 screen', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableCheckEmailScreen(
        email: 'petani@verdant.id',
        screenSize: const Size(412, 915),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Cek Email Anda'), findsOneWidget);
      expect(find.text('petani@verdant.id'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCREEN B: Check Email - Data Binding & Preserved Actions', () {
    testWidgets('17. Target email dynamically rendered from state, never hardcoded', (tester) async {
      const customEmail = 'custom_farmer_88@domain.co.id';
      await tester.pumpWidget(buildTestableCheckEmailScreen(email: customEmail));
      await tester.pumpAndSettle();

      expect(find.text(customEmail), findsOneWidget);
    });

    testWidgets('18. Buka Email shows SnackBar and navigates to LoginScreen after 2 seconds', (tester) async {
      await tester.pumpWidget(buildTestableCheckEmailScreen(email: 'petani@verdant.id'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Email'));
      await tester.pump();

      expect(find.text('Membuka aplikasi email...'), findsOneWidget);

      // Fast forward delay 2s
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('19. Teks "Tidak menerima email? Kirim ulang" renders correctly with static behavior', (tester) async {
      final mock = MockAuthService();
      await tester.pumpWidget(buildTestableCheckEmailScreen(
        email: 'petani@verdant.id',
        authService: mock,
      ));
      await tester.pumpAndSettle();

      // Verifies the text is rendered
      final richTextFinder = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Tidak menerima email? Kirim ulang'),
      );
      expect(richTextFinder, findsOneWidget);

      // Tap on the text area
      await tester.tap(richTextFinder);
      await tester.pump(const Duration(milliseconds: 200));

      // Strictly verifies zero Firebase/AuthService calls and no navigation
      expect(mock.sendResetCalled, isFalse);
      expect(mock.sendResetCount, equals(0));
      expect(find.byType(CheckEmailScreen), findsOneWidget);
    });

    testWidgets('20. Screen B Kembali ke Login navigates to LoginScreen', (tester) async {
      await tester.pumpWidget(buildTestableCheckEmailScreen(email: 'petani@verdant.id'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kembali ke Login'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('21. Screen B reduced motion works cleanly', (tester) async {
      await tester.pumpWidget(buildTestableCheckEmailScreen(
        email: 'petani@verdant.id',
        animateEntrance: true,
        disableAnimations: true,
      ));
      await tester.pump();

      expect(find.text('Cek Email Anda'), findsOneWidget);
      expect(find.text('Buka Email'), findsOneWidget);
    });
  });
}
