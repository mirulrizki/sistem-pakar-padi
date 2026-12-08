# Dokumentasi Teknis: Sistem Pakar Diagnosa Penyakit Padi

Dokumentasi ini disusun untuk memberikan gambaran teknis menyeluruh mengenai pengembangan aplikasi "Sistem Pakar Diagnosa Penyakit Padi" berbasis mobile. Dokumen ini mencakup aspek arsitektur, metodologi sistem pakar, serta detail implementasi antarmuka pengguna (UI).

---

## 1. Identitas Aplikasi
- **Nama Aplikasi**: Sistem Pakar Diagnosa Penyakit Padi
- **Platform**: Android (Mobile) berbasis Flutter SDK
- **Fokus Saat Ini**: Integrasi Frontend/UI, Simulasi Sistem Pakar, dan Manajemen Riwayat Diagnosa Sisi Klien.
- **Studi Kasus**: Kelompok Tani Desa Rancapaku, Kecamatan Padakembang, Kabupaten Tasikmalaya.
- **Pengembang**: Muhamad Amirul Rizki
- **Program Studi**: Sistem Informasi
- **Universitas**: Universitas Cipasung Tasikmalaya

---

## 2. Deskripsi Umum Aplikasi
Aplikasi ini dirancang sebagai alat bantu bagi petani dalam mengidentifikasi kemungkinan penyakit pada tanaman padi berdasarkan gejala fisik yang ditemukan di lapangan. Aplikasi ini bertujuan untuk memberikan diagnosis awal secara cepat dan akurat melalui dua metode interaksi:
1. **Diagnosa Manual**: Pengguna memilih daftar gejala secara terstruktur dari daftar yang tersedia.
2. **Chatbot Diagnosa**: Pengguna berinteraksi dengan asisten virtual menggunakan bahasa alami untuk menyampaikan keluhan gejala.

Hasil diagnosis dihitung menggunakan metode **Certainty Factor (CF)** untuk menentukan tingkat keyakinan sistem terhadap hasil deteksi penyakit.

---

## 3. Ruang Lingkup Implementasi Saat Ini
Aplikasi saat ini merupakan prototipe fungsional yang mencakup:
- **Slicing UI**: Implementasi desain fidelitas tinggi (Stitch UI) ke dalam kode Flutter.
- **Navigasi Terintegrasi**: Alur antar layar yang mulus menggunakan *Named Routing* dan *Navigator*.
- **Simulasi Flow Chatbot**: Logika percakapan untuk deteksi gejala berbasis kata kunci.
- **Simulasi CFEngine**: Implementasi algoritma Certainty Factor secara *hardcoded* di sisi klien.
- **Manajemen Riwayat**: Penyimpanan riwayat diagnosa secara sementara (*client-side memory*).

**Belum Diimplementasikan (Pengembangan Lanjutan):**
- Sistem Backend dan Database permanen (Firebase/MySQL).
- Authentication (Login/Register) secara *real-time* ke server.
- Integrasi API eksternal.
- NLP (*Natural Language Processing*) berbasis AI produksi.
- Validasi basis pengetahuan (*Knowledge Base*) final oleh pakar pertanian.

---

## 4. Arsitektur Project
Struktur folder mengikuti pola pemisahan tanggung jawab (*Separation of Concerns*):

- **`lib/models/`**: Berisi struktur data utama seperti `Symptom`, `Disease`, `DiagnosisResult`, dan `DiagnosisHistory`.
- **`lib/services/`**: Berisi layanan logika bisnis utama, termasuk `CFEngine` (mesin inferensi) dan `HistoryService` (manajemen data riwayat).
- **`lib/screens/`**: Berisi seluruh file tampilan UI yang dibagi berdasarkan modul (Auth, Home, Diagnosa, Profil, dll).
- **`lib/controllers/`**: Berisi pengatur logika interaksi, khususnya `ChatbotController` untuk mengelola status percakapan.

---

## 5. Struktur Navigasi Aplikasi
Aplikasi menggunakan alur navigasi searah untuk autentikasi dan navigasi utama berbasis tab:

**Alur Autentikasi:**
`SplashScreen` → `LandingScreen` → `LoginScreen` / `RegisterScreen` → `MainNavigationScreen`

