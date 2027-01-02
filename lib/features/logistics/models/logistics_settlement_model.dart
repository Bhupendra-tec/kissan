import 'package:cloud_firestore/cloud_firestore.dart';

class LogisticsSettlementModel {
  final String id;
  final String transporterUid;
  final String tripTitle;
  final String subtitle;
  final double amount;
  final String status;
  final DateTime? createdAt;

  const LogisticsSettlementModel({
    required this.id,
    required this.transporterUid,
    required this.tripTitle,
    required this.subtitle,
    required this.amount,
    this.status = 'settled',
    this.createdAt,
  });

  String get amountLabel => '+NPR ${amount.toStringAsFixed(0)}';

  factory LogisticsSettlementModel.fromMap(Map<String, dynamic> map, String docId) {
    return LogisticsSettlementModel(
      id: docId,
      transporterUid: map['transporterUid'] ?? map['uid'] ?? '',
      tripTitle: map['tripTitle'] ?? map['title'] ?? 'Trip Settlement',
      subtitle: map['subtitle'] ?? map['details'] ?? 'Direct Transfer',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'settled',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transporterUid': transporterUid,
      'tripTitle': tripTitle,
      'subtitle': subtitle,
      'amount': amount,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
