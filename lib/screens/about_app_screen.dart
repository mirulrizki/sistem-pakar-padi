import 'package:flutter/material.dart';
import 'dart:ui';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildBrandingSection(),
                    const SizedBox(height: 32),
                    _buildInformationCards(),
                    const SizedBox(height: 32),
                    _buildFooter(),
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
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0D631B)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF0D631B),
            ),
          ),
          const Icon(Icons.eco, color: Color(0xFF0D631B)),
        ],
      ),
    );
  }

  Widget _buildBrandingSection() {
    return Column(
      children: [
        const _AppLogo(),
        const SizedBox(height: 16),
        const Text(
          'Sistem Pakar Padi',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Color(0xFF1A1C1C),
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Aplikasi diagnosa penyakit tanaman padi berbasis sistem pakar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF40493D),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInformationCards() {
    return Column(
      children: [
        _buildInfoCard(
          'Deskripsi Aplikasi',
          'Sistem Pakar Padi dirancang secara khusus untuk membantu petani modern dalam mengenali, mendiagnosa, dan menangani berbagai penyakit yang menyerang tanaman padi secara cepat dan akurat berdasarkan gejala visual dan kondisi lingkungan.',
          showLeafMask: true,
        ),
        const SizedBox(height: 24),
        _buildFeatureCard(),
        const SizedBox(height: 24),
        _buildInfoCard(
          'Metode Sistem',
          'Sistem ini mengimplementasikan metode Certainty Factor (CF) untuk mengukur tingkat kepastian dari setiap diagnosis penyakit. Selain itu, fitur asisten virtual (chatbot) didukung oleh teknologi Natural Language Processing (NLP) untuk memahami bahasa alami petani.',
        ),
        const SizedBox(height: 24),
        _buildCaseStudyCard(),
        const SizedBox(height: 24),
        _buildDeveloperCard(),
      ],
    );
  }

  Widget _buildInfoCard(
    String title,
    String content, {
    bool showLeafMask = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (showLeafMask)
            Positioned(
              bottom: -20,
              right: -20,
              child: Opacity(
                opacity: 0.05,
                child: Icon(Icons.eco, size: 100, color: Color(0xFF0D631B)),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF0D631B),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: Color(0xFF40493D),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fitur Utama',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF0D631B),
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            Icons.check_circle,
            'Diagnosa Manual Berdasarkan Gejala',
          ),
          _buildFeatureItem(
            Icons.smart_toy,
            'Chatbot Interaktif Diagnosa (NLP)',
          ),
          _buildFeatureItem(
            Icons.analytics,
            'Hasil Diagnosis Detail & Rekomendasi Solusi',
          ),
          _buildFeatureItem(Icons.history, 'Riwayat Diagnosis Pertanian Anda'),
          _buildFeatureItem(
            Icons.warning,
            'Waspada Hama Musim Ini',
            iconColor: const Color(0xFFFBC02D),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text, {Color? iconColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor ?? const Color(0xFF3C6842), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                color: Color(0xFF40493D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseStudyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: const Border(
          left: BorderSide(color: Color(0xFF0D631B), width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Studi Kasus',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF0D631B),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, color: Color(0xFF3C6842), size: 20),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Kelompok Tani Desa Rancapaku, Tasikmalaya',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: Color(0xFF40493D),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFF3F3F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.school, color: Color(0xFF0D631B), size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pengembang Aplikasi',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF1A1C1C),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Muhamad Amirul Rizki',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF0D631B),
            ),
          ),
          const Text(
            'Mahasiswa Program Studi Sistem Informasi',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF40493D),
            ),
          ),
          const Text(
            'Universitas Cipasung Tasikmalaya',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Color(0xFF3C6842),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Text(
      'Versi 1.0.0',
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        color: Colors.grey,
        fontWeight: FontWeight.w500,
        letterSpacing: 1,
      ),
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: const Color(0xFF4F9B5F).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
            child: const Center(
              child: Icon(Icons.eco_rounded, color: Colors.white, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}
