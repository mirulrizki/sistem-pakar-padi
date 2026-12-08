import 'package:cloud_firestore/cloud_firestore.dart';
import 'cf_engine.dart';
import 'symptom_service.dart';

class RuleEntry {
  final String ruleId; // format: diseaseId_symptomId
  final String diseaseId;
  final String symptomId;
  final double cfPakar;

  RuleEntry({
    required this.ruleId,
    required this.diseaseId,
    required this.symptomId,
    required this.cfPakar,
  });
}

class RuleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get all rules from Firestore
  Future<List<RuleEntry>> getRules() async {
    try {
      final snapshot = await _db.collection('rules').get();
      final List<RuleEntry> list = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        list.add(
          RuleEntry(
            ruleId: doc.id,
            diseaseId: data['diseaseId'] ?? '',
            symptomId: data['symptomId'] ?? '',
            cfPakar: (data['cfPakar'] as num?)?.toDouble() ?? 0.0,
          ),
        );
      }
      list.sort((a, b) => a.ruleId.compareTo(b.ruleId));
      return list;
    } catch (e) {
      throw Exception('Gagal mengambil data rule: $e');
    }
  }

  // Get all diseases from Firestore (for dropdown)
  Future<List<Disease>> getDiseases() async {
    try {
      final snapshot = await _db.collection('diseases').get();
      final List<Disease> list = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        list.add(
          Disease(
            id: data['id'] ?? doc.id,
            name: data['name'] ?? '',
            localName: data['localName'] ?? '',
            description: data['description'] ?? '',
            prevention: data['prevention'] != null
                ? List<String>.from(data['prevention'])
                : [],
            treatment: data['treatment'] != null
                ? List<String>.from(data['treatment'])
                : [],
          ),
        );
      }
      list.sort((a, b) => a.id.compareTo(b.id));
      return list;
    } catch (e) {
      throw Exception('Gagal mengambil data penyakit: $e');
    }
  }

  // Get all symptoms from Firestore (for dropdown)
  Future<List<Symptom>> getSymptoms() async {
    try {
      final snapshot = await _db.collection('symptoms').get();
      final List<Symptom> list = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        list.add(
          Symptom(
            id: data['id'] ?? doc.id,
            description: data['description'] ?? '',
          ),
        );
      }
      list.sort((a, b) => a.id.compareTo(b.id));
      return list;
    } catch (e) {
      throw Exception('Gagal mengambil data gejala: $e');
    }
  }

  // Create a new rule
  Future<void> createRule({
    required String diseaseId,
    required String symptomId,
    required double cfPakar,
  }) async {
    final cleanDiseaseId = diseaseId.trim();
    final cleanSymptomId = symptomId.trim();
    final ruleId = '${cleanDiseaseId}_$cleanSymptomId';

    if (cleanDiseaseId.isEmpty || cleanSymptomId.isEmpty) {
      throw Exception('Penyakit dan Gejala harus dipilih.');
    }

    if (!cfPakar.isFinite) {
      throw Exception('Nilai CF Pakar tidak valid.');
    }

    try {
      final docRef = _db.collection('rules').doc(ruleId);
      final docSnap = await docRef.get();

      if (docSnap.exists) {
        throw Exception(
          'Rule untuk pasangan penyakit dan gejala tersebut sudah ada.',
        );
      }

      await docRef.set({
        'diseaseId': cleanDiseaseId,
        'symptomId': cleanSymptomId,
        'cfPakar': cfPakar,
      });
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal menambahkan rule: $e');
    }
  }

  // Update only cfPakar of an existing rule
  Future<void> updateRuleCf({
    required String ruleId,
    required double cfPakar,
  }) async {
    if (!cfPakar.isFinite) {
      throw Exception('Nilai CF Pakar tidak valid.');
    }

    try {
      await _db.collection('rules').doc(ruleId).update({'cfPakar': cfPakar});
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memperbarui CF Pakar: $e');
    }
  }

  // Delete a rule document only (no cascade)
  Future<void> deleteRule(String ruleId) async {
    try {
      await _db.collection('rules').doc(ruleId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus rule: $e');
    }
  }
}
