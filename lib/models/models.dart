import 'package:cloud_firestore/cloud_firestore.dart';
export 'vision_models.dart';
export 'fertilizer_models.dart';

class PurchaseLink {
  final String storeName;
  final String marketplace;
  final String url;

  PurchaseLink({
    required this.storeName,
    required this.marketplace,
    required this.url,
  });

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'marketplace': marketplace,
      'url': url,
    };
  }

  factory PurchaseLink.fromMap(Map<String, dynamic> map) {
    return PurchaseLink(
      storeName: map['storeName'] ?? '',
      marketplace: map['marketplace'] ?? '',
      url: map['url'] ?? '',
    );
  }
}

class MedicineRecommendation {
  final String name;
  final String description;
  final int minPrice;
  final int maxPrice;
  final String unit;
  final DateTime? priceUpdatedAt;
  final String? imageUrl;
  final List<PurchaseLink> purchaseLinks;

  MedicineRecommendation({
    required this.name,
    required this.description,
    required this.minPrice,
    required this.maxPrice,
    required this.unit,
    this.priceUpdatedAt,
    this.imageUrl,
    this.purchaseLinks = const [],
  });

  factory MedicineRecommendation.fromMap(Map<String, dynamic> map) {
    return MedicineRecommendation(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      minPrice: (map['minPrice'] as num?)?.toInt() ?? 0,
      maxPrice: (map['maxPrice'] as num?)?.toInt() ?? 0,
      unit: map['unit'] ?? '',
      priceUpdatedAt: map['priceUpdatedAt'] != null 
        ? (map['priceUpdatedAt'] as Timestamp).toDate() 
        : null,
      imageUrl: map['imageUrl'] as String?,
      purchaseLinks: map['purchaseLinks'] != null
          ? (map['purchaseLinks'] as List)
              .map((e) => PurchaseLink.fromMap(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'unit': unit,
      'priceUpdatedAt': priceUpdatedAt != null ? Timestamp.fromDate(priceUpdatedAt!) : null,
      'imageUrl': imageUrl,
      'purchaseLinks': purchaseLinks.map((x) => x.toMap()).toList(),
    };
  }
}

class DiagnosisResult {
  final String diseaseName;
  final String? localName;
  final double certaintyFactor;
  final String description;
  final List<String>? detectedSymptoms;
  final List<String>? prevention;
  final List<String>? treatment;
  final List<String> solutions;
  final List<MedicineRecommendation>? medicines;
  final String? diseaseImageUrl;
  final String? diseaseImageAsset;
  final String? diseaseImageCredit;
  final String? diseaseImageSourceUrl;

  DiagnosisResult({
    required this.diseaseName,
    this.localName,
    required this.certaintyFactor,
    required this.description,
    this.detectedSymptoms,
    this.prevention,
    this.treatment,
    required this.solutions,
    this.medicines,
    this.diseaseImageUrl,
    this.diseaseImageAsset,
    this.diseaseImageCredit,
    this.diseaseImageSourceUrl,
  });
}

class DiagnosisHistory {
  final String id;
  final DateTime date;
  final DiagnosisResult result;
  final String diagnosisMethod; // "Manual" or "Chatbot"

  DiagnosisHistory({
    required this.id,
    required this.date,
    required this.result,
    required this.diagnosisMethod,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? options;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.options,
  });
}

class Symptom {
  final String id;
  final String title;
  final String description;
  bool isSelected;
  double confidence;

  Symptom({
    required this.id,
    required this.title,
    required this.description,
    this.isSelected = false,
    this.confidence = 0.5,
  });
}
