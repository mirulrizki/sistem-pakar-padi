import 'package:flutter/material.dart';

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(),
                    const SizedBox(height: 24),
                    _buildSearchBar(),
                    const SizedBox(height: 32),
                    const Text(
                      'Pertanyaan Sering Diajukan (FAQ)',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF1A1C1C),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFAQList(),
                    const SizedBox(height: 32),
                    _buildContactCard(),
                    const SizedBox(height: 32),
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
            'Bantuan',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF0D631B),
            ),
          ),
          const Icon(Icons.help_outline, color: Color(0xFF0D631B)),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pusat Bantuan',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w800,
            fontSize: 30,
            color: Color(0xFF1A1C1C),
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Pelajari cara menggunakan fitur diagnosis penyakit tanaman padi.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Color(0xFF40493D),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const TextField(
        decoration: InputDecoration(
          icon: Icon(Icons.search, color: Color(0xFF3C6842)),
          hintText: 'Cari bantuan...',
          hintStyle: TextStyle(
            fontFamily: 'Inter',
            color: Color(0xFF9E9E9E),
            fontSize: 14,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildFAQList() {
    return Column(
      children: [
        _buildFAQItem(
          'Cara Melakukan Diagnosa Manual',
          'Buka menu Diagnosa, pilih metode Diagnosa Manual, lalu pilih gejala yang terlihat pada tanaman padi. Setelah itu tentukan tingkat keyakinan dan tekan tombol Proses Diagnosa.',
        ),
        _buildFAQItem(
          'Cara Menggunakan Chatbot Diagnosa',
          'Gunakan Chatbot Diagnosa untuk menuliskan keluhan atau gejala tanaman padi. Sistem akan membaca kata kunci gejala, mengonfirmasi gejala, lalu memproses hasil diagnosis.',
        ),
        _buildFAQItem(
          'Cara Melihat Hasil Diagnosa',
          'Setelah proses diagnosis selesai, aplikasi menampilkan nama penyakit, tingkat keyakinan, gejala terdeteksi, deskripsi penyakit, dan rekomendasi penanganan.',
        ),
        _buildFAQItem(
          'Cara Menyimpan Riwayat',
          'Pada halaman hasil diagnosis, tekan tombol Simpan Hasil Diagnosa agar data tersimpan dan dapat dilihat kembali melalui menu Riwayat.',
        ),
        _buildFAQItem(
          'Apa itu Certainty Factor?',
          'Certainty Factor adalah metode untuk menghitung tingkat keyakinan terhadap hasil diagnosis berdasarkan gejala yang dipilih pengguna dan nilai keyakinan dari pakar.',
        ),
        _buildFAQItem(
          'Apakah hasil diagnosis pasti benar?',
          'Hasil diagnosis bersifat pendukung keputusan awal. Petani tetap disarankan melakukan pemeriksaan langsung atau berkonsultasi dengan penyuluh pertanian.',
        ),
      ],
    );
  }

  Widget _buildFAQItem(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1C1C).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1A1C1C),
            ),
          ),
          iconColor: const Color(0xFF0D631B),
          collapsedIconColor: const Color(0xFF3C6842),
          childrenPadding: const EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 16,
          ),
          children: [
            Text(
              content,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFF40493D),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D631B), Color(0xFF3C6842)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D631B).withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Butuh Bantuan Lebih Lanjut?',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Gunakan hasil diagnosis sebagai informasi awal dan lakukan pengecekan langsung pada tanaman padi.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
