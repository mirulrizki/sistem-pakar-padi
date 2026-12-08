// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import 'dart:convert';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  print("STARTING MIGRATION...");
  print("Migration hanya akan mengubah field medicines pada diseases/P01-P05.");
  print(
    "Data sebelum update (backup) akan dicetak ke terminal sebagai SNAPSHOT LOG (bukan backup file permanen).\n",
  );

  final db = FirebaseFirestore.instance;
  final migrationTimestamp = Timestamp.now();

  int totalSuccess = 0;
  int totalFailed = 0;
  int totalSkipped = 0;

  final Map<String, String> summary = {};

  final Map<String, Map<String, dynamic>> targetMedicines = {
    'P01': {
      "name": "Bahan Aktif: Trisiklazol + Propikonazol",
      "description":
          "Fungisida untuk membantu pengendalian penyakit blas. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Filia 525 SE) dan rekomendasi petugas pertanian.",
      "minPrice": 140000,
      "maxPrice": 170000,
      "unit": "botol 250 ml",
      "priceUpdatedAt": migrationTimestamp,
    },
    'P02': {
      "name": "Bahan Aktif: Streptomisin Sulfat",
      "description":
          "Bakterisida untuk membantu pengendalian hawar daun bakteri pada padi. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Agrept 20 WP) dan rekomendasi petugas pertanian.",
      "minPrice": 32000,
      "maxPrice": 38000,
      "unit": "sachet 50 g",
      "priceUpdatedAt": migrationTimestamp,
    },
    'P03': {
      "name": "Pengendalian Vektor: Imidakloprid",
      "description":
          "Insektisida untuk membantu mengendalikan wereng hijau sebagai vektor penular virus Tungro (Contoh: Confidor 5 WP). Pestisida tidak menyembuhkan tanaman yang telah terinfeksi virus.",
      "minPrice": 23500,
      "maxPrice": 45000,
      "unit": "sachet 100 g",
      "priceUpdatedAt": migrationTimestamp,
    },
    'P04': {
      "name": "Bahan Aktif: Pikosistrobin + Siprokonazol",
      "description":
          "Fungisida untuk membantu pengendalian penyakit bercak coklat pada padi akibat Helminthosporium oryzae. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Acapela System 280 SC) dan rekomendasi petugas pertanian.",
      "minPrice": 105000,
      "maxPrice": 121000,
      "unit": "botol 100 ml",
      "priceUpdatedAt": migrationTimestamp,
    },
    'P05': {
      "name": "Bahan Aktif: Difenokonazol",
      "description":
          "Fungisida untuk membantu pengendalian penyakit busuk batang pada padi. Penggunaan harus mengikuti label produk yang terdaftar (Contoh: Score 250 EC) dan rekomendasi petugas pertanian.",
      "minPrice": 175000,
      "maxPrice": 225000,
      "unit": "botol 250 ml",
      "priceUpdatedAt": migrationTimestamp,
    },
  };

  for (final entry in targetMedicines.entries) {
    final id = entry.key;
    final medicineData = entry.value;

    print("--- PROSES $id ---");

    try {
      final docRef = db.collection('diseases').doc(id);
      final beforeSnapshot = await docRef.get();

      if (!beforeSnapshot.exists) {
        print('[SKIP] $id tidak ditemukan.');
        summary[id] = 'SKIPPED';
        totalSkipped++;
        continue;
      }

      final beforeData = beforeSnapshot.data() as Map<String, dynamic>;

      // Print snapshot
      print("BEFORE SNAPSHOT $id: {");
      print("  id: ${beforeData['id']}");
      print("  name: ${beforeData['name']}");
      print("  localName: ${beforeData['localName']}");
      print("  description: ${beforeData['description']}");
      print("  prevention: ${beforeData['prevention']}");
      print("  treatment: ${beforeData['treatment']}");
      print("  medicines: ${beforeData['medicines']}");
      print("}");

      // Update Partial
      await docRef.update({
        'medicines': [medicineData],
      });

      // Fetch after
      final afterSnapshot = await docRef.get();
      if (!afterSnapshot.exists) {
        print("[FAIL] $id hilang setelah update.");
        summary[id] = 'FAILED';
        totalFailed++;
        continue;
      }

      final afterData = afterSnapshot.data() as Map<String, dynamic>;

      // Check length
      final afterMedicines = afterData['medicines'] as List<dynamic>?;
      if (afterMedicines == null || afterMedicines.length != 1) {
        print("[FAIL] $id medicines invalid length.");
        summary[id] = 'FAILED';
        totalFailed++;
        continue;
      }

      // Integrity check
      bool integrityOk = true;
      final checkFields = [
        'id',
        'name',
        'localName',
        'description',
        'prevention',
        'treatment',
      ];
      for (final field in checkFields) {
        final beforeValue = jsonEncode(beforeData[field]);
        final afterValue = jsonEncode(afterData[field]);
        if (beforeValue != afterValue) {
          print(
            "[FAIL] INTEGRITY ERROR pada $id field $field berubah! Before: $beforeValue, After: $afterValue",
          );
          integrityOk = false;
        }
      }

      if (!integrityOk) {
        summary[id] = 'FAILED_INTEGRITY';
        totalFailed++;
        continue;
      }

      // Medicine content check
      final currentMed = afterMedicines[0] as Map<String, dynamic>;
      if (!currentMed['name'].toString().contains(
            medicineData['name'].toString(),
          ) ||
          currentMed['minPrice'] != medicineData['minPrice'] ||
          currentMed['maxPrice'] != medicineData['maxPrice'] ||
          currentMed['unit'] != medicineData['unit']) {
        print("[FAIL] $id medicine content mismatch.");
        summary[id] = 'FAILED';
        totalFailed++;
        continue;
      }

      print("[SUCCESS] $id berhasil di-update.");
      summary[id] = 'SUCCESS';
      totalSuccess++;
    } catch (e, st) {
      print("[FAIL] Exception pada $id: $e\n$st");
      summary[id] = 'FAILED';
      totalFailed++;
    }
  }

  print("\n================================");
  print("MIGRATION SUMMARY");
  print("================================");
  for (final id in targetMedicines.keys) {
    print("$id : ${summary[id]}");
  }

  print("\nTotal Success: $totalSuccess");
  print("Total Failed: $totalFailed");
  print("Total Skipped: $totalSkipped");

  if (totalFailed > 0) {
    print("\nMIGRATION COMPLETED WITH ERRORS");
  } else {
    print("\nMIGRATION COMPLETED SUCCESSFULLY");
  }
}
