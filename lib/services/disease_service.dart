import 'package:cloud_firestore/cloud_firestore.dart';
import 'cf_engine.dart';
import '../models/models.dart';

class DiseaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get all diseases from Firestore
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
          ),
        );
      }
      // Sort list by ID (e.g. P01, P02...)
      list.sort((a, b) => a.id.compareTo(b.id));
      return list;
    } catch (e) {
      throw Exception('Gagal mengambil data penyakit: $e');
    }
  }

  // Create a new disease
  Future<void> createDisease(Disease disease) async {
    final cleanId = disease.id.trim().toUpperCase();
    final cleanName = disease.name.trim();
    final cleanLocalName = disease.localName.trim();
    final cleanDesc = disease.description.trim();
    final cleanPrevention = disease.prevention
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cleanTreatment = disease.treatment
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cleanMedicines = disease.medicines.map((m) => m.toMap()).toList();

    if (!RegExp(r'^P\d{2}$').hasMatch(cleanId)) {
      throw Exception(
        'Format ID Penyakit tidak valid. Gunakan format "P" diikuti 2 digit angka (contoh: P01, P06).',
      );
    }

    if (cleanName.isEmpty) {
      throw Exception('Nama penyakit tidak boleh kosong.');
    }

    if (cleanDesc.isEmpty) {
      throw Exception('Deskripsi penyakit tidak boleh kosong.');
    }

    if (cleanPrevention.isEmpty) {
      throw Exception(
        'Poin pencegahan harus memiliki minimal 1 item non-kosong.',
      );
    }

    if (cleanTreatment.isEmpty) {
      throw Exception(
        'Poin penanganan harus memiliki minimal 1 item non-kosong.',
      );
    }

    try {
      final docRef = _db.collection('diseases').doc(cleanId);
      final docSnap = await docRef.get();

      if (docSnap.exists) {
        throw Exception('Penyakit dengan ID "$cleanId" sudah ada.');
      }

      final dataToSave = <String, dynamic>{
        'id': cleanId,
        'name': cleanName,
        'localName': cleanLocalName,
        'description': cleanDesc,
        'prevention': cleanPrevention,
        'treatment': cleanTreatment,
        'medicines': cleanMedicines,
      };
      if (disease.diseaseImageUrl != null && disease.diseaseImageUrl!.trim().isNotEmpty) {
        dataToSave['diseaseImageUrl'] = disease.diseaseImageUrl!.trim();
      }
      if (disease.diseaseImageAsset != null && disease.diseaseImageAsset!.trim().isNotEmpty) {
        dataToSave['diseaseImageAsset'] = disease.diseaseImageAsset!.trim();
      }
      if (disease.diseaseImageCredit != null && disease.diseaseImageCredit!.trim().isNotEmpty) {
        dataToSave['diseaseImageCredit'] = disease.diseaseImageCredit!.trim();
      }
      if (disease.diseaseImageSourceUrl != null && disease.diseaseImageSourceUrl!.trim().isNotEmpty) {
        dataToSave['diseaseImageSourceUrl'] = disease.diseaseImageSourceUrl!.trim();
      }

      await docRef.set(dataToSave);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal menambahkan penyakit: $e');
    }
  }

  // Update existing disease
  Future<void> updateDisease(Disease disease) async {
    final cleanId = disease.id.trim();
    final cleanName = disease.name.trim();
    final cleanLocalName = disease.localName.trim();
    final cleanDesc = disease.description.trim();
    final cleanPrevention = disease.prevention
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cleanTreatment = disease.treatment
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cleanMedicines = disease.medicines.map((m) => m.toMap()).toList();

    if (cleanId.isEmpty) {
      throw Exception('ID Penyakit tidak valid.');
    }

    if (cleanName.isEmpty) {
      throw Exception('Nama penyakit tidak boleh kosong.');
    }

    if (cleanDesc.isEmpty) {
      throw Exception('Deskripsi penyakit tidak boleh kosong.');
    }

    if (cleanPrevention.isEmpty) {
      throw Exception(
        'Poin pencegahan harus memiliki minimal 1 item non-kosong.',
      );
    }

    if (cleanTreatment.isEmpty) {
      throw Exception(
        'Poin penanganan harus memiliki minimal 1 item non-kosong.',
      );
    }

    try {
      final docRef = _db.collection('diseases').doc(cleanId);
      final updateData = <String, dynamic>{
        'name': cleanName,
        'localName': cleanLocalName,
        'description': cleanDesc,
        'prevention': cleanPrevention,
        'treatment': cleanTreatment,
        'medicines': cleanMedicines,
      };
      if (disease.diseaseImageUrl != null && disease.diseaseImageUrl!.trim().isNotEmpty) {
        updateData['diseaseImageUrl'] = disease.diseaseImageUrl!.trim();
      } else {
        updateData['diseaseImageUrl'] = FieldValue.delete();
      }

      if (disease.diseaseImageAsset != null && disease.diseaseImageAsset!.trim().isNotEmpty) {
        updateData['diseaseImageAsset'] = disease.diseaseImageAsset!.trim();
      } else {
        updateData['diseaseImageAsset'] = FieldValue.delete();
      }

      if (disease.diseaseImageCredit != null && disease.diseaseImageCredit!.trim().isNotEmpty) {
        updateData['diseaseImageCredit'] = disease.diseaseImageCredit!.trim();
      } else {
        updateData['diseaseImageCredit'] = FieldValue.delete();
      }

      if (disease.diseaseImageSourceUrl != null && disease.diseaseImageSourceUrl!.trim().isNotEmpty) {
        updateData['diseaseImageSourceUrl'] = disease.diseaseImageSourceUrl!.trim();
      } else {
        updateData['diseaseImageSourceUrl'] = FieldValue.delete();
      }

      await docRef.update(updateData);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memperbarui data penyakit: $e');
    }
  }

  // Delete disease with rule reference check
  Future<void> deleteDisease(String diseaseId) async {
    final cleanId = diseaseId.trim();
    try {
      // Check if any rule references this disease
      final rulesCheck = await _db
          .collection('rules')
          .where('diseaseId', isEqualTo: cleanId)
          .limit(1)
          .get();

      if (rulesCheck.docs.isNotEmpty) {
        throw Exception(
          'Penyakit tidak dapat dihapus karena masih digunakan pada rule. Hapus rule terkait terlebih dahulu.',
        );
      }

      await _db.collection('diseases').doc(cleanId).delete();
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal menghapus penyakit: $e');
    }
  }
}
