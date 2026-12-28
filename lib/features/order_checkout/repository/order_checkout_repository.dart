// Path: lib/features/order_checkout/repository/order_checkout_repository.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Repository Interface)
// Description: Abstract contract declaring stock validation and order transaction contracts.

import '../model/order_model.dart';

/// Abstract Repository declaring the contract for placing orders and verifying inventory.
abstract class OrderCheckoutRepository {
  /// Returns the current authenticated buyer UID
  String? get currentUid;

  /// Verifies whether sufficient stock quantity is available for purchase.
  Future<bool> validateStockAvailability(String produceId, int requestedQty);

  /// Saves the order transaction to Cloud Firestore collection 'orders' atomically.
  Future<String> placeOrder(OrderModel order);

  /// Streams order transactions for the current user.
  Stream<List<OrderModel>> getOrdersStream(String userUid);
}
