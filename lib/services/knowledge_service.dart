import 'package:cloud_firestore/cloud_firestore.dart';
import 'cf_engine.dart';
import 'symptom_service.dart';
import '../models/models.dart' show MedicineRecommendation;

class KnowledgeBaseData {
  final List<Disease> diseases;
  final List<Symptom> symptoms;
  final List<Rule> rules;

  KnowledgeBaseData({
    required this.diseases,
    required this.symptoms,
    required this.rules,
  });
}

class VerificationResult {
  final bool isIdentical;
  final int diseaseCount;
  final int symptomCount;
  final int ruleCount;
  final List<String> mismatches;

  VerificationResult({
    required this.isIdentical,
    required this.diseaseCount,
    required this.symptomCount,
    required this.ruleCount,
    required this.mismatches,
  });
}

class KnowledgeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // READ-ONLY: Load diseases from Firestore
  Future<List<Disease>> loadDiseases() async {
    try {
      final snapshot = await _db.collection('diseases').get();
      final List<Disease> diseases = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Integrity check: missing required fields
        if (!data.containsKey('id') ||
            data['id'] == null ||
            (data['id'] as String).isEmpty) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "id".',
          );
        }
        if (!data.containsKey('name') || data['name'] == null) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "name".',
          );
        }
        if (!data.containsKey('localName') || data['localName'] == null) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "localName".',
          );
        }
        if (!data.containsKey('description') || data['description'] == null) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "description".',
          );
        }
        if (!data.containsKey('prevention') || data['prevention'] == null) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "prevention".',
          );
        }
        if (!data.containsKey('treatment') || data['treatment'] == null) {
          throw Exception(
            'Dokumen penyakit "${doc.id}" kehilangan field "treatment".',
          );
        }

        final disease = Disease(
          id: data['id'] as String,
          name: data['name'] as String,
          localName: data['localName'] as String,
          description: data['description'] as String,
          prevention: List<String>.from(data['prevention']),
          treatment: List<String>.from(data['treatment']),
          medicines: data['medicines'] != null
              ? (data['medicines'] as List)
                  .map((e) => MedicineRecommendation.fromMap(
                      e as Map<String, dynamic>))
                  .toList()
              : [],
          diseaseImageUrl: data['diseaseImageUrl']?.toString(),
          diseaseImageAsset: data['diseaseImageAsset']?.toString(),
          diseaseImageCredit: data['diseaseImageCredit']?.toString(),
          diseaseImageSourceUrl: data['diseaseImageSourceUrl']?.toString(),
        );

        diseases.add(disease);
      }

      diseases.sort((a, b) => a.id.compareTo(b.id));

      return diseases;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memuat penyakit dari Firestore: $e');
    }
  }

  // READ-ONLY: Load symptoms from Firestore
  Future<List<Symptom>> loadSymptoms() async {
    try {
      final snapshot = await _db.collection('symptoms').get();
      final List<Symptom> symptoms = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Integrity check: missing required fields
        if (!data.containsKey('id') ||
            data['id'] == null ||
            (data['id'] as String).isEmpty) {
          throw Exception('Dokumen gejala "${doc.id}" kehilangan field "id".');
        }
        if (!data.containsKey('description') || data['description'] == null) {
          throw Exception(
            'Dokumen gejala "${doc.id}" kehilangan field "description".',
          );
        }

        symptoms.add(
          Symptom(
            id: data['id'] as String,
            description: data['description'] as String,
          ),
        );
      }

      symptoms.sort((a, b) => a.id.compareTo(b.id));
      return symptoms;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memuat gejala dari Firestore: $e');
    }
  }

  // READ-ONLY: Load rules from Firestore
  Future<List<Rule>> loadRules() async {
    try {
      final snapshot = await _db.collection('rules').get();
      final List<Rule> rules = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Integrity check: missing required fields
        if (!data.containsKey('diseaseId') || data['diseaseId'] == null) {
          throw Exception(
            'Dokumen rule "${doc.id}" kehilangan field "diseaseId".',
          );
        }
        if (!data.containsKey('symptomId') || data['symptomId'] == null) {
          throw Exception(
            'Dokumen rule "${doc.id}" kehilangan field "symptomId".',
          );
        }
        if (!data.containsKey('cfPakar') || data['cfPakar'] == null) {
          throw Exception(
            'Dokumen rule "${doc.id}" kehilangan field "cfPakar".',
          );
        }
        if (data['cfPakar'] is! num) {
          throw Exception(
            'Field "cfPakar" pada rule "${doc.id}" bukan bertipe number.',
          );
        }

        rules.add(
          Rule(
            diseaseId: data['diseaseId'] as String,
            symptomId: data['symptomId'] as String,
            cfPakar: (data['cfPakar'] as num).toDouble(),
          ),
        );
      }

      rules.sort(
        (a, b) => '${a.diseaseId}_${a.symptomId}'.compareTo(
          '${b.diseaseId}_${b.symptomId}',
        ),
      );
      return rules;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memuat rules dari Firestore: $e');
    }
  }

  // READ-ONLY: Load full knowledge base and validate cross-collection integrity
  Future<KnowledgeBaseData> loadKnowledgeBase() async {
    final diseases = await loadDiseases();
    final symptoms = await loadSymptoms();
    final rules = await loadRules();

    final diseaseIdSet = diseases.map((d) => d.id).toSet();
    final symptomIdSet = symptoms.map((s) => s.id).toSet();
    final seenRulePairs = <String>{};

    for (var rule in rules) {
      final pair = '${rule.diseaseId}_${rule.symptomId}';

      // Check duplicate diseaseId + symptomId
      if (seenRulePairs.contains(pair)) {
        throw Exception(
          'Integritas terlanggar: Ditemukan rule duplikat untuk pasangan "$pair".',
        );
      }
      seenRulePairs.add(pair);

      // Check disease existence
      if (!diseaseIdSet.contains(rule.diseaseId)) {
        throw Exception(
          'Integritas terlanggar: Rule "$pair" mengacu pada diseaseId "${rule.diseaseId}" yang tidak ada.',
        );
      }

      // Check symptom existence
      if (!symptomIdSet.contains(rule.symptomId)) {
        throw Exception(
          'Integritas terlanggar: Rule "$pair" mengacu pada symptomId "${rule.symptomId}" yang tidak ada.',
        );
      }
    }

    return KnowledgeBaseData(
      diseases: diseases,
      symptoms: symptoms,
      rules: rules,
    );
  }

  // Verify Firestore Knowledge Base against Baseline Hardcoded Data
  Future<VerificationResult> verifyKnowledgeBase() async {
    final kbData = await loadKnowledgeBase();
    final mismatches = <String>[];

    // Check counts
    if (kbData.diseases.length != 5) {
      mismatches.add(
        'Jumlah penyakit di Firestore (${kbData.diseases.length}) tidak sesuai baseline (5).',
      );
    }
    if (kbData.symptoms.length != 13) {
      mismatches.add(
        'Jumlah gejala di Firestore (${kbData.symptoms.length}) tidak sesuai baseline (13).',
      );
    }
    if (kbData.rules.length != 16) {
      mismatches.add(
        'Jumlah rule di Firestore (${kbData.rules.length}) tidak sesuai baseline (16).',
      );
    }

    // Baseline Hardcoded Diseases
    final expectedDiseases = <String, Map<String, dynamic>>{
      'P01': {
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
      },
      'P02': {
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
      },
      'P03': {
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
      },
      'P04': {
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
      },
      'P05': {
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
      },
    };

    // Compare Diseases
    for (var d in kbData.diseases) {
      final expected = expectedDiseases[d.id];
      if (expected == null) {
        mismatches.add(
          'Penyakit "${d.id}" di Firestore tidak ada dalam baseline.',
        );
        continue;
      }
      if (d.name != expected['name']) {
        mismatches.add(
          'Diseases ${d.id}: name "${d.name}" != baseline "${expected['name']}".',
        );
      }
      if (d.localName != expected['localName']) {
        mismatches.add(
          'Diseases ${d.id}: localName "${d.localName}" != baseline "${expected['localName']}".',
        );
      }
      if (d.description != expected['description']) {
        mismatches.add(
          'Diseases ${d.id}: description tidak cocok dengan baseline.',
        );
      }
      if (!_listEquals(d.prevention, expected['prevention'] as List<String>)) {
        mismatches.add(
          'Diseases ${d.id}: prevention tidak cocok dengan baseline.',
        );
      }
      if (!_listEquals(d.treatment, expected['treatment'] as List<String>)) {
        mismatches.add(
          'Diseases ${d.id}: treatment tidak cocok dengan baseline.',
        );
      }
    }

    // Baseline Hardcoded Symptoms
    final expectedSymptoms = <String, String>{
      'G01': 'Bercak coklat di daun mirip belah ketupat atau mata memanjang.',
      'G02':
          'Tangkai buah atau leher malai membusuk kehitaman dan mudah patah.',
      'G03': 'Gabah banyak yang hampa atau tidak isi.',
      'G04': 'Pinggiran daun menguning dan mengering mulai dari ujung.',
      'G05':
          'Keluar lendir bening kekuningan yang agak bau dari potongan daun.',
      'G06': 'Tanaman kerdil atau tidak mau tinggi dan anakan sedikit.',
      'G07':
          'Daun berubah warna jadi kuning kemerahan atau oranye pada daun muda.',
      'G08': 'Banyak kutu hijau kecil atau Wereng Hijau di sekitar tanaman.',
      'G09':
          'Bercak coklat kecil bulat atau oval merata di daun seperti biji wijen.',
      'G10': 'Daun kering semua dan tampak kusam.',
      'G11': 'Pelepah batang bawah dekat air hitam dan membusuk.',
      'G12': 'Tanaman sangat mudah roboh atau rebah terkena angin/hujan.',
      'G13': 'Pertumbuhan macet dan tanaman tampak kurang sehat secara umum.',
    };

    // Compare Symptoms
    for (var s in kbData.symptoms) {
      final expectedDesc = expectedSymptoms[s.id];
      if (expectedDesc == null) {
        mismatches.add(
          'Gejala "${s.id}" di Firestore tidak ada dalam baseline.',
        );
        continue;
      }
      if (s.description != expectedDesc) {
        mismatches.add(
          'Symptoms ${s.id}: description "${s.description}" != baseline "$expectedDesc".',
        );
      }
    }

    // Baseline Hardcoded Rules
    final expectedRules = <String, double>{
      'P01_G01': 0.8,
      'P01_G02': 0.9,
      'P01_G03': 0.4,
      'P02_G04': 0.8,
      'P02_G05': 0.9,
      'P02_G10': 0.5,
      'P03_G06': 0.8,
      'P03_G07': 0.9,
      'P03_G08': 0.6,
      'P04_G09': 0.8,
      'P04_G10': 0.5,
      'P04_G03': 0.4,
      'P04_G13': 0.3,
      'P05_G11': 0.8,
      'P05_G12': 0.7,
      'P05_G13': 0.3,
    };

    // Compare Rules
    for (var r in kbData.rules) {
      final pair = '${r.diseaseId}_${r.symptomId}';
      final expectedCf = expectedRules[pair];
      if (expectedCf == null) {
        mismatches.add('Rule "$pair" di Firestore tidak ada dalam baseline.');
        continue;
      }
      if ((r.cfPakar - expectedCf).abs() > 0.0001) {
        mismatches.add(
          'Rule $pair: cfPakar (${r.cfPakar}) != baseline ($expectedCf).',
        );
      }
    }

    return VerificationResult(
      isIdentical: mismatches.isEmpty,
      diseaseCount: kbData.diseases.length,
      symptomCount: kbData.symptoms.length,
      ruleCount: kbData.rules.length,
      mismatches: mismatches,
    );
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
