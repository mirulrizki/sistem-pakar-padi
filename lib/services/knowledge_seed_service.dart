import 'package:cloud_firestore/cloud_firestore.dart';

class KnowledgeSeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> seedKnowledgeBase() async {
    try {
      // 1. Protection check against re-seeding
      final diseasesCheck = await _db.collection('diseases').limit(1).get();
      final symptomsCheck = await _db.collection('symptoms').limit(1).get();
      final rulesCheck = await _db.collection('rules').limit(1).get();

      if (diseasesCheck.docs.isNotEmpty ||
          symptomsCheck.docs.isNotEmpty ||
          rulesCheck.docs.isNotEmpty) {
        return 'Basis pengetahuan sudah ada di Firestore DEV. Seeding dibatalkan untuk mencegah overwrite.';
      }

      // 2. Prepare Data (Persis dari source code)
      final List<Map<String, dynamic>> diseases = [
        {
          'id': 'P01',
          'name': 'Blas (Pyricularia oryzae)',
          'localName': 'Patah Leher',
          'description':
              'Menyerang daun hingga leher malai, memutus suplai makanan ke bulir padi.',
          'prevention': [
            'Kurangi Urea saat hujan.',
            'Gunakan sistem tanam Jajar Legowo.',
          ],
          'treatment': [
            'Gunakan Fungisida Trisiklazol.',
            'Gunakan ekstrak daun sirih organik.',
            'Segera cek leher malai saat padi bunting.',
          ],
          'medicines': [
            {
              "name": "Bahan Aktif: Trisiklazol + Propikonazol",
              "description": "Fungisida untuk membantu pengendalian penyakit blas. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Filia 525 SE) dan rekomendasi petugas pertanian.",
              "minPrice": 140000,
              "maxPrice": 170000,
              "unit": "botol 250 ml",
              "priceUpdatedAt": Timestamp.now()
            }
          ],
        },
        {
          'id': 'P02',
          'name': 'Hawar Daun Bakteri (Xanthomonas)',
          'localName': 'Kresek',
          'description':
              'Infeksi bakteri yang membuat daun menguning dan mengering seperti tersiram air panas.',
          'prevention': [
            'Sistem drainase macak-macak.',
            'Gunakan benih Inpari 32.',
          ],
          'treatment': [
            'Bakterisida Streptomisin (Bukan fungisida).',
            'Jangan tebar pupuk saat embun masih ada.',
          ],
          'medicines': [
            {
              "name": "Bahan Aktif: Streptomisin Sulfat",
              "description": "Bakterisida untuk membantu pengendalian hawar daun bakteri pada padi. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Agrept 20 WP) dan rekomendasi petugas pertanian.",
              "minPrice": 32000,
              "maxPrice": 38000,
              "unit": "sachet 50 g",
              "priceUpdatedAt": Timestamp.now()
            }
          ],
        },
        {
          'id': 'P03',
          'name': 'Tungro Padi',
          'localName': 'Kerdil / Merah',
          'description':
              'Penyakit virus via Wereng Hijau, menyebabkan padi tidak bisa tinggi dan daun oranye.',
          'prevention': ['Tanam serempak.', 'Bersihkan gulma pematang.'],
          'treatment': [
            'Tidak bisa diobati secara langsung.',
            'Cabut padi kerdil.',
            'Semprot insektisida Imidakloprid untuk werengnya.',
          ],
          'medicines': [
            {
              "name": "Pengendalian Vektor: Imidakloprid",
              "description": "Insektisida untuk membantu mengendalikan wereng hijau sebagai vektor penular virus Tungro (Contoh: Confidor 5 WP). Pestisida tidak menyembuhkan tanaman yang telah terinfeksi virus.",
              "minPrice": 23500,
              "maxPrice": 45000,
              "unit": "sachet 100 g",
              "priceUpdatedAt": Timestamp.now()
            }
          ],
        },
        {
          'id': 'P04',
          'name': 'Bercak Coklat (Helminthosporium)',
          'localName': 'Bercak Wijen',
          'description':
              'Penanda tanah kurang unsur hara, terutama Kalium, atau drainase buruk.',
          'prevention': [
            'Pupuk berimbang.',
            'Tambah unsur KCl.',
            'Perbaiki drainase.',
          ],
          'treatment': [
            'Fungisida Mankozeb.',
            'Segera tambah pupuk kandang matang jika bercak muncul.',
          ],
          'medicines': [
            {
              "name": "Bahan Aktif: Pikosistrobin + Siprokonazol",
              "description": "Fungisida untuk membantu pengendalian penyakit bercak coklat pada padi akibat Helminthosporium oryzae. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Acapela System 280 SC) dan rekomendasi petugas pertanian.",
              "minPrice": 105000,
              "maxPrice": 121000,
              "unit": "botol 100 ml",
              "priceUpdatedAt": Timestamp.now()
            }
          ],
        },
        {
          'id': 'P05',
          'name': 'Busuk Batang (Sclerotium oryzae)',
          'localName': 'Batang Lanas / Rebah',
          'description':
              'Menyerang pangkal batang yang terendam air, memicu pembusukan dan tanaman roboh.',
          'prevention': [
            'Bakar atau komposkan sisa jerami.',
            'Genangan air rendah.',
          ],
          'treatment': [
            'Keringkan petakan sawah.',
            'Semprot Heksakonazol fokus ke pangkal batang bawah.',
          ],
          'medicines': [
            {
              "name": "Bahan Aktif: Difenokonazol",
              "description": "Fungisida untuk membantu pengendalian penyakit busuk batang pada padi. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Score 250 EC) dan rekomendasi petugas pertanian.",
              "minPrice": 175000,
              "maxPrice": 225000,
              "unit": "botol 250 ml",
              "priceUpdatedAt": Timestamp.now()
            }
          ],
        },
      ];

      final List<Map<String, dynamic>> symptoms = [
        {
          'id': 'G01',
          'description':
              'Bercak coklat di daun mirip belah ketupat atau mata memanjang.',
        },
        {
          'id': 'G02',
          'description':
              'Tangkai buah atau leher malai membusuk kehitaman dan mudah patah.',
        },
        {'id': 'G03', 'description': 'Gabah banyak yang hampa atau tidak isi.'},
        {
          'id': 'G04',
          'description':
              'Pinggiran daun menguning dan mengering mulai dari ujung.',
        },
        {
          'id': 'G05',
          'description':
              'Keluar lendir bening kekuningan yang agak bau dari potongan daun.',
        },
        {
          'id': 'G06',
          'description':
              'Tanaman kerdil atau tidak mau tinggi dan anakan sedikit.',
        },
        {
          'id': 'G07',
          'description':
              'Daun berubah warna jadi kuning kemerahan atau oranye pada daun muda.',
        },
        {
          'id': 'G08',
          'description':
              'Banyak kutu hijau kecil atau Wereng Hijau di sekitar tanaman.',
        },
        {
          'id': 'G09',
          'description':
              'Bercak coklat kecil bulat atau oval merata di daun seperti biji wijen.',
        },
        {'id': 'G10', 'description': 'Daun kering semua dan tampak kusam.'},
        {
          'id': 'G11',
          'description': 'Pelepah batang bawah dekat air hitam dan membusuk.',
        },
        {
          'id': 'G12',
          'description':
              'Tanaman sangat mudah roboh atau rebah terkena angin/hujan.',
        },
        {
          'id': 'G13',
          'description':
              'Pertumbuhan macet dan tanaman tampak kurang sehat secara umum.',
        },
      ];

      final List<Map<String, dynamic>> rules = [
        {'diseaseId': 'P01', 'symptomId': 'G01', 'cfPakar': 0.8},
        {'diseaseId': 'P01', 'symptomId': 'G02', 'cfPakar': 0.9},
        {'diseaseId': 'P01', 'symptomId': 'G03', 'cfPakar': 0.4},
        {'diseaseId': 'P02', 'symptomId': 'G04', 'cfPakar': 0.8},
        {'diseaseId': 'P02', 'symptomId': 'G05', 'cfPakar': 0.9},
        {'diseaseId': 'P02', 'symptomId': 'G10', 'cfPakar': 0.5},
        {'diseaseId': 'P03', 'symptomId': 'G06', 'cfPakar': 0.8},
        {'diseaseId': 'P03', 'symptomId': 'G07', 'cfPakar': 0.9},
        {'diseaseId': 'P03', 'symptomId': 'G08', 'cfPakar': 0.6},
        {'diseaseId': 'P04', 'symptomId': 'G09', 'cfPakar': 0.8},
        {'diseaseId': 'P04', 'symptomId': 'G10', 'cfPakar': 0.5},
        {'diseaseId': 'P04', 'symptomId': 'G03', 'cfPakar': 0.4},
        {'diseaseId': 'P04', 'symptomId': 'G13', 'cfPakar': 0.3},
        {'diseaseId': 'P05', 'symptomId': 'G11', 'cfPakar': 0.8},
        {'diseaseId': 'P05', 'symptomId': 'G12', 'cfPakar': 0.7},
        {'diseaseId': 'P05', 'symptomId': 'G13', 'cfPakar': 0.3},
      ];

      // 3. WriteBatch execution
      final batch = _db.batch();

      for (var d in diseases) {
        final docRef = _db.collection('diseases').doc(d['id'] as String);
        batch.set(docRef, d);
      }

      for (var s in symptoms) {
        final docRef = _db.collection('symptoms').doc(s['id'] as String);
        batch.set(docRef, s);
      }

      for (var r in rules) {
        final docId = '${r['diseaseId']}_${r['symptomId']}';
        final docRef = _db.collection('rules').doc(docId);
        batch.set(docRef, r);
      }

      await batch.commit();

      final totalDocs = diseases.length + symptoms.length + rules.length;
      return 'Berhasil menyalin $totalDocs dokumen (${diseases.length} Penyakit, ${symptoms.length} Gejala, ${rules.length} Rule) ke Firestore DEV.';
    } catch (e) {
      throw Exception('Gagal melakukan seeding basis pengetahuan: $e');
    }
  }
}
