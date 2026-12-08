# REVISI BAB III: OBJEK DAN METODE PENELITIAN

## 3.1 Objek Penelitian
Objek penelitian dalam tugas akhir ini adalah sistem pakar untuk diagnosa penyakit tanaman padi yang diimplementasikan dalam platform *mobile* Android. Fokus penelitian mencakup transformasi pengetahuan pakar pertanian ke dalam basis pengetahuan sistem, mekanisme penalaran menggunakan metode *Certainty Factor* (CF) untuk menangani ketidakpastian diagnosis, serta pengembangan antarmuka interaktif berupa *Chatbot* AI berbasis *Natural Language Processing* (NLP) sederhana.

Penelitian ini mengambil studi kasus pada Kelompok Tani Desa Rancapaku, Kecamatan Padakembang, Kabupaten Tasikmalaya, guna memastikan basis pengetahuan yang disusun relevan dengan kondisi lapangan. Objek material dalam penelitian ini adalah data gejala klinis, jenis penyakit padi, serta langkah-langkah rekomendasi penanganan yang divalidasi oleh pakar. Objek formalnya adalah akurasi diagnosis sistem pakar dan tingkat kemudahan penggunaan aplikasi oleh petani.

## 3.2 Metode Penelitian
Penelitian ini menggunakan pendekatan pengembangan sistem berbasis pengetahuan (*knowledge-based system*) dengan dua metode utama sebagai pilar teknis:

1.  **Metode Certainty Factor (CF):** Digunakan sebagai algoritma mesin inferensi untuk mengolah ketidakpastian data gejala yang diinputkan pengguna, menghasilkan nilai keyakinan (probabilitas) diagnosis dalam rentang 0 hingga 1 (atau 0% hingga 100%).
2.  **Expert System Development Life Cycle (ESDLC):** Digunakan sebagai metodologi pengembangan perangkat lunak yang sistematis, mulai dari tahap penilaian kebutuhan hingga pemeliharaan sistem.

### 3.2.1 Prosedur Perhitungan Certainty Factor
Perhitungan CF dalam aplikasi ini mengikuti alur sistematis sebagai berikut:

1.  **Penentuan Nilai CF Pakar ($CF_{pakar}$):** Pakar memberikan bobot keyakinan untuk setiap gejala terhadap penyakit tertentu dalam rentang 0.0 hingga 1.0.
2.  **Penentuan Nilai CF Pengguna ($CF_{user}$):** Pengguna memilih tingkat keyakinan saat sesi konsultasi (misal: "Cukup Yakin" = 0.6).
3.  **Kalkulasi CF Gejala Tunggal:**
    $$CF[H,E] = CF[E] \times CF[H]$$
    *Keterangan: $CF[E]$ adalah nilai dari pengguna, $CF[H]$ adalah nilai dari pakar.*
4.  **Kalkulasi CF Kombinasi (Jika gejala > 1):**
    $$CF_{combine}(CF_1, CF_2) = CF_1 + CF_2 \times (1 - CF_1)$$
    *Proses ini diulang secara rekursif untuk seluruh gejala yang terdeteksi.*

### 3.2.2 Metode Pengembangan Sistem (ESDLC)
Pengembangan aplikasi ini menggunakan metodologi **Expert System Development Life Cycle (ESDLC)**. Berbeda dengan pengembangan perangkat lunak konvensional, ESDLC menitikberatkan pada siklus hidup akuisisi dan representasi pengetahuan. Tahapan yang dilakukan meliputi:

1.  **Penilaian (Assessment):** Identifikasi masalah keterbatasan penyuluh pertanian di Desa Rancapaku, penetapan batasan masalah (5 jenis penyakit utama), dan penentuan perangkat lunak pengembangan (Flutter).
2.  **Akuisisi Pengetahuan (Knowledge Acquisition):** Pengumpulan data penyakit dan gejala melalui wawancara mendalam dengan Bapak Iip Irpan (Fasilitator Pertanian) serta studi literatur patologi tanaman padi.
3.  **Desain (Design):** 
    *   **Basis Pengetahuan:** Pemetaan gejala (G01-G13) ke kode penyakit (P01-P05).
    *   **Arsitektur:** Pemisahan logika antara `CFEngine` (Inference Engine) dan `ChatbotController`.
    *   **UI/UX:** Desain antarmuka modern bertema pertanian dengan prinsip *Glassmorphism*.
