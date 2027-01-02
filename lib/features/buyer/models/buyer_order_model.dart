import 'package:cloud_firestore/cloud_firestore.dart';

class BuyerOrderModel {
  final String id;
  final String buyerUid;
  final String orderNumber;
  final String productName;
  final double totalPrice;
  final double quantity;
  final String unit;
  final String status;
  final String dateLabel;
  final String? imageUrl;
  final DateTime? createdAt;

  const BuyerOrderModel({
    required this.id,
    required this.buyerUid,
    required this.orderNumber,
    required this.productName,
    required this.totalPrice,
    required this.quantity,
    this.unit = 'kg',
    required this.status,
    required this.dateLabel,
    this.imageUrl,
    this.createdAt,
  });

  factory BuyerOrderModel.fromMap(Map<String, dynamic> map, String docId) {
    return BuyerOrderModel(
      id: docId,
      buyerUid: map['buyerUid'] ?? map['uid'] ?? map['buyerId'] ?? '',
      orderNumber: map['orderNumber'] ?? map['orderNo'] ?? docId,
      productName: map['productName'] ?? map['product'] ?? map['name'] ?? 'Produce Order',
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ??
          (map['price'] as num?)?.toDouble() ??
          0.0,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: map['unit'] ?? 'kg',
      status: map['status'] ?? 'In Progress',
      dateLabel: map['dateLabel'] ?? map['date'] ?? 'Recently',
      imageUrl: map['imageUrl'] ?? map['imagePath'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'buyerUid': buyerUid,
      'orderNumber': orderNumber,
      'productName': productName,
      'totalPrice': totalPrice,
      'quantity': quantity,
      'unit': unit,
      'status': status,
      'dateLabel': dateLabel,
      'imageUrl': imageUrl,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
