# BAB IV HASIL DAN PEMBAHASAN

## 4.1 Analisis Prosedur

### 4.1.1 Analisis Prosedur yang Sedang Berjalan

Berdasarkan hasil observasi dan wawancara yang dilakukan di Kelompok Tani Desa Rancapaku, Kecamatan Padakembang, Kabupaten Tasikmalaya, prosedur identifikasi penyakit tanaman padi yang saat ini berjalan masih bersifat konvensional. Petani mengandalkan pengamatan visual secara langsung terhadap kondisi tanaman di lahan sawah dan mencocokkan gejala yang ditemukan dengan pengalaman pribadi atau informasi dari sesama petani.

Apabila petani menemukan gejala yang tidak dapat diidentifikasi secara mandiri, petani akan berkonsultasi dengan Penyuluh Pertanian Lapangan (PPL) atau fasilitator pertanian desa. Namun demikian, keterbatasan jumlah tenaga penyuluh dan luasnya wilayah cakupan menyebabkan proses konsultasi tidak selalu dapat dilakukan secara cepat dan tepat waktu. Keterlambatan dalam identifikasi penyakit berpotensi memperluas area serangan dan menurunkan produktivitas hasil panen.

Prosedur yang sedang berjalan dapat dirangkum sebagai berikut:

1. Petani menemukan gejala abnormal pada tanaman padi di lahan.
2. Petani melakukan identifikasi awal berdasarkan pengalaman pribadi.
3. Jika tidak dapat mengidentifikasi, petani menghubungi PPL atau fasilitator.
4. PPL melakukan kunjungan lapangan untuk verifikasi visual.
5. PPL memberikan rekomendasi penanganan berdasarkan hasil pengamatan.
6. Petani melaksanakan penanganan sesuai rekomendasi.

Kelemahan utama dari prosedur ini adalah ketergantungan pada ketersediaan tenaga ahli, tidak adanya dokumentasi riwayat diagnosis, serta lambatnya respons penanganan akibat prosedur yang bersifat manual dan tidak terdigitalisasi.

### 4.1.2 Analisis Prosedur yang Diusulkan

Untuk mengatasi permasalahan pada prosedur yang sedang berjalan, penelitian ini mengusulkan pengembangan aplikasi sistem pakar berbasis *mobile* Android yang mampu memberikan diagnosis awal penyakit tanaman padi secara mandiri oleh petani. Aplikasi ini dikembangkan menggunakan *framework* Flutter dengan metode *Certainty Factor* (CF) sebagai algoritma mesin inferensi.

Prosedur yang diusulkan melalui aplikasi sistem pakar ini adalah sebagai berikut:

1. Petani membuka aplikasi Sistem Pakar Diagnosa Penyakit Padi pada perangkat Android.
2. Petani memilih metode diagnosis yang tersedia:
   - **Diagnosa Manual**: Petani memilih gejala dari daftar yang tersedia dan menentukan tingkat keyakinan untuk setiap gejala.
   - **Chatbot Diagnosa**: Petani mendeskripsikan gejala menggunakan bahasa alami melalui antarmuka percakapan interaktif.
3. Sistem memproses data gejala menggunakan algoritma *Certainty Factor* untuk menghitung tingkat keyakinan diagnosis.
4. Sistem menampilkan hasil diagnosis berupa nama penyakit, nilai keyakinan dalam persentase, deskripsi penyakit, serta rekomendasi pencegahan dan penanganan.
5. Petani dapat menyimpan hasil diagnosis ke dalam riwayat untuk dokumentasi.

Prosedur yang diusulkan ini memungkinkan petani untuk melakukan identifikasi awal penyakit tanaman padi secara mandiri, cepat, dan terdokumentasi tanpa harus menunggu ketersediaan tenaga penyuluh.

---

## 4.2 Basis Pengetahuan

Basis pengetahuan (*knowledge base*) merupakan komponen fundamental dalam sistem pakar yang menyimpan fakta dan aturan inferensi. Basis pengetahuan pada aplikasi ini disusun berdasarkan hasil wawancara dengan Bapak Iip Irpan selaku Fasilitator Pertanian Desa Rancapaku serta studi literatur patologi tanaman padi.

