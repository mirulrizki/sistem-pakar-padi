import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../controllers/chatbot_controller.dart';
import 'result_screen.dart';

/// Redesigned Chatbot / Asisten Diagnosa Screen.
/// Strictly follows Verdant Agricultural Design Language:
/// - Clean off-white surface (#F8FAF7)
/// - Subtle botanical watermark decoration (rice leaves & panicle at 0.03-0.05 opacity)
/// - Header with circular back button, live status dot, "Asisten Diagnosa", reset chat, and Pakar avatar
/// - "HARI INI" minimal date divider capsule
/// - Bot message bubble: avatar on the left, "PAKAR VERDANT" green tag, crisp white container,
///   integrated bottom-right timestamp, and adaptive CF options / action chips
/// - User message bubble: Verdant emerald (#0D631B), white text, right-aligned, translucent timestamp
/// - Premium 3-dot pulse bouncing typing indicator
/// - Modern capsule composer with '+' placeholder, hint text, and emerald circular send button
/// - 100% preservation of all existing diagnosis logic, CF calculation, and navigation flow
class ChatbotScreen extends StatefulWidget {
  final ChatbotController? controller;

  const ChatbotScreen({super.key, this.controller});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  late final ChatbotController _controller;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ChatbotController();
    _controller.addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});

    // Auto scroll to bottom
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }

    if (_controller.currentStep == ChatStep.hasil &&
        _controller.finalResult != null &&
        !_controller.hasNavigatedToResult) {
      _controller.hasNavigatedToResult = true;
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              result: _controller.finalResult!,
              method: 'Chatbot',
            ),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            // Custom Verdant Header
            _buildHeader(context),

            // Chat Content with Subtle Botanical Background
            Expanded(
              child: Stack(
                children: [
                  // Subtle botanical background watermark (opacity 0.03-0.05)
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: _BotanicalChatBackgroundPainter(),
                    ),
                  ),

                  // Scrollable conversation area
                  ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 20.0,
                    ),
                    itemCount: _controller.messages.length +
                        1 +
                        (_controller.isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildTimeline();
                      }

                      if (index == _controller.messages.length + 1) {
                        return const _TypingDotsIndicator();
                      }

                      final msg = _controller.messages[index - 1];
                      final timeStr =
                          "${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}";

                      if (msg.isUser) {
                        return _ChatBubbleUser(
                          message: msg.text,
                          time: timeStr,
                        );
                      } else {
                        return _ChatBubbleBot(
                          message: msg.text,
                          time: timeStr,
                          options: msg.options,
                          onOptionSelected: (opt) {
                            if (!_controller.isTyping) {
                              _controller.handleUserMessage(opt);
                            }
                          },
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            // Bottom Input Composer
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 22),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6.5),
        decoration: BoxDecoration(
          color: const Color(0xFFE8ECE9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'HARI INI',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 11.5,
            color: Color(0xFF455247),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(
            color: Color(0xFFE9EFEA),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Row(
            children: [
              // Circular Back Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE2E7E3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: Color(0xFF0D631B),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title and Online Status (Static Visual Only)
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Asisten Diagnosa',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Color(0xFF141A15),
                      ),
                    ),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        SizedBox(
                          width: 7,
                          height: 7,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF0D631B),
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Pakar Verdant • Online',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Color(0xFF5E6B61),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Mulai Chat Baru / Clear Button (Existing Logic)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showResetDialog(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE2E7E3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.delete_sweep_rounded,
                      size: 20,
                      color: Color(0xFF0D631B),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Pakar Badge Icon
              _buildPakarAvatar(size: 40),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Mulai chat baru?',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF141A15),
            ),
          ),
          content: const Text(
            'Percakapan saat ini akan dihapus.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF5E6B61),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFF5E6B61),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () {
                _controller.resetChat();
                Navigator.of(context).pop();
              },
              child: const Text(
                'Mulai Baru',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(
            color: Color(0xFFE9EFEA),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Plus / Attachment Placeholder Button (No New Upload Feature)
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6F3),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE2E7E3),
                width: 1.2,
              ),
            ),
            child: const Icon(
              Icons.add_rounded,
              color: Color(0xFF5E6B61),
              size: 22,
            ),
          ),
          const SizedBox(width: 10),

          // Text Input Capsule
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFE5ECE6),
                  width: 1.0,
                ),
              ),
              child: TextField(
                controller: _textController,
                readOnly: _controller.isTyping,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  color: Color(0xFF141A15),
                ),
                decoration: InputDecoration(
                  hintText: _controller.isTyping
                      ? 'Menunggu balasan AI...'
                      : (_controller.currentStep == ChatStep.konfirmasi
                          ? 'Pilih opsi atau tulis respon...'
                          : (_controller.currentStep == ChatStep.inputConfidence
                              ? 'Pilih tingkat keyakinan...'
                              : 'Tanyakan sesuatu tentang padi...')),
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    color: Color(0xFF8A938C),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty && !_controller.isTyping) {
                    _controller.handleUserMessage(val);
                    _textController.clear();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Emerald Send Button
          Material(
            color: _controller.isTyping
                ? const Color(0xFFB0BEB3)
                : const Color(0xFF0D631B),
            shape: const CircleBorder(),
            elevation: _controller.isTyping ? 0 : 2,
            shadowColor: const Color(0xFF0D631B).withValues(alpha: 0.3),
            child: InkWell(
              onTap: () {
                if (_textController.text.trim().isNotEmpty &&
                    !_controller.isTyping) {
                  _controller.handleUserMessage(_textController.text);
                  _textController.clear();
                }
              },
              borderRadius: BorderRadius.circular(24),
              child: const Padding(
                padding: EdgeInsets.all(11.0),
                child: Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper method to build a consistent avatar for Pakar Verdant
Widget _buildPakarAvatar({double size = 36}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFFE8F5E9),
      border: Border.all(
        color: const Color(0xFFC8E6C9),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0D631B).withValues(alpha: 0.08),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Icon(
      Icons.psychology_alt_rounded,
      size: size * 0.58,
      color: const Color(0xFF0D631B),
    ),
  );
}

/// Bot Message Bubble with avatar, green sender tag, crisp white container, and interactive options
class _ChatBubbleBot extends StatelessWidget {
  final String message;
  final String time;
  final List<String>? options;
  final Function(String)? onOptionSelected;

  const _ChatBubbleBot({
    required this.message,
    required this.time,
    this.options,
    this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar Pakar Verdant on the left
          _buildPakarAvatar(size: 34),
          const SizedBox(width: 10),

          // Bubble Content Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sender Label
                const Padding(
                  padding: EdgeInsets.only(left: 2, bottom: 6),
                  child: Text(
                    'PAKAR VERDANT',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: Color(0xFF0D631B),
                      letterSpacing: 0.6,
                    ),
                  ),
                ),

                // Main Bubble Container
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(22),
                    ),
                    border: Border.all(
                      color: const Color(0xFFE5ECE6),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Formatted text
                      _buildFormattedText(message),

                      // Interactive Options (if any)
                      if (options != null && options!.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildOptionsSection(context, options!),
                      ],

                      const SizedBox(height: 8),

                      // Timestamp at bottom right
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          time,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF8A938C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsSection(BuildContext context, List<String> opts) {
    // Check if this is the 4 CF User confidence choices
    final bool isConfidenceChoice = opts.length == 4 &&
        opts.contains('Tidak Tahu') &&
        opts.contains('Sedikit Yakin') &&
        opts.contains('Cukup Yakin') &&
        opts.contains('Yakin');

    if (isConfidenceChoice) {
      return LayoutBuilder(
        builder: (context, constraints) {
          const double gap = 8.0;
          const double buttonHeight = 38.0;

          // Adaptive: 2 columns for narrow/standard mobile screens, 4 columns for wide
          final bool isWide = constraints.maxWidth >= 460;
          final double buttonWidth = isWide
              ? (constraints.maxWidth - (3 * gap)) / 4
              : (constraints.maxWidth - gap) / 2;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: opts.map((opt) {
              return SizedBox(
                width: buttonWidth,
                height: buttonHeight,
                child: _buildConfidenceButton(opt),
              );
            }).toList(),
          );
        },
      );
    }

    // General options (Confirmation: "Ya, benar", "Tambah gejala", "Tulis ulang", or Clarification)
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: opts.map((opt) => _buildGeneralOptionChip(opt)).toList(),
    );
  }

  Widget _buildConfidenceButton(String label) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onOptionSelected?.call(label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAF8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF0D631B).withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(26, 28, 28, 0.02),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D631B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralOptionChip(String text) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onOptionSelected?.call(text),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8.5),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAF8),
            border: Border.all(
              color: const Color(0xFF0D631B).withValues(alpha: 0.35),
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D631B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedText(String text) {
    List<TextSpan> spans = [];
    final parts = text.split('**');
    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 1) {
        spans.add(
          TextSpan(
            text: parts[i],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF141A15),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: parts[i],
            style: const TextStyle(color: Color(0xFF141A15)),
          ),
        );
      }
    }

    return Text.rich(
      TextSpan(
        style: const TextStyle(fontFamily: 'Inter', fontSize: 14, height: 1.5),
        children: spans,
      ),
    );
  }
}

