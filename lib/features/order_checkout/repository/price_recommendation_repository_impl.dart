// Path: lib/features/order_checkout/repository/price_recommendation_repository_impl.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - Repository Implementation)
// Description: Concrete implementation querying Kalimati Mandi REST APIs & computing fair price ranges.

import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/price_recommendation_model.dart';
import '../services/mandi_price_service.dart';
import 'price_recommendation_repository.dart';

/// Implementation class computing fair price recommendations merged with official Kalimati Mandi rates.
class PriceRecommendationRepositoryImpl implements PriceRecommendationRepository {
  final FirebaseFirestore _firestore;
  final MandiPriceService _mandiService;

  PriceRecommendationRepositoryImpl({
    FirebaseFirestore? firestore,
    MandiPriceService? mandiService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _mandiService = mandiService ?? MandiPriceService();

  @override
  Future<PriceRecommendationModel> getPriceRecommendation({
    required String produceName,
    required String category,
    required String unit,
    required double currentPrice,
  }) async {
    // 1. Fetch official Kalimati & Nepal Mandi daily commodity benchmark
    final mandiBenchmark = await _mandiService.fetchMandiPrice(produceName, currentPrice);

    try {
      final doc = await _firestore.collection('market_price_history').doc(produceName.toLowerCase()).get();
      if (doc.exists && doc.data() != null) {
        final model = PriceRecommendationModel.fromMap(doc.data()!);
        return model.copyWithMandiBenchmark(mandiBenchmark);
      }
    } catch (_) {}

    // 2. Compute fair recommendation and merge Kalimati Mandi benchmark
    final computed = PriceRecommendationModel.compute(
      produceName: produceName,
      category: category,
      unit: unit,
      currentPrice: currentPrice,
      mandiBenchmark: mandiBenchmark,
    );

    return computed.copyWithMandiBenchmark(mandiBenchmark);
  }
}