### 4.2.1 Tabel Penyakit

Sistem pakar ini mencakup lima jenis penyakit utama tanaman padi yang umum ditemukan di wilayah studi kasus. Berikut adalah daftar penyakit yang direpresentasikan dalam basis pengetahuan:

| Kode | Nama Penyakit | Nama Lokal | Deskripsi |
|------|--------------|------------|-----------|
| P01 | Blas (*Pyricularia oryzae*) | Patah Leher | Menyerang daun hingga leher malai, memutus suplai makanan ke bulir padi. |
| P02 | Hawar Daun Bakteri (*Xanthomonas*) | Kresek | Infeksi bakteri yang membuat daun menguning dan mengering seperti tersiram air panas. |
| P03 | Tungro Padi | Kerdil / Merah | Penyakit virus via Wereng Hijau, menyebabkan padi tidak bisa tinggi dan daun oranye. |
| P04 | Bercak Coklat (*Helminthosporium*) | Bercak Wijen | Penanda tanah kurang unsur hara, terutama Kalium, atau drainase buruk. |
| P05 | Busuk Batang (*Sclerotium oryzae*) | Batang Lanas / Rebah | Menyerang pangkal batang yang terendam air, memicu pembusukan dan tanaman roboh. |

**Tabel 4.1** Daftar Penyakit Tanaman Padi dalam Basis Pengetahuan

### 4.2.2 Tabel Gejala

Setiap penyakit diidentifikasi melalui gejala-gejala klinis yang dapat diamati secara visual oleh petani. Terdapat 13 gejala yang direpresentasikan dalam basis pengetahuan sebagai berikut:

| Kode | Deskripsi Gejala |
|------|-----------------|
| G01 | Bercak coklat di daun mirip belah ketupat atau mata memanjang |
| G02 | Tangkai buah atau leher malai membusuk kehitaman dan mudah patah |
| G03 | Gabah banyak yang hampa atau tidak isi |
| G04 | Pinggiran daun menguning dan mengering |
| G05 | Keluar lendir bening kekuningan dari potongan daun |
| G06 | Tanaman kerdil atau tidak mau tinggi |
| G07 | Daun berubah warna jadi kuning kemerahan |
| G08 | Banyak kutu hijau kecil atau Wereng Hijau |
| G09 | Bercak coklat kecil bulat seperti biji wijen |
| G10 | Daun kering semua dan tampak kusam |
| G11 | Pelepah batang bawah dekat air hitam membusuk |
| G12 | Tanaman sangat mudah roboh atau rebah |
| G13 | Pertumbuhan macet dan kurang sehat |

**Tabel 4.2** Daftar Gejala Penyakit Tanaman Padi

### 4.2.3 Tabel Nilai Keyakinan

Tingkat keyakinan pengguna (*CF User*) terhadap gejala yang diamati direpresentasikan dalam empat skala sebagai berikut:

| Tingkat Keyakinan | Nilai CF User |
|-------------------|---------------|
| Tidak Tahu | 0,2 |
| Sedikit Yakin | 0,4 |
| Cukup Yakin | 0,6 |
| Yakin | 0,8 |

**Tabel 4.3** Skala Tingkat Keyakinan Pengguna

Skala ini dirancang agar mudah dipahami oleh petani tanpa memerlukan pengetahuan teknis mengenai probabilitas. Pengguna cukup memilih tingkat keyakinan yang paling sesuai dengan kondisi gejala yang diamati di lapangan.

### 4.2.4 Tabel Keputusan

Tabel keputusan menunjukkan hubungan antara gejala dengan penyakit beserta nilai bobot keyakinan pakar (*CF Pakar*) yang diberikan oleh pakar untuk setiap relasi gejala-penyakit:

