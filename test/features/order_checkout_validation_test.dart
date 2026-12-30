// Path: test/features/order_checkout_validation_test.dart
// Feature: Order Checkout & Price Recommendation (Validation - TSK-724)
// Description: Automated end-to-end validation test suite verifying order transaction serialization & receipt generation.

import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/order_checkout/model/order_item_model.dart';
import 'package:kissan/features/order_checkout/model/order_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Place Order Deliverables Validation Suite (TSK-724)', () {
    test('OrderItemModel calculates total price correctly', () {
      const item = OrderItemModel(
        produceId: 'prod_apples',
        produceName: 'Mustang Apples',
        category: 'Fruits',
        unitPrice: 250.0,
        unit: 'kg',
        quantity: 3,
        imagePath: 'assets/fvl_images/fruits/apple.png',
        sellerName: 'Thapa Krishi Farm',
        sellerUid: 'usr_seller_101',
      );

      expect(item.totalPrice, 750.0); // 250 * 3
      final map = item.toMap();
      expect(map['totalPrice'], 750.0);
    });

    test('OrderModel serializes full transaction details with delivery window', () {
      const item = OrderItemModel(
        produceId: 'prod_apples',
        produceName: 'Mustang Apples',
        category: 'Fruits',
        unitPrice: 250.0,
        unit: 'kg',
        quantity: 2,
        imagePath: 'assets/fvl_images/fruits/apple.png',
        sellerName: 'Thapa Krishi Farm',
        sellerUid: 'usr_seller_101',
      );

      final now = DateTime.now();
      final order = OrderModel(
        orderId: 'ord_9901',
        buyerUid: 'usr_buyer_102',
        buyerName: 'Srijana Karki',
        sellerUid: 'usr_seller_101',
        sellerName: 'Thapa Krishi Farm',
        items: [item],
        subtotal: 500.0,
        deliveryFee: 50.0,
        grandTotal: 550.0,
        deliveryAddress: 'Budhanilkantha, Kathmandu',
        contactPhone: '9841234567',
        deliveryWindow: 'Morning (7 AM - 11 AM)',
        status: 'pending',
        createdAt: now,
      );

      final map = order.toMap();
      expect(map['orderId'], 'ord_9901');
      expect(map['grandTotal'], 550.0);
      expect(map['deliveryWindow'], 'Morning (7 AM - 11 AM)');

      final reconstructed = OrderModel.fromMap(map, 'ord_9901');
      expect(reconstructed.buyerName, 'Srijana Karki');
      expect(reconstructed.grandTotal, 550.0);
      expect(reconstructed.items.length, 1);
    });
  });
}
