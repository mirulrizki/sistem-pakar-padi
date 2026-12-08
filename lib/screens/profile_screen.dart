import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import 'about_app_screen.dart';
import 'bantuan_screen.dart';
import 'avatar_selection_screen.dart';
import 'edit_profile_screen.dart';

/// Screen "Profil Saya"
///
/// Implements the "Verdant Farmer Profile" redesign following the approved mockup.
/// Dynamic data is strictly preserved from Firestore, Firebase Auth, and [HistoryService].
/// Bottom navigation is delegated to parent [MainNavigationScreen].
class ProfileScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  final AuthService? authService;
  final HistoryService? historyService;
  final Map<String, dynamic>? initialProfile;

  const ProfileScreen({
    super.key,
    this.onNavigate,
    this.authService,
    this.historyService,
    this.initialProfile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;
  bool _isLoggingOut = false;

  late AnimationController _entranceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  AuthService get _authService => widget.authService ?? AuthService();
  HistoryService get _historyService =>
      widget.historyService ?? HistoryService();

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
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

    if (widget.initialProfile != null) {
      _userProfile = widget.initialProfile;
      _isLoading = false;
      _entranceController.forward();
    } else {
      _loadUserProfile();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _loadUserProfile() async {
    try {
      final profile = await _authService.getCurrentUserProfile();
      await _historyService.fetchHistoryFromFirestore();
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _isLoading = false;
        });
        _entranceController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _entranceController.forward();
      }
    }
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
              style: const TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: const Color(0xFFBA1A1A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: const Color(0xFF042D13),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFBDEFBE)),
        ),
      );
    }

    final bool reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget bodyContent = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Stack(
        children: [
          // Background Layer: Verdant gradient with botanical leaves watermark + soft off-white surface
          Positioned.fill(
            child: Column(
              children: [
                Container(
                  height: 410,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF042D13),
                        Color(0xFF063E1D),
                        Color(0xFF0A5826),
                      ],
                    ),
                  ),
                  child: CustomPaint(
                    painter: _BotanicalWatermarkPainter(),
                    size: Size.infinite,
                  ),
                ),
                Expanded(
                  child: Container(
                    color: const Color(0xFFF8FAF7),
                  ),
                ),
              ],
            ),
          ),

          // Foreground Interactive Content
          Column(
            children: [
              // Hero Section: Avatar, Name, Role, Location & 3 Statistics Cards
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                child: Column(
                  children: [
                    _buildHeroUserSection(context),
                    const SizedBox(height: 22),
                    _buildStatsSection(),
                  ],
                ),
              ),

              // Surface Cards: Personal Information & Menu Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Personal Information Card
                    _buildPersonalInfoCard(),
                    const SizedBox(height: 18),

                    // Menu Options Rows
                    _buildMenuOptions(context),

                    // Spacing to clear floating bottom nav from MainNavigationScreen
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!reduceMotion) {
      bodyContent = FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: bodyContent,
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF042D13),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Pinned Top Bar: Leaf icon, "Profil Saya", and Settings Gear
            _buildPinnedTopBar(context),

            // Scrollable Content
            Expanded(child: bodyContent),
          ],
        ),
      ),
    );
  }

  Widget _buildPinnedTopBar(BuildContext context) {
    return Container(
      color: const Color(0xFF042D13),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.eco_rounded, color: Colors.white, size: 26),
              SizedBox(width: 10),
              Text(
                'Profil Saya',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Fitur Pengaturan akan segera hadir.',
                    style: TextStyle(fontFamily: 'Inter'),
                  ),
                  backgroundColor: Color(0xFF042D13),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.settings, color: Colors.white, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroUserSection(BuildContext context) {
    final name = (_userProfile?['name'] != null &&
            _userProfile!['name'].toString().trim().isNotEmpty)
        ? _userProfile!['name'].toString().trim()
        : 'Pengguna';

    final String? rawVillage = _userProfile?['village']?.toString().trim();
    final String? city = _userProfile?['city']?.toString().trim();
    final String location;
    if (rawVillage != null &&
        rawVillage.isNotEmpty &&
        city != null &&
        city.isNotEmpty) {
      final villageStr = rawVillage.toLowerCase().startsWith('desa ')
          ? rawVillage
          : 'Desa $rawVillage';
      location = '$villageStr, $city';
    } else if (_userProfile?['location'] != null &&
        _userProfile!['location'].toString().trim().isNotEmpty) {
      location = _userProfile!['location'].toString().trim();
    } else {
      location = 'Belum diisi';
    }

    return Column(
      children: [
        // Avatar with edit badge
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AvatarSelectionScreen(
                  currentAvatarKey:
                      _userProfile?['avatar_key'] ?? _userProfile?['avatarKey'],
                ),
              ),
            );
            if (result == true) {
              _loadUserProfile();
            }
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 102,
                height: 102,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFBDEFBE),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.22),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildAvatarWidget(
                  _userProfile?['avatar_key'] ?? _userProfile?['avatarKey'],
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D631B),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.25),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // User Name
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w800,
            fontSize: 23,
            color: Colors.white,
            letterSpacing: -0.4,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),

        // Role Presentation ("Petani" with Icons.spa_rounded)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.spa_rounded,
              size: 16,
              color: Color(0xFFBDEFBE),
            ),
            SizedBox(width: 5),
            Text(
              'Petani',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: Color(0xFFBDEFBE),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Location Row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_on,
              size: 15,
              color: Color(0xFFDDF6E2),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                location,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatarWidget(String? avatarKey) {
    if (avatarKey == null || avatarKey.isEmpty || avatarKey == 'default') {
      return const Center(
        child: Icon(Icons.school_rounded, size: 52, color: Color(0xFF075623)),
      );
    }

    IconData icon = Icons.school_rounded;
    switch (avatarKey) {
      case 'farmer_male':
        icon = Icons.face_rounded;
        break;
      case 'farmer_female':
        icon = Icons.face_3_rounded;
        break;
      case 'rice_leaf':
        icon = Icons.eco_rounded;
        break;
      case 'green_sprout':
        icon = Icons.spa_rounded;
        break;
      case 'farmer_hat':
        icon = Icons.agriculture_rounded;
        break;
      case 'field':
        icon = Icons.landscape_rounded;
        break;
      case 'rice_grain':
        icon = Icons.grain_rounded;
        break;
      case 'advisor':
        icon = Icons.school_rounded;
        break;
      case 'expert_system':
        icon = Icons.psychology_alt_rounded;
        break;
      case 'pest':
        icon = Icons.bug_report_rounded;
        break;
      case 'care':
        icon = Icons.water_drop_rounded;
        break;
      case 'default':
        icon = Icons.school_rounded;
        break;
    }

    return Center(
      child: Icon(icon, size: 52, color: const Color(0xFF075623)),
    );
  }

  String _getLatestDiagnosisTimeAgo(List<DiagnosisHistory> list) {
    if (list.isEmpty) return '-';
    final date = list.first.date;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference <= 0) {
      return 'Hari ini';
    } else {
      return '$difference Hari';
    }
  }

  String _getLatestDiagnosisStatus(List<DiagnosisHistory> list) {
    if (list.isEmpty) return '-';
    final result = list.first.result;
    final double cf = result.certaintyFactor;
    final percentage = (cf * 100).toInt();
    return '$percentage%';
  }

  Widget _buildStatsSection() {
    return ListenableBuilder(
      listenable: _historyService,
      builder: (context, _) {
        final list = _historyService.history;
        final totalDiagnoses = list.length.toString();
        final timeAgo = _getLatestDiagnosisTimeAgo(list);
        final statusVal = _getLatestDiagnosisStatus(list);

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.history_rounded,
                iconBgColor: const Color(0xFFBDEFBE),
                iconColor: const Color(0xFF063D1C),
                val: totalDiagnoses,
                label: 'Diagnosa',
                subtitle: 'Total pemeriksaan\ntanaman padi',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                icon: Icons.calendar_today_rounded,
                iconBgColor: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFF854D0E),
                val: timeAgo,
                label: 'Terakhir',
                subtitle: 'Waktu diagnosa\nterbaru',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                icon: Icons.check_rounded,
                iconBgColor: const Color(0xFFBDEFBE),
                iconColor: const Color(0xFF063D1C),
                val: statusVal,
                label: 'Status',
                subtitle: 'Tingkat keberhasilan',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String val,
    required String label,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF042B12).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.08),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 20),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            val,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 9.5,
              color: const Color(0xFFBDEFBE).withValues(alpha: 0.85),
              height: 1.25,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatLandSize(Map<String, dynamic>? profile) {
    final sizeVal =
        (profile?['landSize'] ?? profile?['land_size'])?.toString().trim() ?? '';
    final unitVal =
        (profile?['landUnit'] ?? profile?['land_unit'])?.toString().trim() ?? '';

    if (sizeVal.isNotEmpty && unitVal.isNotEmpty) {
      return '$sizeVal $unitVal';
    } else if (sizeVal.isNotEmpty) {
      if (sizeVal.toLowerCase().contains('hektar') ||
          sizeVal.toLowerCase().contains('m²') ||
          sizeVal.toLowerCase().contains('tumbak') ||
          sizeVal.toLowerCase().contains('are')) {
        return sizeVal;
      } else {
        return '$sizeVal Hektar';
      }
    }
    return '-';
  }

  String _formatFullLocation(Map<String, dynamic>? profile) {
    final rawVillage = profile?['village']?.toString().trim();
    final district = profile?['district']?.toString().trim();
    final city = profile?['city']?.toString().trim();
    final province = profile?['province']?.toString().trim();

    final parts = <String>[];
    if (rawVillage != null && rawVillage.isNotEmpty) {
      final villageStr = rawVillage.toLowerCase().startsWith('desa ')
          ? rawVillage
          : 'Desa $rawVillage';
      parts.add(villageStr);
    }
    if (district != null && district.isNotEmpty) parts.add('Kec. $district');
    if (city != null && city.isNotEmpty) parts.add(city);
    if (province != null && province.isNotEmpty) parts.add(province);

    if (parts.isNotEmpty) {
      return parts.join(', ');
    }

    final loc = (profile?['location'] ?? profile?['landAddress'])
        ?.toString()
        .trim();
    if (loc != null && loc.isNotEmpty) {
      return loc;
    }

    return 'Belum diisi';
  }

  Widget _buildPersonalInfoCard() {
    final name = (_userProfile?['name'] != null &&
            _userProfile!['name'].toString().trim().isNotEmpty)
        ? _userProfile!['name'].toString().trim()
        : 'Pengguna';

    final email = (_userProfile?['email'] != null &&
            _userProfile!['email'].toString().trim().isNotEmpty)
        ? _userProfile!['email'].toString().trim()
        : (_authService.currentUser?.email ?? 'Email tidak tersedia');

    final location = _formatFullLocation(_userProfile);
    final landSize = _formatLandSize(_userProfile);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.04),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFBDEFBE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person,
                  size: 20,
                  color: Color(0xFF0D631B),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Informasi Pribadi',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: Color(0xFF142018),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _buildDetailItem(
            icon: Icons.person,
            label: 'Nama Lengkap',
            value: name,
            isLast: false,
          ),
          _buildDetailItem(
            icon: Icons.email,
            label: 'Alamat Email',
            value: email,
            isLast: false,
          ),
          _buildDetailItem(
            icon: Icons.map,
            label: 'Lokasi Lahan',
            value: location,
            isLast: false,
          ),
          _buildDetailItem(
            icon: Icons.square_foot,
            label: 'Luas Lahan',
            value: landSize,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isLast,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFBDEFBE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0D631B), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF4F5E53),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF142018),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOptions(BuildContext context) {
    return Column(
      children: [
        _buildMenuCard(
          icon: Icons.manage_accounts,
          title: 'Edit Profil',
          subtitle: 'Ubah informasi profil Anda',
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(profile: _userProfile),
              ),
            );
            if (result == true) {
              _loadUserProfile();
            }
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.receipt_long,
          title: 'Riwayat Diagnosa',
          subtitle: 'Lihat semua hasil diagnosa',
          onTap: () {
            widget.onNavigate?.call(2);
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.help_outline,
          title: 'Bantuan',
          subtitle: 'Pusat bantuan dan pertanyaan',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BantuanScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.info_outline,
          title: 'Tentang Aplikasi',
          subtitle: 'Versi, kebijakan, dan informasi aplikasi',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutAppScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildLogoutCard(context),
      ],
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E2E2).withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.03),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBDEFBE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: const Color(0xFF0D631B), size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF142018),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Color(0xFF4F5E53),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF8C9388), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFFFCDD2).withValues(alpha: 0.8),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: _isLoggingOut ? null : _handleLogout,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBA1A1A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _isLoggingOut
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFBA1A1A),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.logout,
                          color: Color(0xFFBA1A1A),
                          size: 22,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Logout',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFFBA1A1A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Keluar dari akun Anda',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: const Color(0xFFBA1A1A).withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFFBA1A1A),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter that draws stylized botanical leaf watermarks
