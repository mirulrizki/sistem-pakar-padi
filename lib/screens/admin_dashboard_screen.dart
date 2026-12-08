import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import 'admin_disease_screen.dart';
import 'admin_symptom_screen.dart';
import 'admin_rule_screen.dart';
import 'admin_user_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  int _diseaseCount = 0;
  int _symptomCount = 0;
  int _ruleCount = 0;
  int _userCount = 0;
  bool _isLoadingCounts = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardCounts();
  }

  Future<void> _loadDashboardCounts() async {
    if (!mounted) return;
    setState(() {
      _isLoadingCounts = true;
    });

    try {
      final results = await Future.wait([
        _db.collection('symptoms').count().get(),
        _db.collection('diseases').count().get(),
        _db.collection('rules').count().get(),
        _db.collection('users').count().get(),
      ]);

      if (mounted) {
        setState(() {
          _symptomCount = results[0].count ?? 0;
          _diseaseCount = results[1].count ?? 0;
          _ruleCount = results[2].count ?? 0;
          _userCount = results[3].count ?? 0;
          _isLoadingCounts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCounts = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E2E2)),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF0D631B),
                onRefresh: _loadDashboardCounts,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildWelcomeCard(),
                          const SizedBox(height: 24),
                          _buildSummarySection(),
                          const SizedBox(height: 24),
                          const Text(
                            'Menu Manajemen',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF1A1C1C),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildAdminMenuItem(
                            context: context,
                            title: 'Kelola Penyakit',
                            subtitle: 'Tambah, ubah, atau hapus data penyakit',
                            icon: Icons.bug_report_rounded,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminDiseaseScreen(),
                                ),
                              );
                              _loadDashboardCounts();
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAdminMenuItem(
                            context: context,
                            title: 'Kelola Gejala',
                            subtitle: 'Tambah, ubah, atau hapus data gejala',
                            icon: Icons.assignment_rounded,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminSymptomScreen(),
                                ),
                              );
                              _loadDashboardCounts();
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAdminMenuItem(
                            context: context,
                            title: 'Kelola Rule & CF Pakar',
                            subtitle: 'Atur basis aturan dan bobot Kepastian',
                            icon: Icons.psychology_rounded,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminRuleScreen(),
                                ),
                              );
                              _loadDashboardCounts();
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAdminMenuItem(
                            context: context,
                            title: 'Kelola Pengguna',
                            subtitle: 'Manajemen pengguna dan peran',
                            icon: Icons.people_rounded,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminUserScreen(),
                                ),
                              );
                              _loadDashboardCounts();
                            },
                          ),
                          const SizedBox(height: 32),
                          _buildLogoutButton(context),
                        ]),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      color: const Color(0xFFF9F9F9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(
                Icons.admin_panel_settings_rounded,
                color: Color(0xFF0D631B),
                size: 28,
              ),
              SizedBox(width: 12),
              Text(
                'Dashboard Admin',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Color(0xFF0D631B),
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFBDEFBE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: Color(0xFF0D631B),
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel Administrator',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1A1C1C),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Halaman ini digunakan untuk mengelola data dan sistem pakar penyakit tanaman padi.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF40493D),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ringkasan Data',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF1A1C1C),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildSummaryCard(
              title: 'Gejala',
              count: _symptomCount,
              isLoading: _isLoadingCounts,
              icon: Icons.assignment_rounded,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminSymptomScreen(),
                  ),
                );
                _loadDashboardCounts();
              },
            ),
            _buildSummaryCard(
              title: 'Penyakit',
              count: _diseaseCount,
              isLoading: _isLoadingCounts,
              icon: Icons.bug_report_rounded,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminDiseaseScreen(),
                  ),
                );
                _loadDashboardCounts();
              },
            ),
            _buildSummaryCard(
              title: 'Rule',
              count: _ruleCount,
              isLoading: _isLoadingCounts,
              icon: Icons.psychology_rounded,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminRuleScreen(),
                  ),
                );
                _loadDashboardCounts();
              },
            ),
            _buildSummaryCard(
              title: 'Pengguna',
              count: _userCount,
              isLoading: _isLoadingCounts,
              icon: Icons.people_rounded,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminUserScreen(),
                  ),
                );
                _loadDashboardCounts();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int count,
    required bool isLoading,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0D631B),
                          ),
                        )
                      : Text(
                          '$count',
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 26,
                            color: Color(0xFF0D631B),
                          ),
                        ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: const Color(0xFF0D631B), size: 20),
                  ),
                ],
              ),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF40493D),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminMenuItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFBDEFBE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF0D631B), size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1A1C1C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF40493D),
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
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Material(
      color: const Color(0xFFFFDAD6).withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () async {
          await AuthService().logout();
          if (context.mounted) {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFBA1A1A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.logout,
                  color: Color(0xFFBA1A1A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Logout Admin',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFFBA1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