| Kode Penyakit | Kode Gejala | CF Pakar |
|---------------|-------------|----------|
| P01 (Blas) | G01 | 0,8 |
| P01 (Blas) | G02 | 0,9 |
| P01 (Blas) | G03 | 0,4 |
| P02 (Hawar Daun Bakteri) | G04 | 0,8 |
| P02 (Hawar Daun Bakteri) | G05 | 0,9 |
| P02 (Hawar Daun Bakteri) | G10 | 0,5 |
| P03 (Tungro Padi) | G06 | 0,8 |
| P03 (Tungro Padi) | G07 | 0,9 |
| P03 (Tungro Padi) | G08 | 0,6 |
| P04 (Bercak Coklat) | G09 | 0,8 |
| P04 (Bercak Coklat) | G10 | 0,5 |
| P04 (Bercak Coklat) | G03 | 0,4 |
| P04 (Bercak Coklat) | G13 | 0,3 |
| P05 (Busuk Batang) | G11 | 0,8 |
| P05 (Busuk Batang) | G12 | 0,7 |
| P05 (Busuk Batang) | G13 | 0,3 |

**Tabel 4.4** Tabel Keputusan Relasi Gejala-Penyakit dan Nilai CF Pakar

### 4.2.5 Representasi Aturan

Basis pengetahuan direpresentasikan dalam bentuk aturan produksi (*production rules*) dengan format IF-THEN sebagai berikut:

**Aturan 1 — Blas (P01):**
IF G01 (Bercak belah ketupat, CF=0,8)
AND G02 (Leher malai membusuk, CF=0,9)
AND G03 (Gabah hampa, CF=0,4)
THEN P01 Blas

**Aturan 2 — Hawar Daun Bakteri (P02):**
IF G04 (Pinggiran daun menguning, CF=0,8)
AND G05 (Keluar lendir bening, CF=0,9)
AND G10 (Daun kering kusam, CF=0,5)
THEN P02 Hawar Daun Bakteri

**Aturan 3 — Tungro Padi (P03):**
IF G06 (Tanaman kerdil, CF=0,8)
AND G07 (Daun kuning kemerahan, CF=0,9)
AND G08 (Wereng Hijau, CF=0,6)
THEN P03 Tungro Padi

**Aturan 4 — Bercak Coklat (P04):**
IF G09 (Bercak biji wijen, CF=0,8)
AND G10 (Daun kering kusam, CF=0,5)
AND G03 (Gabah hampa, CF=0,4)
AND G13 (Pertumbuhan macet, CF=0,3)
THEN P04 Bercak Coklat

**Aturan 5 — Busuk Batang (P05):**
IF G11 (Pelepah batang busuk, CF=0,8)
AND G12 (Tanaman mudah roboh, CF=0,7)
AND G13 (Pertumbuhan macet, CF=0,3)
THEN P05 Busuk Batang

### 4.2.6 Perhitungan Certainty Factor

Metode *Certainty Factor* (CF) digunakan untuk menangani ketidakpastian dalam proses diagnosis. Perhitungan dilakukan melalui dua tahap utama:

**Tahap 1 — Perhitungan CF Gejala Tunggal:**

$$CF[H,E] = CF_{user} \times CF_{pakar}$$

Di mana $CF_{user}$ adalah nilai keyakinan pengguna dan $CF_{pakar}$ adalah bobot keyakinan yang diberikan pakar terhadap gejala tersebut.

**Tahap 2 — Kombinasi CF (CF Combine):**

Apabila terdapat lebih dari satu gejala untuk satu penyakit, nilai CF digabungkan secara iteratif menggunakan rumus:

$$CF_{combine}(CF_1, CF_2) = CF_1 + CF_2 \times (1 - CF_1)$$

**Contoh Perhitungan — Skenario Blas (P01):**

Input pengguna: G01 = Yakin (0,8), G02 = Yakin (0,8), G03 = Cukup Yakin (0,6)

Langkah 1: Hitung CF masing-masing gejala
- CF(G01) = 0,8 × 0,8 = 0,64
- CF(G02) = 0,8 × 0,9 = 0,72
- CF(G03) = 0,6 × 0,4 = 0,24

