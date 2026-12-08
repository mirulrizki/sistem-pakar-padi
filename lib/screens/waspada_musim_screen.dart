import 'package:flutter/material.dart';

class WaspadaInfo {
  final String title;
  final String category;
  final String description;
  final String detail;
  final List<String> advice;
  final String type; // 'Hama', 'Penyakit', 'Perawatan'
  final IconData icon;
  final Color color;
  final Color bgColor;

  WaspadaInfo({
    required this.title,
    required this.category,
    required this.description,
    required this.detail,
    required this.advice,
    required this.type,
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}

class WaspadaMusimScreen extends StatefulWidget {
  const WaspadaMusimScreen({super.key});

  @override
  State<WaspadaMusimScreen> createState() => _WaspadaMusimScreenState();
}

class _WaspadaMusimScreenState extends State<WaspadaMusimScreen> {
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Hama', 'Penyakit', 'Perawatan'];

  final List<WaspadaInfo> _allData = [
    WaspadaInfo(
      title: 'Wereng Batang Cokelat',
      category: 'Peringatan Hama',
      description: 'Peningkatan kasus 15% di wilayah Jawa Barat.',
      detail:
          'Terjadi peningkatan kasus wereng batang cokelat pada beberapa wilayah pertanian. Petani disarankan memeriksa bagian pangkal batang dan daun secara berkala.',
      advice: [
        'Periksa tanaman pada pagi atau sore hari.',
        'Bersihkan gulma di sekitar area sawah.',
        'Hindari penggunaan pupuk nitrogen berlebihan.',
        'Lakukan pengendalian hama sesuai anjuran penyuluh pertanian.',
      ],
      type: 'Hama',
      icon: Icons.coronavirus,
      color: const Color(0xFFBA1A1A),
      bgColor: const Color(0xFFFFDAD6),
    ),
    WaspadaInfo(
      title: 'Pengendalian Wereng Hijau',
      category: 'Peringatan Hama',
      description:
          'Bersihkan gulma pematang dan pantau serangga pembawa virus tungro.',
      detail:
          'Wereng hijau dapat menjadi vektor penyebaran penyakit tungro pada tanaman padi. Pemantauan rutin perlu dilakukan sejak fase awal pertumbuhan.',
      advice: [
        'Bersihkan gulma di sekitar pematang.',
        'Pantau keberadaan serangga kecil berwarna hijau.',
        'Lakukan tanam serempak jika memungkinkan.',
        'Konsultasikan pengendalian dengan penyuluh pertanian.',
      ],
      type: 'Hama',
      icon: Icons.bug_report,
      color: const Color(0xFFBA1A1A),
      bgColor: const Color(0xFFFFDAD6),
    ),
    WaspadaInfo(
      title: 'Tips Pengairan Berkala',
      category: 'Perawatan Tanaman',
      description: 'Menjaga kelembapan tanah di fase vegetatif.',
      detail:
          'Pengairan yang stabil membantu menjaga pertumbuhan tanaman padi, terutama pada fase vegetatif. Kondisi air yang terlalu tinggi atau terlalu kering dapat memengaruhi kesehatan tanaman.',
      advice: [
        'Jaga tinggi air agar tidak berlebihan.',
        'Pastikan drainase sawah berjalan baik.',
        'Periksa kelembapan tanah secara rutin.',
        'Sesuaikan pengairan dengan kondisi cuaca.',
      ],
      type: 'Perawatan',
      icon: Icons.water_drop,
      color: const Color(0xFF0D631B),
      bgColor: const Color(0xFFBDEFBE),
    ),
    WaspadaInfo(
      title: 'Waspada Hawar Daun',
      category: 'Penyakit Daun',
      description:
          'Periksa daun yang mulai menguning dan mengering dari bagian ujung.',
      detail:
          'Hawar daun dapat terlihat dari perubahan warna daun yang menguning dan mengering, terutama pada bagian ujung dan pinggir daun.',
      advice: [
        'Periksa daun padi secara berkala.',
        'Jaga jarak tanam agar sirkulasi udara baik.',
        'Hindari pemupukan nitrogen berlebihan.',
        'Gunakan varietas tahan jika tersedia.',
      ],
      type: 'Penyakit',
      icon: Icons.eco,
      color: const Color(0xFF5C4300),
      bgColor: const Color(0xFFFFE082),
    ),
    WaspadaInfo(
      title: 'Gejala Blas pada Padi',
      category: 'Penyakit Padi',
      description:
          'Amati bercak coklat berbentuk belah ketupat pada daun dan leher malai.',
      detail:
          'Penyakit blas dapat menyerang daun hingga leher malai. Gejala awal sering terlihat sebagai bercak coklat berbentuk belah ketupat.',
      advice: [
        'Cek bercak pada daun dan leher malai.',
        'Kurangi penggunaan urea saat musim hujan.',
        'Gunakan sistem tanam yang tidak terlalu rapat.',
        'Lakukan penanganan sesuai anjuran penyuluh.',
      ],
      type: 'Penyakit',
      icon: Icons.grain,
      color: const Color(0xFF5C4300),
      bgColor: const Color(0xFFFFE082),
    ),
    WaspadaInfo(
      title: 'Bercak Coklat Daun',
      category: 'Penyakit Daun',
      description:
          'Perhatikan bercak kecil oval seperti biji wijen pada permukaan daun.',
      detail:
          'Bercak coklat sering berkaitan dengan kondisi lahan yang kurang unsur hara atau drainase yang buruk.',
      advice: [
        'Periksa daun yang memiliki bercak kecil.',
        'Perbaiki drainase sawah.',
        'Gunakan pupuk berimbang.',
        'Tambahkan unsur Kalium sesuai kebutuhan.',
      ],
      type: 'Penyakit',
      icon: Icons.opacity,
      color: const Color(0xFF5C4300),
      bgColor: const Color(0xFFFFE082),
    ),
    WaspadaInfo(
      title: 'Cek Drainase Sawah',
      category: 'Perawatan Lahan',
      description:
          'Pastikan saluran air tidak tersumbat saat curah hujan tinggi.',
      detail:
          'Drainase yang buruk dapat menyebabkan genangan berlebih dan meningkatkan risiko penyakit pada pangkal batang.',
      advice: [
        'Bersihkan saluran air secara rutin.',
        'Hindari genangan terlalu tinggi.',
        'Periksa pematang setelah hujan deras.',
        'Atur aliran air sesuai kondisi lahan.',
      ],
      type: 'Perawatan',
      icon: Icons.engineering,
      color: const Color(0xFF0D631B),
      bgColor: const Color(0xFFBDEFBE),
    ),
    WaspadaInfo(
      title: 'Pupuk Berimbang',
      category: 'Tips Budidaya',
      description:
          'Gunakan pupuk sesuai kebutuhan tanaman agar pertumbuhan tetap optimal.',
      detail:
          'Pemupukan berimbang membantu tanaman padi tumbuh sehat dan mengurangi risiko kerentanan terhadap penyakit.',
      advice: [
        'Jangan berlebihan menggunakan urea.',
        'Tambahkan KCl sesuai kebutuhan.',
        'Gunakan pupuk kandang matang bila perlu.',
        'Sesuaikan pemupukan dengan fase pertumbuhan.',
      ],
      type: 'Perawatan',
      icon: Icons.science,
      color: const Color(0xFF0D631B),
      bgColor: const Color(0xFFBDEFBE),
    ),
  ];

  List<WaspadaInfo> get _filteredData {
    if (_selectedFilter == 'Semua') return _allData;
    return _allData.where((item) => item.type == _selectedFilter).toList();
  }

  void _showDetailBottomSheet(WaspadaInfo info) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WaspadaDetailBottomSheet(info: info),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Pantau informasi hama, penyakit, dan perawatan tanaman padi berdasarkan kondisi musim.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: Color(0xFF40493D),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildFilterChips(),
                    const SizedBox(height: 24),
                    ..._filteredData.map((info) => _buildInfoCard(info)),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E2E2))),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Color(0xFF1A1C1C),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Expanded(
            child: Text(
              'Waspada Musim Ini',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1A1C1C),
              ),
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE2E2E2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/user_avatar.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, color: Colors.grey, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                }
              },
              selectedColor: const Color(0xFF0D631B),
              labelStyle: TextStyle(
                fontFamily: 'Inter',
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : const Color(0xFF40493D),
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? Colors.transparent
                      : const Color(0xFFE2E2E2),
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInfoCard(WaspadaInfo info) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _showDetailBottomSheet(info),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE2E2E2)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: info.bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(info.icon, color: info.color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: info.bgColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          info.category.toUpperCase(),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: info.color,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        info.title,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1A1C1C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        info.description,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Color(0xFF40493D),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF40493D)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WaspadaDetailBottomSheet extends StatelessWidget {
  final WaspadaInfo info;

  const _WaspadaDetailBottomSheet({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 24, left: 24, right: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: info.bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(info.icon, color: info.color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.category.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: info.color,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      info.title,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Color(0xFF1A1C1C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            info.detail,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              color: Color(0xFF40493D),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Saran Tindakan',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF1A1C1C),
            ),
          ),
          const SizedBox(height: 12),
          ...info.advice.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF0D631B),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: Color(0xFF40493D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Mengerti',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
