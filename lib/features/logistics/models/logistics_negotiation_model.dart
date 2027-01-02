import 'package:cloud_firestore/cloud_firestore.dart';

class LogisticsNegotiationModel {
  final String id;
  final String requestId;
  final String offerId;
  final String senderUid;
  final String senderRole; // 'farmer' or 'transporter'
  final String senderName;
  final double proposedPrice;
  final String? message;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime? createdAt;

  const LogisticsNegotiationModel({
    required this.id,
    required this.requestId,
    required this.offerId,
    required this.senderUid,
    required this.senderRole,
    this.senderName = '',
    required this.proposedPrice,
    this.message,
    this.status = 'pending',
    this.createdAt,
  });

  factory LogisticsNegotiationModel.fromMap(Map<String, dynamic> map, String docId) {
    return LogisticsNegotiationModel(
      id: docId,
      requestId: map['requestId'] ?? '',
      offerId: map['offerId'] ?? '',
      senderUid: map['senderUid'] ?? map['uid'] ?? '',
      senderRole: map['senderRole'] ?? map['role'] ?? 'farmer',
      senderName: map['senderName'] ?? map['name'] ?? '',
      proposedPrice: (map['proposedPrice'] as num?)?.toDouble() ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      message: map['message'] ?? map['text'],
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'offerId': offerId,
      'senderUid': senderUid,
      'senderRole': senderRole,
      'senderName': senderName,
      'proposedPrice': proposedPrice,
      'message': message,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
