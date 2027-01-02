import 'package:cloud_firestore/cloud_firestore.dart';

class LogisticsOfferModel {
  final String id;
  final String requestId;
  final String transporterUid;
  final String transporterName;
  final String transporterPhone;
  final double transporterRating;
  final double offeredPrice;
  final double distanceKm;
  final String? message;
  final String status; // 'pending', 'countered', 'accepted', 'rejected', 'closed'
  final DateTime? createdAt;

  const LogisticsOfferModel({
    required this.id,
    required this.requestId,
    required this.transporterUid,
    this.transporterName = 'Logistics Partner',
    this.transporterPhone = '',
    this.transporterRating = 4.8,
    required this.offeredPrice,
    this.distanceKm = 0.0,
    this.message,
    this.status = 'pending',
    this.createdAt,
  });

  factory LogisticsOfferModel.fromMap(Map<String, dynamic> map, String docId) {
    return LogisticsOfferModel(
      id: docId,
      requestId: map['requestId'] ?? '',
      transporterUid: map['transporterUid'] ?? map['driverUid'] ?? map['uid'] ?? '',
      transporterName: map['transporterName'] ?? map['driverName'] ?? 'Logistics Partner',
      transporterPhone: map['transporterPhone'] ?? map['phone'] ?? '',
      transporterRating: (map['transporterRating'] as num?)?.toDouble() ?? 4.8,
      offeredPrice: (map['offeredPrice'] as num?)?.toDouble() ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      message: map['message'] ?? map['note'],
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'transporterUid': transporterUid,
      'transporterName': transporterName,
      'transporterPhone': transporterPhone,
      'transporterRating': transporterRating,
      'offeredPrice': offeredPrice,
      'distanceKm': distanceKm,
      'message': message,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