Langkah 2: Kombinasikan CF secara iteratif
- CF_combine(G01, G02) = 0,64 + 0,72 × (1 - 0,64) = 0,64 + 0,2592 = 0,8992
- CF_combine(hasil, G03) = 0,8992 + 0,24 × (1 - 0,8992) = 0,8992 + 0,02419 = 0,92339

Hasil akhir: **CF = 0,9234 atau 92,34%**

Interpretasi: Sistem memiliki tingkat keyakinan sebesar 92,34% bahwa tanaman padi terdiagnosis penyakit Blas berdasarkan gejala yang diinputkan.

---


## 4.3 Implementasi Sistem

Implementasi sistem merupakan tahapan pengembangan aplikasi berdasarkan hasil analisis dan perancangan. Aplikasi dikembangkan menggunakan *framework* Flutter dengan bahasa Dart dan dijalankan pada platform Android. Pada tahap prototipe, seluruh pemrosesan data dilakukan secara *client-side* tanpa *backend server* atau basis data permanen.

### 4.3.1 Implementasi Antarmuka Aplikasi

Antarmuka dirancang dengan pendekatan desain modern bertema pertanian menggunakan skema warna hijau sebagai identitas visual utama.

**a. Splash Screen dan Landing Screen**

Splash Screen menampilkan branding aplikasi saat pertama kali dijalankan, diikuti Landing Screen yang menyajikan pengantar fitur utama.

[Gambar 4.1 Splash Screen]

[Gambar 4.2 Landing Screen]

**b. Layar Autentikasi**

Layar autentikasi terdiri dari Login Screen dan Register Screen. Pada tahap prototipe, autentikasi bersifat simulasi dan belum terhubung dengan *backend*.

[Gambar 4.3 Login Screen]

[Gambar 4.4 Register Screen]

**c. Beranda (Home Screen)**

Beranda menampilkan ringkasan informasi, akses cepat ke fitur diagnosa, tips pertanian, dan informasi area.

[Gambar 4.5 Home Screen]

**d. Navigasi Utama**

Aplikasi menggunakan *Bottom Navigation Bar* dengan empat tab: Beranda, Diagnosa, Riwayat, dan Profil, diimplementasikan menggunakan `IndexedStack` untuk menjaga *state* halaman.

### 4.3.2 Implementasi Diagnosa Manual

Fitur Diagnosa Manual memungkinkan pengguna memilih gejala secara terstruktur dari 13 gejala yang dikelompokkan ke dalam empat kategori visual: Gejala Daun, Gejala Malai dan Gabah, Gejala Batang, serta Gejala Pertumbuhan dan Hama.

Untuk setiap gejala yang dipilih, pengguna menentukan tingkat keyakinan melalui *Choice Chips* interaktif: Tidak Tahu (0,2), Sedikit Yakin (0,4), Cukup Yakin (0,6), dan Yakin (0,8). Setelah memilih minimal satu gejala, pengguna menekan "Proses Diagnosa" dan sistem menampilkan animasi *loading* selama 1,8 detik sebelum menampilkan hasil.

[Gambar 4.6 Diagnosa Manual — Daftar Gejala]

[Gambar 4.7 Diagnosa Manual — Pemilihan Tingkat Keyakinan]

[Gambar 4.8 Diagnosa Manual — Animasi Loading]

### 4.3.3 Implementasi Chatbot Diagnosa

Chatbot Diagnosa menggunakan pendekatan NLP sederhana berbasis *keyword matching* bertingkat. Alur kerja chatbot terdiri dari beberapa tahapan: (1) *Greeting* — chatbot menyapa pengguna dan meminta deskripsi gejala, (2) *Input Gejala* — chatbot mencocokkan kata kunci dengan basis data gejala, (3) *Klarifikasi* — jika ditemukan kata kunci ambigu (misalnya "daun kuning" yang dapat merujuk ke G04 atau G07), chatbot menampilkan opsi klarifikasi agar pengguna dapat memilih gejala yang lebih spesifik, (4) *Konfirmasi* — chatbot menampilkan daftar gejala terdeteksi dan meminta konfirmasi pengguna, (5) *Input Keyakinan* — chatbot meminta tingkat keyakinan untuk setiap gejala yang telah dikonfirmasi, dan (6) *Hasil* — sistem memanggil CFEngine dan mengarahkan pengguna ke layar hasil diagnosis.

