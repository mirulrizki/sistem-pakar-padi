import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/history_service.dart';
import 'history_detail_screen.dart';

/// Screen Riwayat Diagnosa
///
/// Implements the "Verdant Deep Emerald & Rice Gold" presentation redesign.
/// Strictly preserves dynamic data from [HistoryService], snapshot immutability,
/// newest-first chronological ordering, and navigation to [HistoryDetailScreen].
/// Excludes artificial categories, search/filter controls, and invented empty CTAs.
class HistoryScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  final HistoryService? historyService;

  const HistoryScreen({
    super.key,
    this.onNavigate,
    this.historyService,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  HistoryService get _service => widget.historyService ?? HistoryService();

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _entranceController.forward();
    _service.fetchHistoryFromFirestore();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget body = Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      body: Column(
        children: [
          // Pinned Deep Emerald Header with Rice Stalk & Botanical Motif
          _buildPinnedHeader(context),

          // Scrollable Content Canvas
          Expanded(
            child: ListenableBuilder(
              listenable: _service,
              builder: (context, _) {
                final historyList = _service.history;
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Section Header with Rice Gold Accent Bar
                      _buildSectionHeader(),
                      const SizedBox(height: 20),

                      // History List or Empty State
                      if (historyList.isEmpty)
                        _buildEmptyState()
                      else
                        ...historyList.map((item) {
                          final cf = item.result.certaintyFactor;
                          final formattedPercentage = '${(cf * 100).toInt()}%';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: _HistoryCard(
                              item: item,
                              dateText: _formatDate(item.date),
                              title: item.result.diseaseName,
                              probability: formattedPercentage,
                              historyService: _service,
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (!reduceMotion) {
      body = FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: body,
        ),
      );
    }

    return body;
  }

  Widget _buildPinnedHeader(BuildContext context) {
    return ClipPath(
      clipper: _HeaderWaveClipper(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF041A08),
              Color(0xFF063A1A),
              Color(0xFF094B1B),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Lightweight Canvas Rice Stalk & Botanical Foliage
            Positioned.fill(
              child: CustomPaint(
                painter: _RiceStalkHeaderPainter(),
              ),
            ),

            // Top Bar Content
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.eco_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Riwayat Diagnosa',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Sistem Pakar Tanaman Padi',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: Color(0xFFD5E8D8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => widget.onNavigate?.call(3),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.25),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/user_avatar.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 4.5,
          decoration: BoxDecoration(
            color: const Color(0xFFFBC02D),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Hasil Diagnosa',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w800,
            fontSize: 26,
            color: Color(0xFF0A3818),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Lacak kesehatan tanaman padi Anda dari waktu ke waktu.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Color(0xFF4A584D),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2E7E2).withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.04),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFDEF2E1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.history_edu,
                  size: 38,
                  color: Color(0xFF0D631B),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum ada riwayat diagnosa',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF142018),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Lacak kesehatan tanaman padi Anda dari waktu ke waktu.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: Color(0xFF5A665D),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day $month $year • $hour:$minute';
  }
}

class _HistoryCard extends StatelessWidget {
  final DiagnosisHistory item;
  final String dateText;
  final String title;
  final String probability;
  final HistoryService? historyService;

  const _HistoryCard({
    required this.item,
    required this.dateText,
    required this.title,
    required this.probability,
    this.historyService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2E7E2).withValues(alpha: 0.8),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.05),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () async {
            final deleted = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryDetailScreen(
                  history: item,
                  historyService: historyService,
                ),
              ),
            );

            if (deleted == true && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: const [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Riwayat diagnosa berhasil dihapus.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF0D631B),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Content Row: Info Column + Thumbnail
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left info column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date & Time
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: Color(0xFF2E7D32),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  dateText,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12.5,
                                    color: Color(0xFF4A584D),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Disease Title
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: Color(0xFF142018),
                              letterSpacing: -0.3,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),

                          // Badges Row
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Method Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDEF2E1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item.diagnosisMethod == 'Foto'
                                          ? Icons.camera_alt_outlined
                                          : (item.diagnosisMethod == 'Chatbot'
                                              ? Icons.chat_bubble_outline_rounded
                                              : Icons.assignment_outlined),
                                      size: 13,
                                      color: const Color(0xFF0D631B),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      item.diagnosisMethod,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                        color: Color(0xFF0D631B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Certainty Factor Badge (Rice Gold - NO "Probabilitas")
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFFDE68A),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 14,
                                      color: Color(0xFF854D0E),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      probability,
                                      style: const TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: Color(0xFF78350F),
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    const Text(
                                      'Tingkat Keyakinan',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 9.5,
                                        color: Color(0xFF854D0E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Right Thumbnail (Snapshot First)
                    SizedBox(
                      width: 88,
                      height: 88,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _buildThumbnail(item.result),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color.fromRGBO(0, 0, 0, 0.12),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.search_rounded,
                                size: 13,
                                color: Color(0xFF78350F),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Separator Line
                Container(
                  height: 1,
                  color: const Color(0xFFEEF2EE),
                ),
                const SizedBox(height: 12),

                // Bottom Footer: Leaf caption and "Lihat Detail" affordance
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: const [
                          Icon(
                            Icons.eco_rounded,
                            size: 15,
                            color: Color(0xFF2E7D32),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Deteksi penyakit pada tanaman padi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                color: Color(0xFF5A665D),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Lihat Detail',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: Color(0xFF0D631B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFFDEF2E1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Color(0xFF0D631B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(DiagnosisResult result) {
    if (result.diseaseImageAsset != null &&
        result.diseaseImageAsset!.trim().isNotEmpty) {
      return Image.asset(
        result.diseaseImageAsset!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildGenericBotanicalThumbnail(),
      );
    } else if (result.diseaseImageUrl != null &&
        result.diseaseImageUrl!.trim().isNotEmpty) {
      return Image.network(
        result.diseaseImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildGenericBotanicalThumbnail(),
      );
    } else {
      return _buildGenericBotanicalThumbnail();
    }
  }

  Widget _buildGenericBotanicalThumbnail() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8F5E9),
            Color(0xFFC8E6C9),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.eco_rounded,
          size: 38,
          color: const Color(0xFF0D631B).withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _HeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 18);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height,
      size.width,
      size.height - 18,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _RiceStalkHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Left foliage silhouettes
    final leafPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF166832).withValues(alpha: 0.25);

    final leafStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFF268D44).withValues(alpha: 0.30);

    final leaf1 = Path();
    leaf1.moveTo(-10, size.height * 0.15);
    leaf1.quadraticBezierTo(
      size.width * 0.20,
      size.height * 0.20,
      size.width * 0.26,
      size.height * 0.35,
    );
    leaf1.quadraticBezierTo(
      size.width * 0.10,
      size.height * 0.45,
      -10,
      size.height * 0.40,
    );
    leaf1.close();
    canvas.drawPath(leaf1, leafPaint);
    canvas.drawPath(leaf1, leafStroke);

    final leaf2 = Path();
    leaf2.moveTo(-10, size.height * 0.40);
    leaf2.quadraticBezierTo(
      size.width * 0.16,
      size.height * 0.48,
      size.width * 0.22,
      size.height * 0.65,
    );
    leaf2.quadraticBezierTo(
      size.width * 0.06,
      size.height * 0.70,
      -10,
      size.height * 0.62,
    );
    leaf2.close();
    canvas.drawPath(leaf2, leafPaint);
    canvas.drawPath(leaf2, leafStroke);

    // 2. Right Rice Stalk Cluster (Golden Rice Panicle)
    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF22783B).withValues(alpha: 0.55);

    final grainFill = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFFBC02D).withValues(alpha: 0.85);

    final grainStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFFE5A81A).withValues(alpha: 0.95);

    final stemPath = Path();
    stemPath.moveTo(size.width + 10, -5);
    stemPath.quadraticBezierTo(
      size.width * 0.82,
      size.height * 0.18,
      size.width * 0.70,
      size.height * 0.50,
    );
    canvas.drawPath(stemPath, stemPaint);

    final grains = [
      Offset(size.width * 0.92, size.height * 0.06),
      Offset(size.width * 0.88, size.height * 0.12),
      Offset(size.width * 0.84, size.height * 0.10),
      Offset(size.width * 0.82, size.height * 0.19),
      Offset(size.width * 0.78, size.height * 0.17),
      Offset(size.width * 0.77, size.height * 0.27),
      Offset(size.width * 0.73, size.height * 0.26),
      Offset(size.width * 0.74, size.height * 0.36),
      Offset(size.width * 0.69, size.height * 0.38),
      Offset(size.width * 0.71, size.height * 0.46),
      Offset(size.width * 0.67, size.height * 0.50),
    ];

    for (int i = 0; i < grains.length; i++) {
      final center = grains[i];
      final angle = (i % 2 == 0) ? -0.45 : 0.45;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final grainRect = Rect.fromCenter(
        center: Offset.zero,
        width: 14,
        height: 7,
      );
      canvas.drawOval(grainRect, grainFill);
      canvas.drawOval(grainRect, grainStroke);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