4.  **Implementasi (Implementation):** Pengkodean menggunakan bahasa Dart. Pada tahap ini, basis pengetahuan diintegrasikan langsung ke dalam kode program (`cf_engine.dart`) untuk menjamin kecepatan proses diagnosis pada perangkat pengguna.
5.  **Pengujian (Testing):** Melakukan verifikasi fungsionalitas dan validasi akurasi perhitungan CF.
6.  **Dokumentasi (Documentation):** Penyusunan laporan teknis dan naskah skripsi.

## 3.3 Tahapan Penelitian
Tahapan penelitian digambarkan melalui alur yang sistematis guna memastikan hasil penelitian dapat dipertanggungjawabkan:
1.  **Identifikasi Masalah:** Observasi lapangan mengenai kendala petani dalam mendeteksi penyakit padi secara akurat.
2.  **Studi Literatur:** Pengkajian teori sistem pakar, algoritma *Certainty Factor*, dan dokumentasi framework Flutter.
3.  **Pengumpulan Data:** Melakukan wawancara dengan pakar untuk menentukan nilai bobot keyakinan ($CF_{pakar}$).
4.  **Analisis & Perancangan:** Merancang arsitektur sistem, alur navigasi aplikasi, dan modul chatbot.
5.  **Pembangunan Sistem:** Implementasi kode Flutter sesuai dengan desain yang telah disepakati.
6.  **Pengujian & Evaluasi:** Menguji akurasi sistem dan tingkat kepuasan pengguna.

## 3.4 Metode Pengumpulan Data
Data dikumpulkan melalui tiga teknik utama:
1.  **Wawancara Terstruktur:** Dilakukan kepada pakar (Bapak Iip Irpan) untuk menentukan nilai bobot ($CF_{pakar}$) pada setiap gejala terhadap penyakit terkait.
2.  **Observasi:** Pengamatan langsung terhadap cara petani Desa Rancapaku mengidentifikasi penyakit secara visual di lahan sawah.
3.  **Studi Pustaka:** Referensi dari buku patologi tanaman, jurnal sistem pakar, dan dokumentasi resmi teknologi Flutter/Dart.

## 3.5 Perancangan Sistem
Perancangan sistem difokuskan pada tiga komponen utama yang diimplementasikan dalam aplikasi:
*   **Arsitektur Frontend:** Menggunakan Flutter dengan mekanisme pengelolaan *state* yang sederhana menggunakan `ChangeNotifier` dan `ListenableBuilder`, khususnya pada fitur riwayat diagnosis melalui `HistoryService` yang diimplementasikan sebagai *Singleton*.
*   **Mekanisme Chatbot:** Implementasi *Natural Language Processing* (NLP) sederhana berbasis *Keyword Matching*. Sistem memproses input teks pengguna, melakukan *tokenization*, dan mencocokkan kata kunci dengan kode gejala pada basis pengetahuan.
*   **Manajemen Data:** Untuk prototipe saat ini, penyimpanan data (riwayat dan basis pengetahuan) dikelola secara *client-side* menggunakan memori lokal aplikasi (`HistoryService`). Penggunaan basis data permanen seperti Firebase atau SQLite direncanakan sebagai tahap pengembangan lanjutan.

## 3.6 Rencana Pengujian Sistem
Sistem akan melalui dua tahap pengujian utama:
1.  **Black Box Testing:** Menguji seluruh fungsionalitas fitur aplikasi (Login, Diagnosa Manual, Chatbot, Riwayat) untuk memastikan tidak ada *error* atau *bug* pada alur program.
2.  **Uji Usability (System Usability Scale - SUS):** Mengevaluasi tingkat kemudahan penggunaan aplikasi bagi petani melalui kuesioner terstandar kepada 10-20 responden dari Kelompok Tani Desa Rancapaku.
3.  **Uji Akurasi CF:** Membandingkan hasil diagnosis sistem dengan diagnosis manual oleh pakar menggunakan sampel kasus lapangan untuk menghitung tingkat presisi algoritma.
