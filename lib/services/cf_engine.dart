import '../models/models.dart';

class Disease {
  final String id;
  final String name;
  final String localName;
  final String description;
  final List<String> prevention;
  final List<String> treatment;
  final List<MedicineRecommendation> medicines;
  final String? diseaseImageUrl;
  final String? diseaseImageAsset;
  final String? diseaseImageCredit;
  final String? diseaseImageSourceUrl;

  Disease({
    required this.id,
    required this.name,
    required this.localName,
    required this.description,
    required this.prevention,
    required this.treatment,
    this.medicines = const [],
    this.diseaseImageUrl,
    this.diseaseImageAsset,
    this.diseaseImageCredit,
    this.diseaseImageSourceUrl,
  });
}

class Rule {
  final String diseaseId;
  final String symptomId;
  final double cfPakar;

  Rule({
    required this.diseaseId,
    required this.symptomId,
    required this.cfPakar,
  });
}

class CFEngine {
  final List<Disease> _diseases;
  final List<Rule> _rules;

  CFEngine({List<Disease>? diseases, List<Rule>? rules})
    : _diseases = diseases ?? _defaultDiseases,
      _rules = rules ?? _defaultRules;

  static final List<Disease> _defaultDiseases = [
    Disease(
      id: 'P01',
      name: 'Blas (Pyricularia oryzae)',
      localName: 'Patah Leher',
      description:
          'Menyerang daun hingga leher malai, memutus suplai makanan ke bulir padi.',
      prevention: [
        'Kurangi Urea saat hujan.',
        'Gunakan sistem tanam Jajar Legowo.',
      ],
      treatment: [
        'Gunakan Fungisida Trisiklazol.',
        'Gunakan ekstrak daun sirih organik.',
        'Segera cek leher malai saat padi bunting.',
      ],
      medicines: [],
    ),
    Disease(
      id: 'P02',
      name: 'Hawar Daun Bakteri (Xanthomonas)',
      localName: 'Kresek',
      description:
          'Infeksi bakteri yang membuat daun menguning dan mengering seperti tersiram air panas.',
      prevention: ['Sistem drainase macak-macak.', 'Gunakan benih Inpari 32.'],
      treatment: [
        'Bakterisida Streptomisin (Bukan fungisida).',
        'Jangan tebar pupuk saat embun masih ada.',
      ],
      medicines: [],
    ),
    Disease(
      id: 'P03',
      name: 'Tungro Padi',
      localName: 'Kerdil / Merah',
      description:
          'Penyakit virus via Wereng Hijau, menyebabkan padi tidak bisa tinggi dan daun oranye.',
      prevention: ['Tanam serempak.', 'Bersihkan gulma pematang.'],
      treatment: [
        'Tidak bisa diobati secara langsung.',
        'Cabut padi kerdil.',
        'Semprot insektisida Imidakloprid untuk werengnya.',
      ],
      medicines: [],
    ),
    Disease(
      id: 'P04',
      name: 'Bercak Coklat (Helminthosporium)',
      localName: 'Bercak Wijen',
      description:
          'Penanda tanah kurang unsur hara, terutama Kalium, atau drainase buruk.',
      prevention: [
        'Pupuk berimbang.',
        'Tambah unsur KCl.',
        'Perbaiki drainase.',
      ],
      treatment: [
        'Fungisida Mankozeb.',
        'Segera tambah pupuk kandang matang jika bercak muncul.',
      ],
      medicines: [],
    ),
    Disease(
      id: 'P05',
      name: 'Busuk Batang (Sclerotium oryzae)',
      localName: 'Batang Lanas / Rebah',
      description:
          'Menyerang pangkal batang yang terendam air, memicu pembusukan dan tanaman roboh.',
      prevention: ['Bakar atau komposkan sisa jerami.', 'Genangan air rendah.'],
      treatment: [
        'Keringkan petakan sawah.',
        'Semprot Heksakonazol fokus ke pangkal batang bawah.',
      ],
      medicines: [],
    ),
  ];

  static final List<Rule> _defaultRules = [
    // Rule 1: Blas (P01)
    Rule(diseaseId: 'P01', symptomId: 'G01', cfPakar: 0.8),
    Rule(diseaseId: 'P01', symptomId: 'G02', cfPakar: 0.9),
    Rule(diseaseId: 'P01', symptomId: 'G03', cfPakar: 0.4),

    // Rule 2: Hawar Daun Bakteri (P02)
    Rule(diseaseId: 'P02', symptomId: 'G04', cfPakar: 0.8),
    Rule(diseaseId: 'P02', symptomId: 'G05', cfPakar: 0.9),
    Rule(diseaseId: 'P02', symptomId: 'G10', cfPakar: 0.5),

    // Rule 3: Tungro (P03)
    Rule(diseaseId: 'P03', symptomId: 'G06', cfPakar: 0.8),
    Rule(diseaseId: 'P03', symptomId: 'G07', cfPakar: 0.9),
    Rule(diseaseId: 'P03', symptomId: 'G08', cfPakar: 0.6),

    // Rule 4: Bercak Coklat (P04)
    Rule(diseaseId: 'P04', symptomId: 'G09', cfPakar: 0.8),
    Rule(diseaseId: 'P04', symptomId: 'G10', cfPakar: 0.5),
    Rule(diseaseId: 'P04', symptomId: 'G03', cfPakar: 0.4),
    Rule(diseaseId: 'P04', symptomId: 'G13', cfPakar: 0.3),

    // Rule 5: Busuk Batang (P05)
    Rule(diseaseId: 'P05', symptomId: 'G11', cfPakar: 0.8),
    Rule(diseaseId: 'P05', symptomId: 'G12', cfPakar: 0.7),
    Rule(diseaseId: 'P05', symptomId: 'G13', cfPakar: 0.3),
  ];