/// in the background of the hero profile card to match the organic emerald mockup aesthetic.
class _BotanicalWatermarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF166832).withValues(alpha: 0.28);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF268D44).withValues(alpha: 0.32);

    // Left foliage cluster
    _drawFoliage(canvas, fillPaint, linePaint, isLeft: true, size: size);

    // Right foliage cluster
    _drawFoliage(canvas, fillPaint, linePaint, isLeft: false, size: size);
  }

  void _drawFoliage(
    Canvas canvas,
    Paint fillPaint,
    Paint linePaint, {
    required bool isLeft,
    required Size size,
  }) {
    canvas.save();
    if (!isLeft) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    // Leaf 1: Upper leaf pointing inward
    final leaf1 = Path();
    leaf1.moveTo(-10, size.height * 0.16);
    leaf1.quadraticBezierTo(
      size.width * 0.18,
      size.height * 0.18,
      size.width * 0.24,
      size.height * 0.26,
    );
    leaf1.quadraticBezierTo(
      size.width * 0.10,
      size.height * 0.34,
      -10,
      size.height * 0.30,
    );
    leaf1.close();
    canvas.drawPath(leaf1, fillPaint);
    canvas.drawPath(leaf1, linePaint);

    // Leaf 2: Main center elongated leaf
    final leaf2 = Path();
    leaf2.moveTo(-15, size.height * 0.26);
    leaf2.quadraticBezierTo(
      size.width * 0.22,
      size.height * 0.30,
      size.width * 0.32,
      size.height * 0.40,
    );
    leaf2.quadraticBezierTo(
      size.width * 0.14,
      size.height * 0.50,
      -15,
      size.height * 0.44,
    );
    leaf2.close();
    canvas.drawPath(leaf2, fillPaint);
    canvas.drawPath(leaf2, linePaint);

    // Leaf 3: Lower spreading leaf
    final leaf3 = Path();
    leaf3.moveTo(-10, size.height * 0.40);
    leaf3.quadraticBezierTo(
      size.width * 0.16,
      size.height * 0.45,
      size.width * 0.22,
      size.height * 0.56,
    );
    leaf3.quadraticBezierTo(
      size.width * 0.08,
      size.height * 0.60,
      -10,
      size.height * 0.54,
    );
    leaf3.close();
    canvas.drawPath(leaf3, fillPaint);
    canvas.drawPath(leaf3, linePaint);

    // Vein 1
    final vein1 = Path();
    vein1.moveTo(-10, size.height * 0.23);
    vein1.quadraticBezierTo(
      size.width * 0.12,
      size.height * 0.22,
      size.width * 0.24,
      size.height * 0.26,
    );
    canvas.drawPath(vein1, linePaint);

    // Vein 2
    final vein2 = Path();
    vein2.moveTo(-15, size.height * 0.35);
    vein2.quadraticBezierTo(
      size.width * 0.16,
      size.height * 0.36,
      size.width * 0.32,
      size.height * 0.40,
    );
    canvas.drawPath(vein2, linePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

