// Path: lib/features/order_checkout/viewmodel/price_recommendation_viewmodel.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - ViewModel Layer)
// Description: ViewModel calculating fair market price ranges and market trend indicators for produce listings.

import 'package:flutter/foundation.dart';
import '../model/price_recommendation_model.dart';
import '../repository/price_recommendation_repository.dart';
import '../repository/price_recommendation_repository_impl.dart';

/// ViewModel computing price recommendations and market price ranges.
class PriceRecommendationViewModel extends ChangeNotifier {
  final PriceRecommendationRepository _repository;

  PriceRecommendationModel? _recommendation;
  bool _isLoading = false;
  String? _errorMessage;

  PriceRecommendationViewModel({PriceRecommendationRepository? repository})
      : _repository = repository ?? PriceRecommendationRepositoryImpl();

  PriceRecommendationModel? get recommendation => _recommendation;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetches/computes price recommendation for a given produce item
  Future<void> fetchPriceRecommendation({
    required String produceName,
    required String category,
    required String unit,
    required double currentPrice,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recommendation = await _repository.getPriceRecommendation(
        produceName: produceName,
        category: category,
        unit: unit,
        currentPrice: currentPrice,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
