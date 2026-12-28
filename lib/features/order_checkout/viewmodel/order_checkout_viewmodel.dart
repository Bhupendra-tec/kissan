// Path: lib/features/order_checkout/viewmodel/order_checkout_viewmodel.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - ViewModel Layer)
// Description: ViewModel managing checkout state, quantity steppers, delivery details validation, & order placement.

import 'package:flutter/foundation.dart';
import '../model/order_item_model.dart';
import '../model/order_model.dart';
import '../repository/order_checkout_repository.dart';
import '../repository/order_checkout_repository_impl.dart';

/// ViewModel managing the Place Order Checkout flow and stock validation.
class OrderCheckoutViewModel extends ChangeNotifier {
  final OrderCheckoutRepository _repository;

  int _quantity = 1;
  String _deliveryAddress = 'Kathmandu, Bagmati';
  String _contactPhone = '9841234567';
  String _selectedDeliveryWindow = 'Morning (7 AM - 11 AM)';
  final double _deliveryFee = 50.0;

  bool _isLoading = false;
  bool _isOrderPlaced = false;
  String? _placedOrderId;
  String? _errorMessage;

  static const List<String> deliveryWindows = [
    'Morning (7 AM - 11 AM)',
    'Afternoon (1 PM - 5 PM)',
    'Evening (5 PM - 8 PM)',
  ];

  OrderCheckoutViewModel({OrderCheckoutRepository? repository})
      : _repository = repository ?? OrderCheckoutRepositoryImpl();

  int get quantity => _quantity;
  String get deliveryAddress => _deliveryAddress;
  String get contactPhone => _contactPhone;
  String get selectedDeliveryWindow => _selectedDeliveryWindow;
  double get deliveryFee => _deliveryFee;

  bool get isLoading => _isLoading;
  bool get isOrderPlaced => _isOrderPlaced;
  String? get placedOrderId => _placedOrderId;
  String? get errorMessage => _errorMessage;

  void incrementQuantity() {
    _quantity++;
    notifyListeners();
  }

  void decrementQuantity() {
    if (_quantity > 1) {
      _quantity--;
      notifyListeners();
    }
  }

  void setQuantity(int qty) {
    if (qty >= 1) {
      _quantity = qty;
      notifyListeners();
    }
  }

  void setDeliveryAddress(String address) {
    _deliveryAddress = address;
    notifyListeners();
  }

  void setContactPhone(String phone) {
    _contactPhone = phone;
    notifyListeners();
  }

  void setDeliveryWindow(String window) {
    _selectedDeliveryWindow = window;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Validates stock, calculates totals, and submits order transaction to Firestore
  Future<bool> placeOrder({
    required String produceId,
    required String produceName,
    required String category,
    required double unitPrice,
    required String unit,
    required String imagePath,
    required String sellerName,
    required String sellerUid,
    required String buyerName,
  }) async {
    // 1. Validation
    if (_deliveryAddress.trim().isEmpty) {
      _errorMessage = 'Please enter delivery address.';
      notifyListeners();
      return false;
    }

    if (_contactPhone.trim().isEmpty) {
      _errorMessage = 'Please enter contact phone number.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _isOrderPlaced = false;
    _errorMessage = null;
    notifyListeners();

    try {
      // 2. Stock Validation Check
      final isStockAvailable = await _repository.validateStockAvailability(produceId, _quantity);
      if (!isStockAvailable) {
        _isLoading = false;
        _errorMessage = 'Requested quantity exceeds available stock.';
        notifyListeners();
        return false;
      }

      // 3. Build Order & Items
      final orderItem = OrderItemModel(
        produceId: produceId,
        produceName: produceName,
        category: category,
        unitPrice: unitPrice,
        unit: unit,
        quantity: _quantity,
        imagePath: imagePath,
        sellerName: sellerName,
        sellerUid: sellerUid,
      );

      final subtotal = orderItem.totalPrice;
      final grandTotal = subtotal + _deliveryFee;
      final uid = _repository.currentUid ?? 'usr_buyer_demo';

      final order = OrderModel(
        orderId: '',
        buyerUid: uid,
        buyerName: buyerName.trim().isEmpty ? 'Srijana Karki' : buyerName.trim(),
        sellerUid: sellerUid,
        sellerName: sellerName.trim().isEmpty ? 'Thapa Krishi Farm' : sellerName.trim(),
        items: [orderItem],
        subtotal: subtotal,
        deliveryFee: _deliveryFee,
        grandTotal: grandTotal,
        deliveryAddress: _deliveryAddress.trim(),
        contactPhone: _contactPhone.trim(),
        deliveryWindow: _selectedDeliveryWindow,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      // 4. Save to Firestore
      final orderId = await _repository.placeOrder(order);
      _placedOrderId = orderId;
      _isLoading = false;
      _isOrderPlaced = true;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to place order: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }
}
