import 'package:cloud_firestore/cloud_firestore.dart';

class MarketPriceModel {
  final String id;
  final String commodityName;
  final String mandiName;
  final num price;
  final String unit;
  final String priceChange;
  final bool isPositive;
  final DateTime? updatedAt;

  const MarketPriceModel({
    required this.id,
    required this.commodityName,
    required this.mandiName,
    required this.price,
    required this.unit,
    required this.priceChange,
    required this.isPositive,
    this.updatedAt,
  });

  factory MarketPriceModel.fromMap(Map<String, dynamic> map, String docId) {
    return MarketPriceModel(
      id: docId,
      commodityName: map['commodityName'] ?? map['title'] ?? map['name'] ?? 'Produce',
      mandiName: map['mandiName'] ?? map['subtitle'] ?? map['location'] ?? 'Local Mandi',
      price: (map['price'] as num?) ?? 0,
      unit: map['unit'] ?? 'kg',
      priceChange: map['priceChange'] ?? map['change'] ?? '+0.0%',
      isPositive: map['isPositive'] ?? true,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'commodityName': commodityName,
      'mandiName': mandiName,
      'price': price,
      'unit': unit,
      'priceChange': priceChange,
      'isPositive': isPositive,
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
