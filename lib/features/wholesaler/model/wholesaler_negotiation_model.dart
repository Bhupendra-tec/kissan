import 'package:cloud_firestore/cloud_firestore.dart';

class WholesalerNegotiationModel {
  final String id;
  final String wholesalerId;
  final String supplierName;
  final String commodity;
  final double quantityTonnes;
  final double proposedPrice;
  final double targetPrice;
  final String status;
  final int expiresInHours;
  final DateTime? createdAt;

  const WholesalerNegotiationModel({
    required this.id,
    required this.wholesalerId,
    required this.supplierName,
    required this.commodity,
    required this.quantityTonnes,
    required this.proposedPrice,
    required this.targetPrice,
    this.status = 'pending',
    this.expiresInHours = 12,
    this.createdAt,
  });

  double get totalPayout => quantityTonnes * 1000 * proposedPrice;

  factory WholesalerNegotiationModel.fromMap(Map<String, dynamic> map, String docId) {
    return WholesalerNegotiationModel(
      id: docId,
      wholesalerId: map['wholesalerId'] ?? map['uid'] ?? '',
      supplierName: map['supplierName'] ?? map['supplier'] ?? 'Farmer',
      commodity: map['commodity'] ?? map['crop'] ?? 'Produce',
      quantityTonnes: (map['quantityTonnes'] as num?)?.toDouble() ??
          (map['quantity'] as num?)?.toDouble() ??
          0.0,
      proposedPrice: (map['proposedPrice'] as num?)?.toDouble() ?? 0.0,
      targetPrice: (map['targetPrice'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'pending',
      expiresInHours: (map['expiresInHours'] as num?)?.toInt() ?? 12,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wholesalerId': wholesalerId,
      'supplierName': supplierName,
      'commodity': commodity,
      'quantityTonnes': quantityTonnes,
      'proposedPrice': proposedPrice,
      'targetPrice': targetPrice,
      'status': status,
      'expiresInHours': expiresInHours,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