Pendekatan *keyword matching* bertingkat ini dirancang agar cukup toleran terhadap variasi input petani tanpa memerlukan model AI eksternal, sehingga aplikasi tetap ringan dan dapat berjalan secara *offline*.

[Gambar 4.9 Chatbot Diagnosa — Percakapan Awal]

[Gambar 4.10 Chatbot Diagnosa — Klarifikasi Gejala Ambigu]

[Gambar 4.11 Chatbot Diagnosa — Konfirmasi dan Input Keyakinan]

### 4.3.4 Implementasi Hasil Diagnosa

Layar hasil diagnosa (*Result Screen*) menampilkan informasi diagnosis secara komprehensif: nama penyakit (ilmiah dan lokal), nilai *Certainty Factor* dalam persentase, deskripsi penyakit, gejala yang terdeteksi, serta rekomendasi pencegahan dan penanganan.

Pengguna dapat menyimpan hasil diagnosis ke riwayat melalui tombol "Simpan Hasil Diagnosa" atau melakukan diagnosis ulang melalui tombol "Diagnosa Lagi". Jika metode diagnosis adalah Diagnosa Manual, menekan "Diagnosa Lagi" akan mereset seluruh pilihan gejala secara otomatis.

[Gambar 4.12 Result Screen — Hasil Diagnosa Penyakit]

[Gambar 4.13 Result Screen — Rekomendasi Penanganan]

### 4.3.5 Implementasi Riwayat Diagnosa

Fitur riwayat diagnosa memungkinkan pengguna melihat kembali hasil diagnosis sebelumnya. Data dikelola oleh `HistoryService` yang diimplementasikan sebagai *Singleton* menggunakan pola *ChangeNotifier*. Setiap item menyimpan tanggal diagnosis, metode (Manual/Chatbot), nama penyakit, dan nilai CF.

Pada tahap prototipe, data riwayat disimpan secara sementara dalam memori aplikasi (*client-side*) dan akan hilang apabila aplikasi ditutup paksa. Implementasi penyimpanan permanen direncanakan sebagai pengembangan lanjutan.

[Gambar 4.14 History Screen — Daftar Riwayat Diagnosa]

[Gambar 4.15 History Detail Screen — Detail Riwayat]

### 4.3.6 Implementasi Profil dan Fitur Pendukung

Layar Profil menyediakan akses ke informasi pengguna dan fitur pendukung: Bantuan (FAQ), Tentang Aplikasi, dan Waspada Musim Ini.

[Gambar 4.16 Profile Screen]

[Gambar 4.17 Bantuan Screen]

[Gambar 4.18 Tentang Aplikasi Screen]

---

## 4.4 Pengujian Sistem

### 4.4.1 Pengujian Black Box

| No | Fitur | Skenario | Hasil Diharapkan | Status |
|----|-------|----------|------------------|--------|
| 1 | Login | Email dan password valid | Masuk ke Beranda | ✓ Berhasil |
| 2 | Register | Isi form pendaftaran lengkap | Diarahkan ke Login | ✓ Berhasil |
| 3 | Navigasi Tab | Tekan ikon tab pada Bottom Navigation | Pindah halaman sesuai tab | ✓ Berhasil |
| 4 | Manual — Pilih Gejala | Pilih gejala G01 dan G02 | Chip keyakinan aktif | ✓ Berhasil |
| 5 | Manual — Proses | Klik Proses Diagnosa setelah pilih gejala | Loading muncul, lalu hasil ditampilkan | ✓ Berhasil |
| 6 | Manual — Validasi | Klik Proses Diagnosa tanpa gejala | SnackBar peringatan muncul | ✓ Berhasil |
| 7 | Manual — Reset | Klik Diagnosa Lagi setelah hasil | Seluruh pilihan gejala direset | ✓ Berhasil |
| 8 | Chatbot — Input | Ketik "Padi saya kerdil" | Chatbot mendeteksi gejala kerdil | ✓ Berhasil |
| 9 | Chatbot — Klarifikasi | Ketik "daun kuning" | Opsi klarifikasi ditampilkan | ✓ Berhasil |
| 10 | Simpan Riwayat | Klik Simpan Hasil Diagnosa | Data muncul di daftar riwayat | ✓ Berhasil |
| 11 | Detail Riwayat | Klik item riwayat | Detail lengkap ditampilkan | ✓ Berhasil |
| 12 | Bantuan | Buka Bantuan dari Profil | Daftar FAQ ditampilkan | ✓ Berhasil |
| 13 | Tentang Aplikasi | Buka Tentang Aplikasi | Info metodologi ditampilkan | ✓ Berhasil |