/// User Message Bubble in Verdant Emerald Green (#0D631B)
class _ChatBubbleUser extends StatelessWidget {
  final String message;
  final String time;

  const _ChatBubbleUser({required this.message, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0D631B), // Verdant Emerald Green
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(6),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D631B).withValues(alpha: 0.20),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 1.45,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  time,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 3-Dot Smooth Pulse Bouncing Typing Indicator
class _TypingDotsIndicator extends StatefulWidget {
  const _TypingDotsIndicator();

  @override
  State<_TypingDotsIndicator> createState() => _TypingDotsIndicatorState();
}

class _TypingDotsIndicatorState extends State<_TypingDotsIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPakarAvatar(size: 34),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(
                color: const Color(0xFFE5ECE6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) {
                    final delay = index * 0.2;
                    final progress = (_controller.value - delay) % 1.0;
                    final double bounce = math.sin(progress * math.pi);
                    final double opacity = (progress > 0.0 && progress < 0.8)
                        ? 0.4 + (bounce * 0.6)
                        : 0.4;

                    return Container(
                      margin: EdgeInsets.only(
                        right: index < 2 ? 6 : 0,
                        bottom: (bounce > 0 ? bounce * 4 : 0),
                      ),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0D631B).withValues(
                          alpha: opacity.clamp(0.2, 1.0),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Very Subtle Botanical Background Watermark (0.03 - 0.05 opacity)
class _BotanicalChatBackgroundPainter extends CustomPainter {
  const _BotanicalChatBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0D631B).withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = const Color(0xFF0D631B).withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;

    // 1. Top Right: Rice leaves & panicle
    final path1 = Path()
      ..moveTo(size.width, 30)
      ..quadraticBezierTo(size.width - 70, 70, size.width - 120, 150)
      ..quadraticBezierTo(size.width - 60, 100, size.width - 15, 80)
      ..close();
    canvas.drawPath(path1, fillPaint);
    canvas.drawPath(path1, paint);

    final path2 = Path()
      ..moveTo(size.width, 90)
      ..quadraticBezierTo(size.width - 50, 140, size.width - 85, 230)
      ..quadraticBezierTo(size.width - 35, 170, size.width, 150)
      ..close();
    canvas.drawPath(path2, fillPaint);
    canvas.drawPath(path2, paint);

    // Grains on the panicle
    for (int i = 0; i < 5; i++) {
      final center = Offset(size.width - 85 - (i * 10), 160 + (i * 16));
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 7, height: 14),
        fillPaint,
      );
    }

    // 2. Bottom Left: Gentle rice stalks and contours
    final botPath1 = Path()
      ..moveTo(0, size.height - 180)
      ..quadraticBezierTo(80, size.height - 140, 150, size.height - 70)
      ..quadraticBezierTo(90, size.height - 85, 0, size.height - 105)
      ..close();
    canvas.drawPath(botPath1, fillPaint);
    canvas.drawPath(botPath1, paint);

    final botPath2 = Path()
      ..moveTo(0, size.height - 90)
      ..quadraticBezierTo(110, size.height - 90, 200, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(botPath2, fillPaint);

    final botStalk = Path()
      ..moveTo(0, size.height - 35)
      ..quadraticBezierTo(65, size.height - 110, 105, size.height - 200)
      ..quadraticBezierTo(70, size.height - 130, 0, size.height - 75)
      ..close();
    canvas.drawPath(botStalk, fillPaint);
    canvas.drawPath(botStalk, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
