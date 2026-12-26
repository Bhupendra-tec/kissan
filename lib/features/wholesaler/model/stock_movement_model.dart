import 'package:cloud_firestore/cloud_firestore.dart';

class StockMovementModel {
  final String movementId;
  final String warehouseId;
  final String wholesalerId;
  final String product;
  final double quantityTonnes;
  final String movementType; // 'received' or 'dispatched'
  final String status; // 'pending' or 'confirmed'
  final DateTime? movementDate;
  final String recordedBy;
  final DateTime? confirmedAt;

  const StockMovementModel({
    required this.movementId,
    required this.warehouseId,
    required this.wholesalerId,
    required this.product,
    required this.quantityTonnes,
    required this.movementType,
    this.status = 'pending',
    this.movementDate,
    required this.recordedBy,
    this.confirmedAt,
  });

  factory StockMovementModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StockMovementModel(
      movementId: documentId,
      warehouseId: map['warehouseId'] ?? '',
      wholesalerId: map['wholesalerId'] ?? '',
      product: map['product'] ?? '',
      quantityTonnes: (map['quantityTonnes'] as num?)?.toDouble() ?? 0.0,
      movementType: map['movementType'] ?? 'received',
      status: map['status'] ?? 'pending',
      movementDate: (map['movementDate'] as Timestamp?)?.toDate(),
      recordedBy: map['recordedBy'] ?? '',
      confirmedAt: (map['confirmedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'warehouseId': warehouseId,
      'wholesalerId': wholesalerId,
      'product': product,
      'quantityTonnes': quantityTonnes,
      'movementType': movementType,
      'status': status,
      'movementDate': movementDate != null ? Timestamp.fromDate(movementDate!) : FieldValue.serverTimestamp(),
      'recordedBy': recordedBy,
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
    };
  }

  StockMovementModel copyWith({
    String? product,
    double? quantityTonnes,
    String? movementType,
    String? status,
    DateTime? movementDate,
    DateTime? confirmedAt,
  }) {
    return StockMovementModel(
      movementId: movementId,
      warehouseId: warehouseId,
      wholesalerId: wholesalerId,
      product: product ?? this.product,
      quantityTonnes: quantityTonnes ?? this.quantityTonnes,
      movementType: movementType ?? this.movementType,
      status: status ?? this.status,
      movementDate: movementDate ?? this.movementDate,
      recordedBy: recordedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }
}
