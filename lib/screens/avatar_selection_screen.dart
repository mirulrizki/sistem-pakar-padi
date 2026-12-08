import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AvatarOption {
  final String key;
  final String label;
  final IconData icon;

  const AvatarOption({
    required this.key,
    required this.label,
    required this.icon,
  });
}

const List<AvatarOption> _avatarOptions = [
  AvatarOption(
    key: 'farmer_male',
    label: 'Petani Pria',
    icon: Icons.face_rounded,
  ),
  AvatarOption(
    key: 'farmer_female',
    label: 'Petani Wanita',
    icon: Icons.face_3_rounded,
  ),
  AvatarOption(key: 'rice_leaf', label: 'Daun Padi', icon: Icons.eco_rounded),
  AvatarOption(
    key: 'green_sprout',
    label: 'Tunas Hijau',
    icon: Icons.spa_rounded,
  ),
  AvatarOption(
    key: 'farmer_hat',
    label: 'Topi Petani',
    icon: Icons.agriculture_rounded,
  ),
  AvatarOption(key: 'field', label: 'Sawah', icon: Icons.landscape_rounded),
  AvatarOption(
    key: 'rice_grain',
    label: 'Gabah Padi',
    icon: Icons.grain_rounded,
  ),
  AvatarOption(key: 'advisor', label: 'Penyuluh', icon: Icons.school_rounded),
  AvatarOption(
    key: 'expert_system',
    label: 'Sistem Pakar',
    icon: Icons.psychology_alt_rounded,
  ),
  AvatarOption(key: 'pest', label: 'Hama', icon: Icons.bug_report_rounded),
  AvatarOption(key: 'care', label: 'Perawatan', icon: Icons.water_drop_rounded),
  AvatarOption(key: 'default', label: 'Default', icon: Icons.person_rounded),
];

class AvatarSelectionScreen extends StatefulWidget {
  final String? currentAvatarKey;

  const AvatarSelectionScreen({super.key, this.currentAvatarKey});

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  late AvatarOption _selectedOption;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Initialize current selection
    _selectedOption = _avatarOptions.firstWhere(
      (opt) => opt.key == widget.currentAvatarKey,
      orElse: () => _avatarOptions.last, // Fallback to 'default'
    );
  }

  Future<void> _saveAvatar(String avatarKey) async {
    setState(() {
      _isSaving = true;
    });

    try {
      await AuthService().updateAvatarKey(avatarKey);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avatar berhasil diperbarui.'),
            backgroundColor: Color(0xFF0D631B),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan avatar: $e'),
            backgroundColor: const Color(0xFFBA1A1A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1C1C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Pilih Avatar',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF0D631B),
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Pilih ikon profil yang sesuai dengan Anda.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: Color(0xFF40493D),
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE2E2E2)),
        ),
      ),
      body: _isSaving
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0D631B)),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    // Preview Section
                    _buildPreviewSection(),
                    const SizedBox(height: 28),
                    // Grid Section
                    _buildGridSection(),
                    const SizedBox(
                      height: 120,
                    ), // Padding to avoid overlap with bottom button bar
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A1C1C).withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Simpan Avatar Button
            InkWell(
              onTap: _isSaving ? null : () => _saveAvatar(_selectedOption.key),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D631B), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D631B).withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Simpan Avatar',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Gunakan Default Button
            OutlinedButton(
              onPressed: _isSaving ? null : () => _saveAvatar('default'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                side: const BorderSide(color: Color(0xFF0D631B), width: 1),
                backgroundColor: Colors.white,
              ),
              child: const Text(
                'Gunakan Default',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF0D631B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Large Preview Circle
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFBDEFBE), // secondary-container
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  _selectedOption.icon,
                  size: 56,
                  color: const Color(0xFF0D631B),
                ),
              ),
            ),
            // Leaf Accent Illustration
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.eco_rounded,
                    color: Color(0xFF3C6842),
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _selectedOption.label,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Color(0xFF1A1C1C),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Avatar ini akan tampil pada halaman profil Anda.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: Color(0xFF40493D),
          ),
        ),
      ],
    );
  }

  Widget _buildGridSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(
          0xFFEEEEEE,
        ).withValues(alpha: 0.5), // surface-container-low approx
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _avatarOptions.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, index) {
          final opt = _avatarOptions[index];
          final isSelected = opt.key == _selectedOption.key;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedOption = opt;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0D631B)
                      : const Color(0xFFE2E2E2),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(
                            0xFF0D631B,
                          ).withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Checklist Circle in top-right corner
                  if (isSelected)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D631B),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 11,
                          ),
                        ),
                      ),
                    ),
                  // Content: Icon & Label
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFBDEFBE).withValues(alpha: 0.5)
                              : const Color(0xFFF3F3F3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            opt.icon,
                            size: 22,
                            color: isSelected
                                ? const Color(0xFF0D631B)
                                : const Color(0xFF40493D),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          opt.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                            color: isSelected
                                ? const Color(0xFF0D631B)
                                : const Color(0xFF40493D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
