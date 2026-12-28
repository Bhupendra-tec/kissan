// Path: lib/features/order_checkout/model/order_item_model.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Model Layer)
// Description: Represents an individual produce line item within a placed order transaction.

/// Order Item model representing a produce item, quantity, unit, and item subtotal.
class OrderItemModel {
  final String produceId;
  final String produceName;
  final String category;
  final double unitPrice;
  final String unit;
  final int quantity;
  final String imagePath;
  final String sellerName;
  final String sellerUid;

  const OrderItemModel({
    required this.produceId,
    required this.produceName,
    required this.category,
    required this.unitPrice,
    required this.unit,
    required this.quantity,
    required this.imagePath,
    required this.sellerName,
    required this.sellerUid,
  });

  /// Total calculated price for this line item
  double get totalPrice => unitPrice * quantity;

  /// Serializes line item to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'produceId': produceId,
      'produceName': produceName,
      'category': category,
      'unitPrice': unitPrice,
      'unit': unit,
      'quantity': quantity,
      'imagePath': imagePath,
      'sellerName': sellerName,
      'sellerUid': sellerUid,
      'totalPrice': totalPrice,
    };
  }

  /// Deserializes map document into an OrderItemModel instance
  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      produceId: map['produceId'] ?? '',
      produceName: map['produceName'] ?? '',
      category: map['category'] ?? 'Vegetables',
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] ?? 'kg',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      imagePath: map['imagePath'] ?? 'assets/fvl_images/vegetables/tomatoes.png',
      sellerName: map['sellerName'] ?? '',
      sellerUid: map['sellerUid'] ?? '',
    );
  }
}
