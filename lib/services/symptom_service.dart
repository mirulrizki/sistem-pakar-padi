import 'package:cloud_firestore/cloud_firestore.dart';

class Symptom {
  final String id;
  final String description;

  Symptom({required this.id, required this.description});
}

class SymptomService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get all symptoms from Firestore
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

  // Create a new symptom
  Future<void> createSymptom(Symptom symptom) async {
    final cleanId = symptom.id.trim().toUpperCase();
    final cleanDesc = symptom.description.trim();

    if (!RegExp(r'^G\d{2}$').hasMatch(cleanId)) {
      throw Exception(
        'Format ID Gejala tidak valid. Gunakan format "G" diikuti 2 digit angka (contoh: G01, G13).',
      );
    }

    if (cleanDesc.isEmpty) {
      throw Exception('Deskripsi gejala tidak boleh kosong.');
    }

    try {
      final docRef = _db.collection('symptoms').doc(cleanId);
      final docSnap = await docRef.get();

      if (docSnap.exists) {
        throw Exception('Gejala dengan ID "$cleanId" sudah ada.');
      }

      await docRef.set({'id': cleanId, 'description': cleanDesc});
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal menambahkan gejala: $e');
    }
  }

  // Update existing symptom
  Future<void> updateSymptom(Symptom symptom) async {
    final cleanId = symptom.id.trim();
    final cleanDesc = symptom.description.trim();

    if (cleanId.isEmpty) {
      throw Exception('ID Gejala tidak valid.');
    }

    if (cleanDesc.isEmpty) {
      throw Exception('Deskripsi gejala tidak boleh kosong.');
    }

    try {
      await _db.collection('symptoms').doc(cleanId).update({
        'description': cleanDesc,
      });
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memperbarui data gejala: $e');
    }
  }

  // Delete symptom with rule reference check
  Future<void> deleteSymptom(String symptomId) async {
    final cleanId = symptomId.trim();
    try {
      final rulesCheck = await _db
          .collection('rules')
          .where('symptomId', isEqualTo: cleanId)
          .limit(1)
          .get();

      if (rulesCheck.docs.isNotEmpty) {
        throw Exception(
          'Gejala tidak dapat dihapus karena masih digunakan pada rule. Hapus rule terkait terlebih dahulu.',
        );
      }

      await _db.collection('symptoms').doc(cleanId).delete();
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal menghapus gejala: $e');
    }
  }
}
