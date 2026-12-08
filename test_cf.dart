// ignore_for_file: avoid_print

import 'lib/services/cf_engine.dart';
import 'lib/models/models.dart';

void main() {
  // Input User
  Map<String, double> userSymptoms = {
    'G06': 0.6,
    'G07': 0.8,
    'G08': 0.4,
  };

  CFEngine engine = CFEngine();
  
  print('--- SIMULASI PERHITUNGAN CERTAINTY FACTOR ---');
  print('Penyakit: Tungro Padi');
  print('Input User:');
  print('- G06 (CF User: 0.6)');
  print('- G07 (CF User: 0.8)');
  print('- G08 (CF User: 0.4)');
  print('---------------------------------------------');

  DiagnosisResult? result = engine.calculate(userSymptoms);

  if (result != null) {
    print('Penyakit Terdeteksi: ${result.diseaseName}');
    print('Nilai Akhir CF: ${result.certaintyFactor}');
    print('Persentase: ${(result.certaintyFactor * 100).toStringAsFixed(4)}%');
  } else {
    print('Tidak ada penyakit yang terdeteksi.');
  }
}
