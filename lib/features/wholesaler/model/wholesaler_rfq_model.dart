import 'package:cloud_firestore/cloud_firestore.dart';

class WholesalerRfqModel {
  final String id;
  final String wholesalerId;
  final String title;
  final String commodity;
  final double quantityTonnes;
  final double targetPricePerKg;
  final String deadline;
  final String status;
  final int bidsCount;
  final DateTime? createdAt;

  const WholesalerRfqModel({
    required this.id,
    required this.wholesalerId,
    required this.title,
    required this.commodity,
    required this.quantityTonnes,
    required this.targetPricePerKg,
    required this.deadline,
    this.status = 'active',
    this.bidsCount = 0,
    this.createdAt,
  });

  factory WholesalerRfqModel.fromMap(Map<String, dynamic> map, String docId) {
    return WholesalerRfqModel(
      id: docId,
      wholesalerId: map['wholesalerId'] ?? map['uid'] ?? '',
      title: map['title'] ?? map['name'] ?? 'RFQ Request',
      commodity: map['commodity'] ?? map['crop'] ?? 'Produce',
      quantityTonnes: (map['quantityTonnes'] as num?)?.toDouble() ??
          (map['quantity'] as num?)?.toDouble() ??
          0.0,
      targetPricePerKg: (map['targetPricePerKg'] as num?)?.toDouble() ??
          (map['targetPrice'] as num?)?.toDouble() ??
          0.0,
      deadline: map['deadline'] ?? map['deadlineDate'] ?? 'TBD',
      status: map['status'] ?? 'active',
      bidsCount: (map['bidsCount'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wholesalerId': wholesalerId,
      'title': title,
      'commodity': commodity,
      'quantityTonnes': quantityTonnes,
      'targetPricePerKg': targetPricePerKg,
      'deadline': deadline,
      'status': status,
      'bidsCount': bidsCount,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
