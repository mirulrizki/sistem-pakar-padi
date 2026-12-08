import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class HistoryService extends ChangeNotifier {
  static final HistoryService _instance = HistoryService._internal();

  factory HistoryService() {
    return _instance;
  }

  HistoryService._internal();

  final List<DiagnosisHistory> _history = [];

  List<DiagnosisHistory> get history => List.unmodifiable(_history.reversed);

  void addHistory(DiagnosisHistory item) {
    _history.add(item);
    notifyListeners();
  }

  Future<void> saveFromResult(DiagnosisResult result, String method) async {
    final historyItem = DiagnosisHistory(
      id: generateId(),
      date: DateTime.now(),
      result: result,
      diagnosisMethod: method,
    );

    // Save to Firestore if user is authenticated
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('diagnosis_history')
            .doc(historyItem.id)
            .set({
              'id': historyItem.id,
              'createdAt': FieldValue.serverTimestamp(),
              'date': historyItem.date.toIso8601String(),
              'diagnosisMethod': historyItem.diagnosisMethod,
              'diseaseName': result.diseaseName,
              'localName': result.localName ?? '',
              'certaintyFactor': result.certaintyFactor,
              'description': result.description,
              'detectedSymptoms': result.detectedSymptoms ?? [],
              'prevention': result.prevention ?? [],
              'treatment': result.treatment ?? [],
              'solutions': result.solutions,
              'medicineRecommendations': result.medicines?.map((m) => m.toMap()).toList() ?? [],
              if (result.diseaseImageUrl != null) 'diseaseImageUrl': result.diseaseImageUrl,
              if (result.diseaseImageAsset != null) 'diseaseImageAsset': result.diseaseImageAsset,
              if (result.diseaseImageCredit != null) 'diseaseImageCredit': result.diseaseImageCredit,
              if (result.diseaseImageSourceUrl != null) 'diseaseImageSourceUrl': result.diseaseImageSourceUrl,
            }).timeout(const Duration(seconds: 10)); // Timeout untuk deteksi koneksi buruk
        
        addHistory(historyItem); // Tambah ke lokal jika sukses Firebase
      } catch (e) {
        debugPrint('Gagal menyimpan ke Firestore: $e');
        throw Exception('Diagnosis berhasil, tetapi riwayat gagal disimpan. Periksa koneksi internet Anda.');
      }
    } else {
      addHistory(historyItem);
    }
  }

  Future<void> fetchHistoryFromFirestore() async {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      user = null;
    }
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('diagnosis_history')
          .orderBy('createdAt', descending: true)
          .get();

      final List<DiagnosisHistory> loadedHistory = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();

        DateTime parsedDate;
        if (data['date'] != null) {
          parsedDate =
              DateTime.tryParse(data['date'] as String) ?? DateTime.now();
        } else if (data['createdAt'] != null) {
          parsedDate = (data['createdAt'] as Timestamp).toDate();
        } else {
          parsedDate = DateTime.now();
        }

        final result = DiagnosisResult(
          diseaseName: data['diseaseName'] ?? '',
          localName: data['localName'],
          certaintyFactor: (data['certaintyFactor'] as num?)?.toDouble() ?? 0.0,
          description: data['description'] ?? '',
          detectedSymptoms: data['detectedSymptoms'] != null
              ? List<String>.from(data['detectedSymptoms'])
              : null,
          prevention: data['prevention'] != null
              ? List<String>.from(data['prevention'])
              : null,
          treatment: data['treatment'] != null
              ? List<String>.from(data['treatment'])
              : null,
          solutions: data['solutions'] != null
              ? List<String>.from(data['solutions'])
              : [],
          medicines: data['medicineRecommendations'] != null
              ? (data['medicineRecommendations'] as List)
                  .map((e) => MedicineRecommendation.fromMap(
                      e as Map<String, dynamic>))
                  .toList()
              : [],
          diseaseImageUrl: data['diseaseImageUrl']?.toString(),
          diseaseImageAsset: data['diseaseImageAsset']?.toString(),
          diseaseImageCredit: data['diseaseImageCredit']?.toString(),
          diseaseImageSourceUrl: data['diseaseImageSourceUrl']?.toString(),
        );

        loadedHistory.add(
          DiagnosisHistory(
            id: data['id'] ?? doc.id,
            date: parsedDate,
            result: result,
            diagnosisMethod: data['diagnosisMethod'] ?? 'Manual',
          ),
        );
      }

      _history.clear();
      _history.addAll(loadedHistory.reversed);
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal mengambil data dari Firestore: $e');
    }
  }

  /// Test seam khusus untuk pengujian hermetik delete tanpa mock package besar.
  @visibleForTesting
  Future<void> Function(String uid, String historyId)? testFirestoreDelete;

  @visibleForTesting
  String? testUserId;

  /// Menghapus satu item riwayat diagnosis berdasarkan [historyId].
  /// 
  /// Jika pengguna terautentikasi, dokumen Firestore pada
  /// `users/{uid}/diagnosis_history/{historyId}` dihapus terlebih dahulu.
  /// Hanya setelah penghapusan Firestore sukses, item lokal dihapus dari [_history]
  /// dan [notifyListeners] dipanggil.
  /// Jika pengguna adalah guest, langsung menghapus dari lokal.
  Future<void> deleteHistory(String historyId) async {
    String? uid = testUserId;
    if (uid == null) {
      try {
        uid = FirebaseAuth.instance.currentUser?.uid;
      } catch (_) {
        uid = null;
      }
    }

    if (uid != null) {
      try {
        if (testFirestoreDelete != null) {
          await testFirestoreDelete!(uid, historyId);
        } else {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('diagnosis_history')
              .doc(historyId)
              .delete()
              .timeout(const Duration(seconds: 10));
        }

        _history.removeWhere((item) => item.id == historyId);
        notifyListeners();
      } catch (e) {
        debugPrint('Gagal menghapus riwayat dari Firestore: $e');
        throw Exception('Gagal menghapus riwayat diagnosa. Periksa koneksi internet Anda.');
      }
    } else {
      _history.removeWhere((item) => item.id == historyId);
      notifyListeners();
    }
  }

  void clearLocalHistory() {
    _history.clear();
    notifyListeners();
  }

  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
