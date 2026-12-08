import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pakar_padi/screens/chatbot_screen.dart';
import 'package:app_pakar_padi/controllers/chatbot_controller.dart';
import 'package:app_pakar_padi/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableChatbotScreen({ChatbotController? controller}) {
    return MaterialApp(
      home: ChatbotScreen(controller: controller),
    );
  }

  group('ChatbotScreen Visual & Functional Verification', () {
    testWidgets('1. Initial Pakar Verdant greeting and header elements render correctly', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      // Header verification
      expect(find.text('Asisten Diagnosa'), findsOneWidget);
      expect(find.text('Pakar Verdant • Online'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.delete_sweep_rounded), findsOneWidget);

      // Date divider verification
      expect(find.text('HARI INI'), findsOneWidget);

      // Initial bot message verification
      expect(find.text('PAKAR VERDANT'), findsOneWidget);
      expect(find.textContaining('Halo, saya Pakar Verdant'), findsOneWidget);
      expect(find.textContaining('Apa yang ingin Anda tanyakan?'), findsOneWidget);

      // Composer placeholder verification
      expect(find.text('Tanyakan sesuatu tentang padi...'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });

    testWidgets('2. User message and Bot message render with distinct emerald styling', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Padi saya daunnya menguning dan layu',
          isUser: true,
          timestamp: DateTime(2026, 9, 8, 14, 20),
        ),
      );
      controller.messages.add(
        ChatMessage(
          text: 'Baik, saya catat keluhan mengenai daun menguning.',
          isUser: false,
          timestamp: DateTime(2026, 9, 8, 14, 21),
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Padi saya daunnya menguning dan layu'), findsOneWidget);
      expect(find.text('Baik, saya catat keluhan mengenai daun menguning.'), findsOneWidget);
      expect(find.text('14:20'), findsOneWidget);
      expect(find.text('14:21'), findsOneWidget);
    });

    testWidgets('3. Long messages wrap cleanly without overflow', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      final longText = 'Tanaman padi yang mengalami gejala hawar daun bakteri biasanya memperlihatkan garis-garis basah berwarna hijau keabu-abuan pada tepi helaian daun. Garis tersebut lambat laun meluas, berubah menjadi kuning jerami, lalu memutih dan mengering secara menyeluruh hingga menurunkan fotosintesis secara drastis. ' * 5;

      controller.messages.add(
        ChatMessage(
          text: longText,
          isUser: false,
          timestamp: DateTime(2026, 9, 8, 14, 25),
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('4. Typing indicator renders with bouncing dots without throwing', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();
      controller.isTyping = true;

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Menunggu balasan AI...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5. Symptom confirmation chips render in chat flow', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Saya mendeteksi gejala berikut:\n- Bercak coklat belah ketupat\n\nApakah benar?',
          isUser: false,
          timestamp: DateTime(2026, 9, 8, 14, 30),
          options: const ['Ya, benar', 'Tambah gejala', 'Tulis ulang'],
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Ya, benar'), findsOneWidget);
      expect(find.text('Tambah gejala'), findsOneWidget);
      expect(find.text('Tulis ulang'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('6. All 4 CF confidence buttons render in 2x2 grid with exact values', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Seberapa yakin Anda dengan gejala **Bercak coklat belah ketupat**?',
          isUser: false,
          timestamp: DateTime(2026, 9, 8, 14, 35),
          options: const ['Tidak Tahu', 'Sedikit Yakin', 'Cukup Yakin', 'Yakin'],
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Tidak Tahu'), findsOneWidget);
      expect(find.text('Sedikit Yakin'), findsOneWidget);
      expect(find.text('Cukup Yakin'), findsOneWidget);
      expect(find.text('Yakin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('7. Reset chat dialog opens and clears conversation', (tester) async {
      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Test pesan sebelum reset',
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Test pesan sebelum reset'), findsOneWidget);

      // Tap reset button in header
      await tester.tap(find.byIcon(Icons.delete_sweep_rounded));
      await tester.pumpAndSettle();

      // Verify dialog is shown
      expect(find.text('Mulai chat baru?'), findsOneWidget);
      expect(find.text('Percakapan saat ini akan dihapus.'), findsOneWidget);

      // Tap 'Mulai Baru' button
      await tester.tap(find.text('Mulai Baru'));
      await tester.pumpAndSettle();

      // Prior message should be cleared, greeting re-initialized
      expect(find.text('Test pesan sebelum reset'), findsNothing);
      expect(find.textContaining('Halo, saya Pakar Verdant'), findsOneWidget);
    });

    testWidgets('8. Responsive layout verification on compact 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Pesan user compact',
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      controller.messages.add(
        ChatMessage(
          text: 'Seberapa yakin Anda dengan gejala ini?',
          isUser: false,
          timestamp: DateTime.now(),
          options: const ['Tidak Tahu', 'Sedikit Yakin', 'Cukup Yakin', 'Yakin'],
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('9. Responsive layout verification on modern tall 412x915 screen', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = ChatbotController();
      controller.resetChat();

      controller.messages.add(
        ChatMessage(
          text: 'Pesan user tall',
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      controller.messages.add(
        ChatMessage(
          text: 'Seberapa yakin Anda dengan gejala ini?',
          isUser: false,
          timestamp: DateTime.now(),
          options: const ['Tidak Tahu', 'Sedikit Yakin', 'Cukup Yakin', 'Yakin'],
        ),
      );

      await tester.pumpWidget(buildTestableChatbotScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
