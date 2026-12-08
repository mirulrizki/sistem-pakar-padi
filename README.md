# 🌾 Sistem Pakar Padi (Pakar Padi)

Aplikasi mobile **Flutter** berbasis **Sistem Pakar (Certainty Factor)** yang dipadukan dengan **AI Vision** dan **Chatbot AI ("Pakar Verdant")** untuk membantu petani mendiagnosis penyakit tanaman padi secara cepat, akurat, dan interaktif—dilengkapi kalkulator dosis pupuk, peringatan dini musiman, riwayat diagnosis tersinkronisasi *cloud*, serta panel manajemen basis pengetahuan untuk admin.

---

## ✨ Fitur Utama

### 1. Fitur Unggulan (Hybrid AI + Sistem Pakar)
* **Diagnosa via Foto (AI Vision + Certainty Factor):** Pengguna mengambil foto tanaman dari kamera/galeri (dengan validasi ukuran maks 2 MB, format JPG/PNG/WebP, serta pengecekan *magic bytes*). Backend AI mengekstrak kandidat gejala visual beserta alasannya, lalu pengguna melakukan konfirmasi gejala & bobot keyakinan sebelum dihitung oleh mesin **Certainty Factor (`CFEngine`)**.
* **Chatbot AI "Pakar Verdant":** Asisten virtual khusus budidaya & penyakit tanaman padi berbasis LLM dengan memori percakapan (10 pesan terakhir) dan normalisasi bahasa petani. Mampu mendeteksi gejala dari percakapan bebas dan memandu proses diagnosis bertahap hingga halaman hasil.
* **Mesin Sistem Pakar Certainty Factor Dinamis:** Menghitung tingkat kepastian penyakit berdasarkan bobot keyakinan pengguna dan bobot pakar ($CF_{rule} = CF_{user} \times CF_{pakar}$) dengan basis pengetahuan yang dimuat dinamis dari **Cloud Firestore** (beserta data bawaan 5 penyakit utama & 13 gejala sebagai *fallback*).
* **Hasil Diagnosis & Rekomendasi Obat:** Menampilkan persentase keyakinan (*confidence ring*), nama ilmiah & lokal, gambar referensi penyakit, deskripsi, gejala terdeteksi, pencegahan, penanganan, serta **rekomendasi obat** lengkap dengan estimasi harga dan tautan pembelian marketplace.

### 2. Fitur Pendukung Pertanian
* **Diagnosa Manual:** Pemilihan gejala langsung beserta skala keyakinan pengguna untuk perhitungan cepat oleh `CFEngine`.
* **Kalkulator Pupuk Padi (Deterministik):** Menghitung kebutuhan hara murni (Nitrogen, Fosfat, Kalium) dan konversi fisik ke pupuk tunggal (**Urea 46%**, **SP-36 36%**, **KCl 60%**) dalam satuan **kg** dan **karung (50 kg)** untuk input luas lahan **Hektar (ha)** maupun **Ekar (ac)**, lengkap dengan opsi kustomisasi dosis hara.
* **Waspada Musim:** Katalog informasi peringatan hama, penyakit, dan perawatan sawah dengan filter kategori (`Semua`, `Hama`, `Penyakit`, `Perawatan`) dan panduan tindakan lapangan.
* **Riwayat Diagnosis Cloud:** Penyimpanan otomatis hasil diagnosis (Manual, Chatbot, Foto) per akun di Firestore, lengkap dengan tampilan detail ulang dan fitur hapus riwayat.

### 3. Panel Admin (Role-Based Access)
* **Dashboard Admin:** Ringkasan statistik jumlah penyakit, gejala, aturan (*rule*), dan pengguna secara *real-time*.
* **Manajemen Basis Pengetahuan (CRUD):** Kelola data **Penyakit** (termasuk obat & gambar referensi), **Gejala**, serta **Rule & Bobot CF Pakar** secara dinamis.
* **Manajemen Pengguna:** Pencarian pengguna, detail profil, dan pengelolaan peran (`user` / `admin`).

### 4. Fitur Standar & Utilitas
* **Autentikasi & Pemulihan Akun:** Registrasi, Login, Logout, dan Lupa Password via Firebase Auth dengan *routing* otomatis berdasarkan peran.
* **Profil Petani & Kustomisasi Avatar:** Edit biodata & detail lokasi/luas sawah, serta 12 pilihan avatar bertema pertanian.
* **Pusat Bantuan (FAQ) & Tentang Aplikasi:** Panduan penggunaan dan informasi metode sistem pakar.

---

## 🏗️ Arsitektur & Tech Stack

```text
┌───────────────────────────┐        HTTPS / REST        ┌──────────────────────────────┐
│   Flutter Mobile Client   │ ─────────────────────────► │   Node.js + Express Backend  │
│  - UI & State Management  │   POST /api/chat           │  - AI Chat & Domain Guard    │
│  - Certainty Factor (CF)  │   POST /api/diagnose-image │  - AI Vision Symptom Extract │
│  - Fertilizer Calculator  │ ◄───────────────────────── │  - Multi-provider AI Router  │
└─────────────┬─────────────┘        JSON Response       └──────────────────────────────┘
              │
              │ Firebase SDK
              ▼
┌───────────────────────────┐
│     Firebase Platform     │
│  - Firebase Auth          │
│  - Cloud Firestore        │
│    (users, diseases,      │
│     symptoms, rules,      │
│     diagnosis_history)    │
└───────────────────────────┘
```

