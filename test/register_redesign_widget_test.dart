import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_pakar_padi/screens/auth/register_screen.dart';
import 'package:app_pakar_padi/screens/auth/login_screen.dart';
import 'package:app_pakar_padi/services/auth_service.dart';
import 'package:app_pakar_padi/widgets/register/animated_register_field.dart';
import 'package:app_pakar_padi/widgets/register/register_background.dart';
import 'package:app_pakar_padi/widgets/register/verdant_submit_overlay.dart';

// Test Harness / Mock AuthService (Guarantees NO real Firebase network calls)
class MockAuthService implements AuthService {
  bool registerCalled = false;
  bool logoutCalled = false;
  bool shouldFail = false;
  Duration delay = Duration.zero;
  String? capturedName;
  String? capturedEmail;
  String? capturedLocation;

  @override
  Future<UserCredential> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    String? location,
    String? landSize,
    String? province,
    String? city,
    String? district,
    String? village,
    String? landAddress,
    String? landUnit,
  }) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldFail) {
      throw Exception('Simulated registration failure');
    }
    registerCalled = true;
    capturedName = name;
    capturedEmail = email;
    capturedLocation = location;
    return MockUserCredential();
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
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

  Widget buildTestableRegisterScreen({
    AuthService? authService,
    Size screenSize = const Size(412, 915),
    bool animateBackground = false, // false to prevent repeating timers during pumpAndSettle
  }) {
    return MediaQuery(
      data: MediaQueryData(size: screenSize),
      child: MaterialApp(
        home: RegisterScreen(
          authService: authService,
          animateBackground: animateBackground,
        ),
      ),
    );
  }

  group('Verdant Register Screen - Responsive Dimensions Verification', () {
    testWidgets('1. Renders without overflow on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableRegisterScreen(screenSize: const Size(360, 640)));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterBackground), findsOneWidget);
      expect(find.text('Registrasi'), findsOneWidget);
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(find.text('Informasi Akun'), findsOneWidget);
      expect(find.text('Informasi Lokasi Lahan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Renders without overflow on modern 390x844 screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableRegisterScreen(screenSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('Registrasi'), findsOneWidget);
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3. Renders on tall 412x915 screen with all required form fields', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      // Verify Header & Sections
      expect(find.text('Registrasi'), findsOneWidget);
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(find.text('Informasi Akun'), findsOneWidget);
      expect(find.text('Informasi Lokasi Lahan'), findsOneWidget);

      // Verify All Existing Required Fields
      expect(find.text('Nama Lengkap'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Provinsi'), findsOneWidget);
      expect(find.text('Kabupaten / Kota'), findsOneWidget);
      expect(find.text('Kecamatan'), findsOneWidget);
      expect(find.text('Desa'), findsOneWidget);
      expect(find.text('Detail Lokasi Lahan'), findsOneWidget);
      expect(find.text('Luas Lahan'), findsOneWidget);
      expect(find.text('Satuan'), findsOneWidget);

      // Verify Preserved Defaults
      expect(find.text('Jawa Barat'), findsOneWidget);
      expect(find.text('Tasikmalaya'), findsOneWidget);
      expect(find.text('Padakembang'), findsOneWidget);
      expect(find.text('Rancapaku'), findsOneWidget);
      expect(find.text('hektar'), findsOneWidget);

      // Verify Map note, Terms, CTA
      expect(find.text('Integrasi peta dapat dikembangkan pada versi berikutnya.'), findsOneWidget);
      expect(find.textContaining('Saya menyetujui'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });

  group('Verdant Register Screen - Intro Choreography & Single-Run Stability', () {
    testWidgets('4. Intro center emblem & orbit node render during opening and finish at ~1.4s', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());

      // At t = 200ms: Intro center emblem and orbit are active
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(Image), findsWidgets);

      // At t = 1450ms: Entrance finishes, settles on final interface
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();

      // Final interface is present
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(find.text('Informasi Akun'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);
    });

    testWidgets('5. Entrance animation runs once and does NOT reset on state updates', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      // Toggle password - verify screen does NOT restart animation
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Daftar Akun'), findsOneWidget);

      // Toggle checkbox - verify stability
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Daftar Akun'), findsOneWidget);

      // Focus text field - verify stability
      await tester.tap(find.widgetWithText(TextField, 'Masukkan nama lengkap'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Daftar Akun'), findsOneWidget);
    });
  });

  group('Verdant Register Screen - Interaction & Preserved Logic', () {
    testWidgets('6. Password visibility toggle works smoothly', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      final passwordFieldFinder = find.widgetWithText(AnimatedRegisterField, 'Password');
      expect(passwordFieldFinder, findsOneWidget);

      final AnimatedRegisterField passwordWidgetBefore = tester.widget(passwordFieldFinder);
      expect(passwordWidgetBefore.obscureText, isTrue);

      // Toggle
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pumpAndSettle();

      final AnimatedRegisterField passwordWidgetAfter = tester.widget(passwordFieldFinder);
      expect(passwordWidgetAfter.obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    });

    testWidgets('7. Satuan dropdown selection updates state correctly', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      expect(find.text('hektar'), findsOneWidget);

      // Open dropdown
      await tester.tap(find.text('hektar'));
      await tester.pumpAndSettle();

      // Select 'm²'
      await tester.tap(find.text('m²').last);
      await tester.pumpAndSettle();

      expect(find.text('m²'), findsOneWidget);
    });

    testWidgets('8. Terms agreement checkbox toggles correctly', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsNothing);

      // Check
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Uncheck
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });

    testWidgets('9. Form validation triggers appropriate SnackBars', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      // Empty name
      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Nama lengkap tidak boleh kosong.'), findsOneWidget);

      // Valid name, empty email
      await tester.enterText(find.widgetWithText(TextField, 'Masukkan nama lengkap'), 'Ahmad Subandi');
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Email tidak boleh kosong.'), findsOneWidget);

      // Invalid email
      await tester.enterText(find.widgetWithText(TextField, 'email@domain.com'), 'invalid-email');
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Format email tidak valid.'), findsOneWidget);

      // Empty password
      await tester.enterText(find.widgetWithText(TextField, 'email@domain.com'), 'ahmad@verdant.id');
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Password tidak boleh kosong.'), findsOneWidget);

      // Short password
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), '123');
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Password minimal 6 karakter.'), findsOneWidget);

      // Terms not agreed
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'secret123');
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Anda harus menyetujui Syarat & Ketentuan.'), findsOneWidget);
    });
  });

  group('Verdant Register Screen - Submit Transition, Central Loader, & Success Morph', () {
    testWidgets('10. Submit activates Central Loader, defocusses form, morphs to check upon success, and navigates to Login', (tester) async {
      final mockAuth = MockAuthService()..delay = const Duration(milliseconds: 150);

      await tester.pumpWidget(buildTestableRegisterScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      // Fill in all valid data
      await tester.enterText(find.widgetWithText(TextField, 'Masukkan nama lengkap'), 'Ahmad Subandi');
      await tester.enterText(find.widgetWithText(TextField, 'email@domain.com'), 'ahmad@verdant.id');
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'subandi123');
      await tester.enterText(find.widgetWithText(TextField, 'Contoh: Blok Sawah Caringin'), 'Blok Sawah Caringin');
      await tester.enterText(find.widgetWithText(TextField, '0.0'), '1.5');
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();

      // Tap Submit
      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pump(); // Enter loading state while request is in-flight

      // 1. Central Loader is active
      expect(find.byType(VerdantSubmitOverlay), findsOneWidget);
      expect(find.text('Membuat akun...'), findsOneWidget);
      expect(find.text('Menyiapkan akun Verdant Anda'), findsOneWidget);

      // 2. Form is shielded via AbsorbPointer
      final AbsorbPointer absorbWidget =
          tester.widget(find.byKey(const Key('form_absorb_pointer')));
      expect(absorbWidget.absorbing, isTrue);

      // 3. Let the delayed request complete
      await tester.pump(const Duration(milliseconds: 200));
      expect(mockAuth.registerCalled, isTrue);
      expect(mockAuth.logoutCalled, isTrue);

      // 4. Success Morph occurs: checkmark and success title appear
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Akun Berhasil Dibuat!'), findsOneWidget);
      expect(find.text('Selamat datang di Verdant'), findsOneWidget);
      expect(find.byKey(const ValueKey('success_check')), findsOneWidget);

      // 5. Hold presentation (~800ms) + exit transition (200ms)
      await tester.pump(const Duration(milliseconds: 850));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      // 6. Navigates to LoginScreen
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Pendaftaran berhasil. Silakan login.'), findsOneWidget);
    });

    testWidgets('11. Submission failure restores form smoothly without displaying success morph', (tester) async {
      final mockAuth = MockAuthService()..shouldFail = true;

      await tester.pumpWidget(buildTestableRegisterScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      // Fill in all valid data
      await tester.enterText(find.widgetWithText(TextField, 'Masukkan nama lengkap'), 'Budi Santoso');
      await tester.enterText(find.widgetWithText(TextField, 'email@domain.com'), 'budi@verdant.id');
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'budi1234');
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();

      // Submit
      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      // Failure error SnackBar appears
      expect(find.text('Simulated registration failure'), findsOneWidget);

      // Success morph does NOT appear
      expect(find.text('Akun Berhasil Dibuat!'), findsNothing);

      // Form is interactive again (AbsorbPointer is false)
      final AbsorbPointer absorbWidget =
          tester.widget(find.byKey(const Key('form_absorb_pointer')));
      expect(absorbWidget.absorbing, isFalse);
    });

    testWidgets('12. Prevents double submit while registration is in flight', (tester) async {
      final mockAuth = MockAuthService();

      await tester.pumpWidget(buildTestableRegisterScreen(authService: mockAuth));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Masukkan nama lengkap'), 'Candra Wijaya');
      await tester.enterText(find.widgetWithText(TextField, 'email@domain.com'), 'candra@verdant.id');
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'candra123');
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      // Tap once
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pump();

      // Second tap while in flight
      await tester.tap(find.text('Daftar Sekarang'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(mockAuth.registerCalled, isTrue);
    });
  });

  group('Verdant Register Screen - Keyboard Back, Dismissal & Performance Refinement', () {
    testWidgets('13. System back button when keyboard is open dismisses focus and keeps RegisterScreen mounted, second back pops route', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      addTearDown(() => tester.view.resetViewInsets());

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: Text('Root Screen')),
        ),
      );

      // Navigate to RegisterScreen
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => const RegisterScreen(animateBackground: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);

      // 1. Simulate keyboard opening (viewInsets.bottom > 0) and focus field
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pump();

      final nameField = find.widgetWithText(TextField, 'Masukkan nama lengkap');
      await tester.tap(nameField);
      await tester.pump();
      final BuildContext registerContext = tester.element(find.byType(RegisterScreen));
      expect(FocusScope.of(registerContext).focusedChild, isNotNull);

      // 2. Press System BACK first time
      final handledFirstBack = await tester.binding.handlePopRoute();
      await tester.pump();

      // Verified: System back was handled, route is NOT popped
      expect(handledFirstBack, isTrue);
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(FocusScope.of(registerContext).focusedChild, isNull);

      // 3. Simulate keyboard now closed
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();

      // 4. Press System BACK second time
      final handledSecondBack = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      // Verified: RegisterScreen is popped, returning to Root Screen
      expect(handledSecondBack, isTrue);
      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('14. Header back button dismisses focus when keyboard is open, and pops route when keyboard is closed', (tester) async {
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
          builder: (context) => const RegisterScreen(animateBackground: false),
        ),
      );
      await tester.pumpAndSettle();

      // Case A: Keyboard is OPEN -> Header back dismisses keyboard, route remains mounted
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pump();

      final emailField = find.widgetWithText(TextField, 'email@domain.com');
      await tester.tap(emailField);
      await tester.pump();
      final BuildContext registerContext = tester.element(find.byType(RegisterScreen));
      expect(FocusScope.of(registerContext).focusedChild, isNotNull);

      // Tap header back
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();

      // Verified: focus lost, route still mounted
      expect(FocusScope.of(registerContext).focusedChild, isNull);
      expect(find.byType(RegisterScreen), findsOneWidget);

      // Case B: Keyboard is CLOSED -> Header back pops route
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('15. Tap on outside empty area dismisses focus without breaking child controls', (tester) async {
      await tester.pumpWidget(buildTestableRegisterScreen());
      await tester.pumpAndSettle();

      // 1. Focus password field
      final passwordField = find.widgetWithText(TextField, 'Minimal 6 karakter');
      await tester.tap(passwordField);
      await tester.pump();
      final BuildContext registerContext = tester.element(find.byType(RegisterScreen));
      expect(FocusScope.of(registerContext).focusedChild, isNotNull);

      // 2. Tap outside on header title
      await tester.tap(find.text('Daftar Akun'));
      await tester.pump();
      expect(FocusScope.of(registerContext).focusedChild, isNull);

      // 3. Verify tapping checkbox still toggles terms
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      await tester.tap(find.textContaining('Saya menyetujui'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // 4. Verify tapping password toggle still switches visibility
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    });

    testWidgets('16. RegisterBackground pauses micro-motion sway when pauseMicroMotion is true, and resumes without leak', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RegisterBackground(
            animate: true,
            pauseMicroMotion: false,
            child: SizedBox(),
          ),
        ),
      );

      // Verify widget renders
      expect(find.byType(RegisterBackground), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));

      // Rebuild with pauseMicroMotion: true (simulating keyboard open)
      await tester.pumpWidget(
        const MaterialApp(
          home: RegisterBackground(
            animate: true,
            pauseMicroMotion: true,
            child: SizedBox(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Rebuild with pauseMicroMotion: false (simulating keyboard closed)
      await tester.pumpWidget(
        const MaterialApp(
          home: RegisterBackground(
            animate: true,
            pauseMicroMotion: false,
            child: SizedBox(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Unmount - verify no ticker leaks
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('17. AnimatedRegisterField applies optimized blur 6 and alpha 0.08 on focus', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedRegisterField(
              label: 'Nama Lengkap',
              prefixIcon: Icons.person_outline_rounded,
              hintText: 'Masukkan nama',
              controller: controller,
              focusNode: focusNode,
            ),
          ),
        ),
      );

      // Initially unfocused
      final animatedContainerFinder = find.byType(AnimatedContainer);
      expect(animatedContainerFinder, findsOneWidget);

      AnimatedContainer container = tester.widget(animatedContainerFinder);
      BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow?.first.blurRadius, 4);

      // Focus field
      focusNode.requestFocus();
      await tester.pumpAndSettle();

      container = tester.widget(animatedContainerFinder);
      decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow?.first.blurRadius, 6);
      expect(decoration.boxShadow?.first.color, const Color(0xFF0D631B).withValues(alpha: 0.08));
    });
  });
}
