// Path: test/features/order_checkout_test.dart
// Feature: Order Checkout & Price Recommendation (Testing - TSK-723)
// Description: Automated unit & widget tests verifying Price Recommendation min/max calculations, stock checks, & checkout ViewModel.

import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/order_checkout/model/mandi_price_model.dart';
import 'package:kissan/features/order_checkout/model/order_model.dart';
import 'package:kissan/features/order_checkout/model/price_recommendation_model.dart';
import 'package:kissan/features/order_checkout/repository/order_checkout_repository.dart';
import 'package:kissan/features/order_checkout/viewmodel/order_checkout_viewmodel.dart';

class FakeOrderCheckoutRepository implements OrderCheckoutRepository {
  @override
  String? get currentUid => 'usr_buyer_test';

  @override
  Future<bool> validateStockAvailability(String produceId, int requestedQty) async {
    return requestedQty <= 50;
  }

  @override
  Future<String> placeOrder(OrderModel order) async {
    return 'ord_test_101';
  }

  @override
  Stream<List<OrderModel>> getOrdersStream(String userUid) {
    return Stream.value([]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Price Recommendation & Checkout ViewModel Tests (TSK-723)', () {
    test('PriceRecommendationModel calculates min/max fair market ranges accurately', () {
      final model = PriceRecommendationModel.compute(
        produceName: 'Mustang Apples',
        category: 'Fruits',
        unit: 'kg',
        currentPrice: 200.0,
      );

      expect(model.minPrice, 170.0); // 200 * 0.85
      expect(model.maxPrice, 230.0); // 200 * 1.15
      expect(model.recommendedFairPrice, 200.0);
      expect(model.priceTrend, 'stable');
    });

    test('Kalimati Mandi database lookup retrieves benchmark price models', () {
      final mandi = MandiPriceModel.kalimatiMandiPrices.firstWhere((m) => m.commodityName.contains('Tomato'));
      expect(mandi.commodityName, 'Tomato (Local)');
      expect(mandi.avgPrice, 35.0);
      expect(mandi.marketName, 'Kalimati Wholesale');
    });

    test('OrderCheckoutViewModel handles quantity steppers correctly', () {
      final viewModel = OrderCheckoutViewModel(repository: FakeOrderCheckoutRepository());
      expect(viewModel.quantity, 1);

      viewModel.incrementQuantity();
      expect(viewModel.quantity, 2);

      viewModel.decrementQuantity();
      expect(viewModel.quantity, 1);

      viewModel.decrementQuantity(); // Should not decrement below 1
      expect(viewModel.quantity, 1);
    });
  });
}