| Lapisan | Teknologi |
| :--- | :--- |
| **Frontend Mobile** | Flutter (Material 3), Dart SDK `^3.10.3` |
| **Backend AI Service** | Node.js (`>=20.0.0`), Express 5, Multer, CORS, Dotenv |
| **AI & Vision** | Google GenAI SDK (`@google/genai`) & OpenAI-compatible AI Providers |
| **Database & Auth** | Firebase Authentication, Cloud Firestore |
| **Paket Utama Flutter** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `http`, `http_parser`, `image_picker`, `url_launcher` |
| **Deployment Backend** | Vercel Serverless / Node.js Server (`backend/vercel.json`) |

---

## 📁 Struktur Folder

```text
app_pakar_padi_development/
├── assets/
│   ├── data/                      # Konfigurasi acuan dosis pupuk (rice_fertilizer_recommendation.json)
│   ├── disease_reference_images/  # Gambar referensi penyakit padi
│   ├── dashboard/, landing/, icons/, images/
├── backend/                       # Backend AI Service (Node.js + Express)
│   ├── api/                       # Entry point serverless (Vercel)
│   ├── providers/                 # Integrasi provider AI (Chat & Vision) & konstanta gejala
│   ├── utils/                     # Utilitas validasi & pemrosesan gambar/JSON
│   ├── server.js                  # Server utama Express (/health, /api/chat, /api/diagnose-image)
│   ├── .env.example               # Template environment variables
│   └── package.json
├── lib/
│   ├── config/                    # Konfigurasi URL backend (backend_config.dart)
│   ├── controllers/               # State controller chatbot (chatbot_controller.dart)
│   ├── models/                    # Model data (diagnosis, vision, fertilizer, obat)
│   ├── screens/                   # Seluruh halaman UI (auth, user, diagnosis, kalkulator, admin)
│   ├── services/                  # CFEngine, VisionService, GeminiChatService, KnowledgeService,
│   │                              # FertilizerCalculatorService, AuthService, HistoryService, dll.
│   ├── utils/                     # Helper (url_launcher_helper.dart)
│   ├── widgets/                   # Komponen UI reusable & animasi
│   └── main.dart
├── test/                          # Unit & widget tests Flutter
├── firestore.rules                # Aturan keamanan Cloud Firestore
└── pubspec.yaml
```

---

## 🚀 Cara Menjalankan Project

### Prasyarat
* **Flutter SDK** (Dart `^3.10.3`) & Android Studio / VS Code
* **Node.js** versi `20.0.0` atau lebih baru
* Proyek **Firebase** (Firebase Auth & Cloud Firestore aktif)

---

### 1. Menjalankan Backend Node.js

Masuk ke folder `backend/`, instal dependensi, dan konfigurasi environment variable:

```bash
cd backend
npm install
```

Salin file `.env.example` menjadi `.env`:

```bash
# Windows (PowerShell)
Copy-Item .env.example .env

# macOS / Linux
cp .env.example .env
```

Buka `backend/.env` dan isi API key sesuai provider AI yang digunakan (`GEMINI_API_KEY`, `BANDEL_API_KEY`, atau `KAGIRO_API_KEY`), lalu jalankan server:

```bash
npm start
```

Secara default, backend berjalan di `http://localhost:3000`. Anda dapat memverifikasinya melalui endpoint:
* `GET http://localhost:3000/health`

---

### 2. Menjalankan Aplikasi Flutter

Kembali ke root project, unduh paket Flutter, lalu jalankan aplikasi:

```bash
flutter pub get
flutter run
```

#### Menggunakan Backend Lokal saat Development
Secara default, aplikasi mengarah ke URL production yang dikonfigurasi di `lib/config/backend_config.dart`. Untuk mengarahkan aplikasi ke backend lokal saat menjalankan di emulator atau perangkat fisik, gunakan `--dart-define`:

```bash
# Untuk Android Emulator (10.0.2.2 mengarah ke localhost host)
flutter run --dart-define=BACKEND_BASE_URL=http://10.0.2.2:3000

# Untuk Perangkat Fisik (ganti dengan IP lokal komputer Anda)
flutter run --dart-define=BACKEND_BASE_URL=http://192.168.1.x:3000
```

#### Menjalankan Pengujian (Tests)
```bash
flutter test
```

---

## 🔒 Catatan Keamanan

* File rahasia seperti `backend/.env` tidak disertakan dalam repositori (sudah diabaikan melalui `.gitignore`). Gunakan `backend/.env.example` sebagai acuan konfigurasi.
* Aturan akses database diatur pada `firestore.rules`.

---

## 📄 Lisensi

Project ini dikembangkan untuk keperluan akademis (Skripsi) dan portfolio pengembangan aplikasi mobile & kecerdasan buatan.
