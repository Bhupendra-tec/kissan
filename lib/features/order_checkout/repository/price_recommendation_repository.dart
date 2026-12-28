// Path: lib/features/order_checkout/repository/price_recommendation_repository.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Repository Interface)
// Description: Abstract contract declaring market price recommendation and historical pricing queries.

import '../model/price_recommendation_model.dart';

/// Abstract Repository declaring the contract for computing fair price recommendations.
abstract class PriceRecommendationRepository {
  /// Computes fair market price recommendation for produce items.
  Future<PriceRecommendationModel> getPriceRecommendation({
    required String produceName,
    required String category,
    required String unit,
    required double currentPrice,
  });
}
