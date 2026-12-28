// Path: lib/features/order_checkout/model/order_model.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Model Layer)
// Description: Full transaction order model for placed produce checkout requests.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item_model.dart';

/// Full Order Transaction model stored in Cloud Firestore collection 'orders'.
class OrderModel {
  final String orderId;
  final String buyerUid;
  final String buyerName;
  final String sellerUid;
  final String sellerName;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double grandTotal;
  final String deliveryAddress;
  final String contactPhone;
  final String deliveryWindow;
  final String status; // 'pending', 'confirmed', 'in_transit', 'delivered'
  final DateTime? createdAt;

  const OrderModel({
    required this.orderId,
    required this.buyerUid,
    required this.buyerName,
    required this.sellerUid,
    required this.sellerName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.grandTotal,
    required this.deliveryAddress,
    required this.contactPhone,
    required this.deliveryWindow,
    this.status = 'pending',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'buyerUid': buyerUid,
      'buyerName': buyerName,
      'sellerUid': sellerUid,
      'sellerName': sellerName,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'grandTotal': grandTotal,
      'deliveryAddress': deliveryAddress,
      'contactPhone': contactPhone,
      'deliveryWindow': deliveryWindow,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    List<OrderItemModel> parsedItems = [];
    if (map['items'] != null && map['items'] is List) {
      parsedItems = (map['items'] as List)
          .map((i) => OrderItemModel.fromMap(Map<String, dynamic>.from(i)))
          .toList();
    }

    return OrderModel(
      orderId: docId,
      buyerUid: map['buyerUid'] ?? '',
      buyerName: map['buyerName'] ?? '',
      sellerUid: map['sellerUid'] ?? '',
      sellerName: map['sellerName'] ?? '',
      items: parsedItems,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0.0,
      deliveryAddress: map['deliveryAddress'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      deliveryWindow: map['deliveryWindow'] ?? 'Morning (7 AM - 11 AM)',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
