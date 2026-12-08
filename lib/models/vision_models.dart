/// Models for AI Vision Candidate Symptom Extraction
/// Strictly for visual symptom extraction; contains NO disease prediction and NO Certainty Factor.
library;

class VisionSymptomCandidate {
  final String code;
  final String reason;

  const VisionSymptomCandidate({
    required this.code,
    required this.reason,
  });

  factory VisionSymptomCandidate.fromJson(Map<String, dynamic> json) {
    return VisionSymptomCandidate(
      code: (json['code']?.toString().trim().toUpperCase()) ?? '',
      reason: json['reason']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'reason': reason,
    };
  }

  @override
  String toString() => 'VisionSymptomCandidate(code: $code, reason: $reason)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionSymptomCandidate &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          reason == other.reason;

  @override
  int get hashCode => code.hashCode ^ reason.hashCode;
}

class VisionDiagnosisResponse {
  final bool success;
  final bool isPlantValid;
  final String qualityNote;
  final List<VisionSymptomCandidate> detectedSymptoms;

  const VisionDiagnosisResponse({
    required this.success,
    required this.isPlantValid,
    required this.qualityNote,
    required this.detectedSymptoms,
  });

  factory VisionDiagnosisResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final isPlantValid = json['isPlantValid'] == true;
    final qualityNote = json['qualityNote']?.toString().trim() ?? '';

    final rawSymptoms = json['detectedSymptoms'];
    final List<VisionSymptomCandidate> candidates = [];

    if (rawSymptoms is List) {
      for (final item in rawSymptoms) {
        if (item is Map<String, dynamic>) {
          final candidate = VisionSymptomCandidate.fromJson(item);
          if (candidate.code.isNotEmpty) {
            candidates.add(candidate);
          }
        } else if (item is Map) {
          final candidate = VisionSymptomCandidate.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (candidate.code.isNotEmpty) {
            candidates.add(candidate);
          }
        }
      }
    }

    return VisionDiagnosisResponse(
      success: success,
      isPlantValid: isPlantValid,
      qualityNote: qualityNote,
      detectedSymptoms: candidates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'isPlantValid': isPlantValid,
      'qualityNote': qualityNote,
      'detectedSymptoms': detectedSymptoms.map((c) => c.toJson()).toList(),
    };
  }

  @override
  String toString() =>
      'VisionDiagnosisResponse(success: $success, isPlantValid: $isPlantValid, qualityNote: $qualityNote, detectedSymptoms: $detectedSymptoms)';
}