**Tabel 4.5** Hasil Pengujian *Black Box*

### 4.4.2 Pengujian Skenario Penyakit Certainty Factor

Pengujian skenario dilakukan untuk memvalidasi akurasi perhitungan algoritma *Certainty Factor* pada setiap penyakit dalam basis pengetahuan.

**Skenario 1 — Blas (P01):**
- Input: G01 = Yakin (0,8), G02 = Yakin (0,8), G03 = Cukup Yakin (0,6)
- CF(G01) = 0,8 × 0,8 = 0,64; CF(G02) = 0,8 × 0,9 = 0,72; CF(G03) = 0,6 × 0,4 = 0,24
- CF_combine(G01,G02) = 0,64 + 0,72 × (1 − 0,64) = 0,8992
- CF_combine(hasil,G03) = 0,8992 + 0,24 × (1 − 0,8992) = **0,9234 (92,34%)**
- **Hasil Sistem: P01 Blas — 92,34%** ✓ Sesuai

**Skenario 2 — Hawar Daun Bakteri (P02):**
- Input: G04 = Yakin (0,8), G05 = Yakin (0,8), G10 = Cukup Yakin (0,6)
- CF(G04) = 0,64; CF(G05) = 0,72; CF(G10) = 0,6 × 0,5 = 0,30
- CF_combine = 0,8992 → **0,9294 (92,94%)**
- **Hasil Sistem: P02 Hawar Daun Bakteri — 92,94%** ✓ Sesuai

**Skenario 3 — Tungro Padi (P03):**
- Input: G06 = Yakin (0,8), G07 = Yakin (0,8), G08 = Cukup Yakin (0,6)
- CF(G06) = 0,64; CF(G07) = 0,72; CF(G08) = 0,6 × 0,6 = 0,36
- CF_combine = 0,8992 → **0,9355 (93,55%)**
- **Hasil Sistem: P03 Tungro Padi — 93,55%** ✓ Sesuai

**Skenario 4 — Bercak Coklat (P04):**
- Input: G09 = Yakin (0,8), G10 = Cukup Yakin (0,6), G03 = Sedikit Yakin (0,4), G13 = Cukup Yakin (0,6)
- CF(G09) = 0,64; CF(G10) = 0,30; CF(G03) = 0,4 × 0,4 = 0,16; CF(G13) = 0,6 × 0,3 = 0,18
- CF_combine = 0,748 → 0,7883 → **0,8264 (82,64%)**
- **Hasil Sistem: P04 Bercak Coklat — 82,64%** ✓ Sesuai

**Skenario 5 — Busuk Batang (P05):**
- Input: G11 = Yakin (0,8), G12 = Yakin (0,8), G13 = Cukup Yakin (0,6)
- CF(G11) = 0,64; CF(G12) = 0,8 × 0,7 = 0,56; CF(G13) = 0,18
- CF_combine = 0,8416 → **0,8701 (87,01%)**
- **Hasil Sistem: P05 Busuk Batang — 87,01%** ✓ Sesuai

**Rekapitulasi Hasil Pengujian:**

