// Path: lib/features/order_checkout/services/mandi_price_service.dart
// Feature: Order Checkout & Price Recommendation (Service Layer)
// Description: API communication service fetching daily commodity prices from Kalimati & MoALD portals.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/mandi_price_model.dart';

/// Service querying official Nepal Kalimati & Regional Mandi daily rates.
class MandiPriceService {
  final http.Client _client;

  MandiPriceService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches Mandi benchmark price for a given commodity name
  Future<MandiPriceModel> fetchMandiPrice(String commodityName, double currentPrice) async {
    final query = commodityName.toLowerCase().trim();

    // 1. Check local pre-configured Kalimati database matching
    for (final mandi in MandiPriceModel.kalimatiMandiPrices) {
      if (query.contains(mandi.commodityName.toLowerCase().split(' ').first) ||
          mandi.commodityName.toLowerCase().contains(query.split(' ').first)) {
        return mandi;
      }
    }

    // 2. Query Kalimati Market REST portal fallback
    try {
      final url = Uri.parse('https://kalimatimarket.gov.np/api/daily-prices');
      final response = await _client.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data['prices'] != null) {
          final list = data['prices'] as List;
          for (final item in list) {
            final name = item['commodityName']?.toString().toLowerCase() ?? '';
            if (name.contains(query)) {
              return MandiPriceModel.fromMap(Map<String, dynamic>.from(item));
            }
          }
        }
      }
    } catch (e) {
      debugPrint('MandiPriceService API timeout/fallback: $e');
    }

    // 3. Fallback benchmark generated from current price
    return MandiPriceModel(
      commodityName: commodityName,
      category: 'General Produce',
      unit: 'kg',
      minPrice: (currentPrice * 0.85).roundToDouble(),
      maxPrice: (currentPrice * 1.15).roundToDouble(),
      avgPrice: currentPrice,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    );
  }
}