**Navigasi Utama (`MainNavigationScreen`):**
Menggunakan `IndexedStack` untuk menjaga *state* halaman dan `BottomNavigationBar` untuk berpindah antar tab:
1. **Beranda** (`HomeScreen`)
2. **Diagnosa** (Diagnosa Manual via `DiagnosaScreen` atau Chatbot via `ChatbotScreen`)
3. **Riwayat** (`HistoryScreen`)
4. **Profil** (`ProfileScreen`)

---

## 6. Daftar Screen Utama
1. **SplashScreen**: Layar pemuatan awal dengan branding aplikasi.
2. **LandingScreen**: Layar pengantar fitur utama bagi pengguna baru.
3. **Login/RegisterScreen**: Layar autentikasi pengguna (simulasi).
4. **ForgotPassword/CheckEmailScreen**: Layar manajemen pemulihan akun.
5. **HomeScreen**: Dasbor utama dengan ringkasan cuaca, tips, dan akses diagnosa.
6. **DiagnosaScreen**: Form pemilihan gejala manual dengan skala keyakinan.
7. **ChatbotScreen**: Antarmuka percakapan interaktif untuk diagnosa.
8. **ResultScreen**: Menampilkan hasil diagnosa, nilai CF, deskripsi, dan solusi.
9. **HistoryScreen**: Daftar riwayat diagnosa yang pernah dilakukan.
10. **HistoryDetailScreen**: Detail mendalam dari salah satu item riwayat.
11. **ProfileScreen**: Manajemen data diri dan akses menu pendukung.
12. **BantuanScreen**: Halaman FAQ dan panduan penggunaan aplikasi.
13. **AboutAppScreen**: Informasi mengenai metodologi aplikasi dan pengembang.
14. **WaspadaMusimScreen**: Informasi detail mengenai penyakit yang rawan pada musim tertentu.

---

## 7. Alur Diagnosa Manual
1. Pengguna memilih menu "Diagnosa Manual" dari Beranda atau Layar Diagnosa.
2. Sistem menampilkan daftar gejala (`G01` - `G13`).
3. Pengguna memilih tingkat keyakinan untuk setiap gejala yang relevan (Skala: Tidak Tahu - Yakin).
4. Sistem memproses data melalui `CFEngine.calculate()`.
5. Navigasi ke `ResultScreen` untuk menampilkan penyakit dengan skor CF tertinggi.
6. Pengguna menekan "Simpan Hasil", data dikirim ke `HistoryService` dan muncul di `HistoryScreen`.

---

## 8. Alur Chatbot Diagnosa
1. Pengguna mengetik pesan keluhan (contoh: "Daun padi saya menguning").
2. `ChatbotController` melakukan *keyword matching* untuk mendeteksi kode gejala terkait.
3. Chatbot memberikan respon konfirmasi gejala yang terdeteksi.
4. Chatbot meminta pengguna memilih tingkat keyakinan melalui tombol interaktif.
5. Setelah data terkumpul, sistem memanggil mesin inferensi CF.
6. Navigasi otomatis ke `ResultScreen`.

*Catatan: Chatbot berperan sebagai asisten interaktif, bukan penentu diagnosis final tanpa validasi mesin inferensi.*

---

## 9. Penjelasan NLP Sederhana
Aplikasi menggunakan pendekatan NLP berbasis *Rule-based Keyword Matching*:
- **Input Preprocessing**: Mengubah input menjadi huruf kecil dan membersihkan tanda baca.
- **Tokenization & Mapping**: Mencocokkan kata kunci unik dengan basis data gejala.
  - Kata "kuning", "menguning" → Mapping ke `G04` atau `G07`.
  - Kata "kerdil", "pendek" → Mapping ke `G06`.
  - Kata "bercak" → Mapping ke `G01` atau `G09`.
- **Constraint**: Pendekatan ini belum menggunakan model AI eksternal (seperti Gemini atau OpenAI API) guna menjaga performa ringan pada tahap prototipe.

---

## 10. Penjelasan Certainty Factor (CF)
Metode Certainty Factor digunakan untuk menangani ketidakpastian dalam diagnosis.

**Rumus Dasar:**
`CF[H,E] = CF[E] * CF[Rule]`
*Keterangan: CF[E] adalah keyakinan pengguna, CF[Rule] adalah keyakinan pakar.*

