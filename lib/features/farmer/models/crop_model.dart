import 'package:cloud_firestore/cloud_firestore.dart';

class CropModel {
  final String id;
  final String farmerUid;
  final String cropName;
  final String variety;
  final String healthStatus;
  final int healthPercentage;
  final String stage;
  final String estimatedHarvest;
  final String? imageUrl;
  final DateTime? createdAt;

  const CropModel({
    required this.id,
    required this.farmerUid,
    required this.cropName,
    required this.variety,
    required this.healthStatus,
    required this.healthPercentage,
    required this.stage,
    required this.estimatedHarvest,
    this.imageUrl,
    this.createdAt,
  });

  String get displayName {
    if (variety.isNotEmpty) {
      return '$cropName ($variety)';
    }
    return cropName;
  }

  factory CropModel.fromMap(Map<String, dynamic> map, String docId) {
    return CropModel(
      id: docId,
      farmerUid: map['farmerUid'] ?? map['uid'] ?? map['sellerUid'] ?? '',
      cropName: map['cropName'] ?? map['name'] ?? map['title'] ?? 'Crop',
      variety: map['variety'] ?? map['type'] ?? '',
      healthStatus: map['healthStatus'] ?? map['status'] ?? 'Healthy',
      healthPercentage: (map['healthPercentage'] as num?)?.toInt() ?? 95,
      stage: map['stage'] ?? map['growthStage'] ?? 'Growing Phase',
      estimatedHarvest: map['estimatedHarvest'] ?? map['harvestDate'] ?? 'TBD',
      imageUrl: map['imageUrl'] ?? map['imagePath'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmerUid': farmerUid,
      'cropName': cropName,
      'variety': variety,
      'healthStatus': healthStatus,
      'healthPercentage': healthPercentage,
      'stage': stage,
      'estimatedHarvest': estimatedHarvest,
      'imageUrl': imageUrl,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