  static const Map<String, String> _defaultSymptomDescriptions = {
    'G01': 'Bercak coklat di daun mirip belah ketupat',
    'G02': 'Tangkai buah atau leher malai membusuk kehitaman',
    'G03': 'Gabah banyak yang hampa atau tidak isi',
    'G04': 'Pinggiran daun menguning dan mengering',
    'G05': 'Keluar lendir bening kekuningan dari potongan daun',
    'G06': 'Tanaman kerdil atau tidak mau tinggi',
    'G07': 'Daun berubah warna jadi kuning kemerahan',
    'G08': 'Banyak kutu hijau kecil atau Wereng Hijau',
    'G09': 'Bercak coklat kecil bulat seperti biji wijen',
    'G10': 'Daun kering semua dan tampak kusam',
    'G11': 'Pelepah batang bawah dekat air hitam membusuk',
    'G12': 'Tanaman sangat mudah roboh atau rebah',
    'G13': 'Pertumbuhan macet dan kurang sehat',
  };

  /// Public API standar (Legacy & Active default): Menggunakan data hardcoded.
  DiagnosisResult? calculate(Map<String, double> userSymptoms) {
    return _calculateInternal(
      userSymptoms: userSymptoms,
      diseases: _diseases,
      rules: _rules,
      symptomDescriptions: _defaultSymptomDescriptions,
    );
  }

  /// Public API baru: Menerima penyakit dan rule secara dinamis dari caller.
  DiagnosisResult? calculateWithKnowledgeBase({
    required Map<String, double> userSymptoms,
    required List<Disease> diseases,
    required List<Rule> rules,
    Map<String, String>? symptomDescriptions,
  }) {
    return _calculateInternal(
      userSymptoms: userSymptoms,
      diseases: diseases,
      rules: rules,
      symptomDescriptions: symptomDescriptions ?? _defaultSymptomDescriptions,
    );
  }

  /// Satu-satunya implementasi rumus kalkulasi Certainty Factor.
  DiagnosisResult? _calculateInternal({
    required Map<String, double> userSymptoms,
    required List<Disease> diseases,
    required List<Rule> rules,
    required Map<String, String> symptomDescriptions,
  }) {
    if (userSymptoms.isEmpty || diseases.isEmpty || rules.isEmpty) return null;

    Map<String, List<double>> diseaseCfList = {};
    Map<String, List<String>> detectedSymptomsMap = {};

    // 1. Calculate CF (Rule) = CF (User) * CF (Pakar)
    for (var rule in rules) {
      if (userSymptoms.containsKey(rule.symptomId) &&
          userSymptoms[rule.symptomId]! > 0) {
        double cfUser = userSymptoms[rule.symptomId]!;
        double cfRule = cfUser * rule.cfPakar;

        if (!diseaseCfList.containsKey(rule.diseaseId)) {
          diseaseCfList[rule.diseaseId] = [];
          detectedSymptomsMap[rule.diseaseId] = [];
        }
        diseaseCfList[rule.diseaseId]!.add(cfRule);

        // Add symptom description to detected list
        String desc = symptomDescriptions[rule.symptomId] ?? rule.symptomId;
        if (!detectedSymptomsMap[rule.diseaseId]!.contains(desc)) {
          detectedSymptomsMap[rule.diseaseId]!.add(desc);
        }
      }
    }

    if (diseaseCfList.isEmpty) return null;

    // 2. Combine CFs for each disease
    String bestDiseaseId = '';
    double maxCf = -1.0;

    for (var entry in diseaseCfList.entries) {
      String diseaseId = entry.key;
      List<double> cfs = entry.value;

      double cfCombine = 0.0;
      if (cfs.length == 1) {
        cfCombine = cfs[0];
      } else {
        cfCombine = cfs[0];
        for (int i = 1; i < cfs.length; i++) {
          cfCombine = cfCombine + cfs[i] * (1 - cfCombine);
        }
      }

      if (cfCombine > maxCf) {
        maxCf = cfCombine;
        bestDiseaseId = diseaseId;
      }
    }

    if (maxCf <= 0.0 || bestDiseaseId.isEmpty) return null;

    final matchingDiseases = diseases.where((d) => d.id == bestDiseaseId);
    if (matchingDiseases.isEmpty) return null;

    Disease resultDisease = matchingDiseases.first;

    List<String> symptomIds = detectedSymptomsMap[bestDiseaseId] ?? [];

    return DiagnosisResult(
      diseaseName: resultDisease.name,
      localName: resultDisease.localName,
      certaintyFactor: maxCf,
      description: resultDisease.description,
      prevention: resultDisease.prevention,
      treatment: resultDisease.treatment,
      detectedSymptoms: symptomIds,
      solutions: [...resultDisease.prevention, ...resultDisease.treatment],
      medicines: resultDisease.medicines,
      diseaseImageUrl: resultDisease.diseaseImageUrl,
      diseaseImageAsset: resultDisease.diseaseImageAsset,
      diseaseImageCredit: resultDisease.diseaseImageCredit,
      diseaseImageSourceUrl: resultDisease.diseaseImageSourceUrl,
    );
  }
}
