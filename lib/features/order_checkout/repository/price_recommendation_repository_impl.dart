// Path: lib/features/order_checkout/repository/price_recommendation_repository_impl.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Repository Implementation)
// Description: Concrete implementation querying market price history and computing fair price ranges.

import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/price_recommendation_model.dart';
import 'price_recommendation_repository.dart';

/// Implementation class computing fair price range recommendations using Firestore market history.
class PriceRecommendationRepositoryImpl implements PriceRecommendationRepository {
  final FirebaseFirestore _firestore;

  PriceRecommendationRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<PriceRecommendationModel> getPriceRecommendation({
    required String produceName,
    required String category,
    required String unit,
    required double currentPrice,
  }) async {
    try {
      final doc = await _firestore.collection('market_price_history').doc(produceName.toLowerCase()).get();
      if (doc.exists && doc.data() != null) {
        return PriceRecommendationModel.fromMap(doc.data()!);
      }
    } catch (_) {}

    // Fallback computation using unit price and fair range calculation
    return PriceRecommendationModel.compute(
      produceName: produceName,
      category: category,
      unit: unit,
      currentPrice: currentPrice,
    );
  }
}
