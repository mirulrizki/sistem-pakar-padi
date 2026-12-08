import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/screens/landing_screen.dart';
import 'package:app_pakar_padi/screens/auth/register_screen.dart';
import 'package:app_pakar_padi/screens/auth/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableLandingScreen({
    Size screenSize = const Size(412, 915),
    bool animate = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(size: screenSize),
      child: MaterialApp(
        home: LandingScreen(animate: animate),
      ),
    );
  }

  group('Verdant Landing Screen - Responsive Dimensions & Overflow Verification', () {
    testWidgets('1. Renders without overflow on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLandingScreen(screenSize: const Size(360, 640)));
      await tester.pumpAndSettle();

      expect(find.text('Sistem Pakar\nPadi Unggul'), findsOneWidget);
      expect(find.text('Solusi cerdas untuk diagnosa penyakit padi yang cepat dan akurat.'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Renders without overflow on modern 390x844 screen', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLandingScreen(screenSize: const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('Sistem Pakar\nPadi Unggul'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3. Renders on tall 412x915 screen with comfortable layout and no overflow', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestableLandingScreen(screenSize: const Size(412, 915)));
      await tester.pumpAndSettle();

      expect(find.text('Sistem Pakar\nPadi Unggul'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Verdant Landing Screen - Visual Elements & Asset Verification', () {
    testWidgets('4. Renders 3D hero image with correct asset path and valid decoding', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen());
      await tester.pumpAndSettle();

      final heroImageFinder = find.byType(Image);
      expect(heroImageFinder, findsOneWidget);

      final Image heroImage = tester.widget(heroImageFinder);
      expect(heroImage.image, isA<AssetImage>());

      final AssetImage assetImage = heroImage.image as AssetImage;
      expect(assetImage.assetName, 'assets/landing/landing_hero_3d.png');
      expect(tester.takeException(), isNull);
    });

    testWidgets('5. Renders required headline and subtitle typography', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen());
      await tester.pumpAndSettle();

      expect(find.text('Sistem Pakar\nPadi Unggul'), findsOneWidget);
      expect(find.text('Solusi cerdas untuk diagnosa penyakit padi yang cepat dan akurat.'), findsOneWidget);
    });
  });

  group('Verdant Landing Screen - Animation Lifecycle & Reduced Motion', () {
    testWidgets('6. Staged entrance reaches final state within timeline', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen(animate: true));

      // At t = 100ms: animation in progress
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(LandingScreen), findsOneWidget);

      // At t = 1100ms: entrance finishes
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
    });

    testWidgets('7. Reduced motion disables entrance animation immediately', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: LandingScreen(animate: true),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
    });

    testWidgets('8. No ticker leak when unmounting', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen(animate: true));
      await tester.pump(const Duration(milliseconds: 200));

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      expect(tester.takeException(), isNull);
    });
  });

  group('Verdant Landing Screen - Navigation & Rapid Double Tap Guard', () {
    testWidgets('9. Primary CTA navigates to RegisterScreen once', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen());
      await tester.pumpAndSettle();

      final primaryCta = find.text('Daftar Sekarang');
      expect(primaryCta, findsOneWidget);

      await tester.tap(primaryCta);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Should find RegisterScreen
      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('10. Secondary CTA navigates to LoginScreen once', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen());
      await tester.pumpAndSettle();

      final secondaryCta = find.text('Masuk ke Akun');
      expect(secondaryCta, findsOneWidget);

      await tester.tap(secondaryCta);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Should find LoginScreen
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('11. Rapid double tap on Primary CTA does NOT push route twice', (tester) async {
      await tester.pumpWidget(buildTestableLandingScreen());
      await tester.pumpAndSettle();

      final primaryCta = find.text('Daftar Sekarang');
      await tester.tap(primaryCta);
      // Immediate second tap before transition finishes
      await tester.tap(primaryCta, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Exactly one RegisterScreen pushed
      expect(find.byType(RegisterScreen), findsOneWidget);
    });
  });
}
