import 'package:cloud_firestore/cloud_firestore.dart';

class WholesalerContractModel {
  final String id;
  final String wholesalerId;
  final String contractNumber;
  final String supplierName;
  final String cropName;
  final double quantityTonnes;
  final double advancePaid;
  final String estimatedHarvest;
  final String status;
  final DateTime? createdAt;

  const WholesalerContractModel({
    required this.id,
    required this.wholesalerId,
    required this.contractNumber,
    required this.supplierName,
    required this.cropName,
    required this.quantityTonnes,
    required this.advancePaid,
    required this.estimatedHarvest,
    this.status = 'active',
    this.createdAt,
  });

  factory WholesalerContractModel.fromMap(Map<String, dynamic> map, String docId) {
    return WholesalerContractModel(
      id: docId,
      wholesalerId: map['wholesalerId'] ?? map['uid'] ?? '',
      contractNumber: map['contractNumber'] ?? map['contractNo'] ?? docId,
      supplierName: map['supplierName'] ?? map['supplier'] ?? 'Cooperative',
      cropName: map['cropName'] ?? map['crop'] ?? 'Commodity',
      quantityTonnes: (map['quantityTonnes'] as num?)?.toDouble() ??
          (map['quantity'] as num?)?.toDouble() ??
          0.0,
      advancePaid: (map['advancePaid'] as num?)?.toDouble() ?? 0.0,
      estimatedHarvest: map['estimatedHarvest'] ?? map['harvestDate'] ?? 'TBD',
      status: map['status'] ?? 'active',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wholesalerId': wholesalerId,
      'contractNumber': contractNumber,
      'supplierName': supplierName,
      'cropName': cropName,
      'quantityTonnes': quantityTonnes,
      'advancePaid': advancePaid,
      'estimatedHarvest': estimatedHarvest,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