**Kombinasi Gejala (CF Combine):**
Jika ditemukan lebih dari satu gejala untuk satu penyakit:
`CF_combine = CF_old + CF_new * (1 - CF_old)`

Sistem akan membandingkan hasil akhir dari semua penyakit (`P01` - `P05`) dan mengambil nilai tertinggi sebagai hasil diagnosis utama.

---

## 11. Knowledge Base (Basis Pengetahuan)
Berikut adalah daftar penyakit dan aturan gejala yang digunakan dalam sistem:

| Kode | Nama Penyakit | Deskripsi Gejala Utama |
|------|---------------|------------------------|
| P01 | Blas | Patah leher, bercak belah ketupat (G01, G02) |
| P02 | Hawar Daun Bakteri | Kresek, lendir bening (G04, G05) |
| P03 | Tungro | Kerdil, daun oranye, wereng hijau (G06, G07, G08) |
| P04 | Bercak Coklat | Bercak biji wijen, Kalium rendah (G09, G10) |
| P05 | Busuk Batang | Batang lanas, tanaman rebah (G11, G12) |

---

## 12. Alur Penyimpanan Riwayat
1. Data dari `ResultScreen` diproses oleh `HistoryService.saveFromResult()`.
2. `HistoryService` menambahkan objek `DiagnosisHistory` baru ke dalam *list*.
3. Menggunakan `notifyListeners()` untuk memberi tahu UI bahwa data telah berubah.
4. `HistoryScreen` melakukan *re-build* dan menampilkan item baru.
5. Data bersifat sementara dalam memori aplikasi (akan hilang jika aplikasi ditutup paksa/restart karena belum ada database lokal/online).

---

## 13. Fitur Pendukung
- **Waspada Musim Ini**: Edukasi mengenai penyakit endemik berdasarkan cuaca.
- **Bantuan (FAQ)**: Menjawab kendala teknis penggunaan aplikasi bagi petani.
- **Tentang Aplikasi**: Penjelasan metodologi CF dan profil tim pengembang.
- **Profile**: Manajemen profil pengguna dan pengaturan akun dasar.

---

## 14. Skenario Pengujian Black Box

| No | Fitur | Skenario Pengujian | Hasil yang Diharapkan | Status |
|----|-------|--------------------|-----------------------|--------|
| 1 | Login | Memasukkan email dan password valid | Masuk ke Beranda | Berhasil |
| 2 | Navigasi | Menekan ikon tab pada Bottom Bar | Berpindah halaman sesuai tab | Berhasil |
| 3 | Diagnosa Manual | Memilih gejala G01 dan G02 | Menampilkan hasil penyakit Blas | Berhasil |
| 4 | Chatbot | Mengetik "Padi saya kerdil" | Chatbot mendeteksi gejala kerdil | Berhasil |
| 5 | Riwayat | Menekan tombol "Simpan Hasil" | Data muncul di daftar riwayat | Berhasil |
| 6 | Detail Riwayat | Menekan tombol "Lihat Detail" | Menampilkan rincian lengkap hasil | Berhasil |
| 7 | Bantuan | Membuka menu Bantuan di Profil | Menampilkan daftar FAQ | Berhasil |

---

## 15. Catatan Pengembangan Lanjutan
Untuk meningkatkan reliabilitas aplikasi, rencana pengembangan berikutnya meliputi:
1. **Persistensi Data**: Implementasi SQLite untuk penyimpanan riwayat lokal dan Firebase Firestore untuk sinkronisasi *cloud*.
2. **Validasi Pakar**: Penyesuaian nilai CF Pakar melalui wawancara mendalam dengan ahli proteksi tanaman padi.
3. **Peningkatan NLP**: Migrasi ke model NLP berbasis AI (misal: Gemini API) untuk memahami konteks kalimat yang lebih kompleks.
4. **Keamanan**: Implementasi JWT atau Firebase Auth untuk sistem login yang aman.
5. **Uji Akurasi**: Melakukan pengujian lapangan dengan membandingkan hasil sistem terhadap diagnosa langsung di lahan sawah.

---
**Tasikmalaya, Mei 2026**
*Sistem Pakar Diagnosa Penyakit Padi - Muhamad Amirul Rizki*