| No | Skenario | Gejala Input | Hasil Sistem | Nilai CF | Status |
|----|----------|-------------|--------------|----------|--------|
| 1 | Blas | G01 (Yakin), G02 (Yakin), G03 (Cukup Yakin) | P01 Blas | 92,34% | ✓ Sesuai |
| 2 | Hawar Daun Bakteri | G04 (Yakin), G05 (Yakin), G10 (Cukup Yakin) | P02 Hawar Daun Bakteri | 92,94% | ✓ Sesuai |
| 3 | Tungro Padi | G06 (Yakin), G07 (Yakin), G08 (Cukup Yakin) | P03 Tungro Padi | 93,55% | ✓ Sesuai |
| 4 | Bercak Coklat | G09 (Yakin), G10 (C.Yakin), G03 (S.Yakin), G13 (C.Yakin) | P04 Bercak Coklat | 82,64% | ✓ Sesuai |
| 5 | Busuk Batang | G11 (Yakin), G12 (Yakin), G13 (Cukup Yakin) | P05 Busuk Batang | 87,01% | ✓ Sesuai |

**Tabel 4.6** Rekapitulasi Hasil Pengujian Skenario *Certainty Factor*

### 4.4.3 Pembahasan Hasil Pengujian

Berdasarkan hasil pengujian yang telah dilakukan, dapat disimpulkan beberapa temuan penting sebagai berikut:

**1. Validasi Fungsionalitas Aplikasi**

Seluruh fitur utama aplikasi yang diuji melalui metode *Black Box Testing* menunjukkan hasil yang sesuai dengan spesifikasi yang diharapkan. Kedua metode diagnosis (Manual dan Chatbot) berhasil mengidentifikasi penyakit dengan benar berdasarkan gejala yang diinputkan. Fitur pendukung seperti riwayat diagnosis, bantuan, dan informasi aplikasi juga berfungsi sebagaimana mestinya.

**2. Akurasi Perhitungan Certainty Factor**

Kelima skenario pengujian menghasilkan diagnosis yang sesuai dengan penyakit yang diharapkan, dengan tingkat akurasi 100% (5 dari 5 skenario berhasil). Nilai *Certainty Factor* yang dihasilkan berkisar antara 82,64% hingga 93,55%, menunjukkan bahwa algoritma CF dapat memberikan tingkat keyakinan yang memadai untuk diagnosis awal penyakit tanaman padi.

Penyakit Bercak Coklat (P04) memiliki nilai CF terendah (82,64%) dibandingkan skenario lainnya. Hal ini disebabkan oleh: (a) jumlah gejala yang lebih banyak (4 gejala) dengan nilai CF Pakar yang relatif rendah pada beberapa gejala (G03 = 0,4 dan G13 = 0,3), serta (b) salah satu gejala (G03) diinputkan dengan tingkat keyakinan "Sedikit Yakin" (0,4).

**3. Efektivitas Chatbot NLP Sederhana**

Chatbot berhasil mendeteksi gejala dari input bahasa alami pengguna menggunakan pendekatan *keyword matching* bertingkat. Fitur klarifikasi ambigu membantu mempersempit gejala secara akurat tanpa memerlukan model NLP berbasis AI eksternal. Pendekatan ini dinilai cukup efektif untuk tahap prototipe, meskipun memiliki keterbatasan dalam memahami variasi kalimat yang lebih kompleks.

**4. Keterbatasan Prototipe**

Sebagai prototipe, aplikasi ini memiliki beberapa keterbatasan yang perlu diperhatikan:

- Data riwayat diagnosis masih bersifat sementara dalam memori aplikasi (*client-side*) dan belum tersimpan secara permanen.
- Sistem autentikasi (login dan registrasi) masih bersifat simulasi dan belum terhubung dengan *backend server*.
- Basis pengetahuan yang digunakan masih terbatas pada lima jenis penyakit tanaman padi.
- Pendekatan NLP pada chatbot masih berbasis *keyword matching* sederhana dan belum menggunakan model *machine learning* atau API eksternal.

Meskipun terdapat keterbatasan tersebut, aplikasi ini telah berhasil membuktikan bahwa metode *Certainty Factor* dapat diimplementasikan secara efektif dalam sistem pakar diagnosis penyakit tanaman padi berbasis *mobile*, serta mampu memberikan hasil diagnosis awal yang akurat dan informatif bagi petani.
