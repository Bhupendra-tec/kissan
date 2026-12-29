// Path: lib/features/order_checkout/view/price_recommendation_card.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - View Layer)
// Description: Price recommendation card displaying fair market price ranges, trend badges, & Kalimati Mandi benchmarks.

import 'package:flutter/material.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../model/price_recommendation_model.dart';

/// Price Recommendation Card displaying fair market price ranges & Kalimati Mandi benchmarks.
class PriceRecommendationCard extends StatelessWidget {
  final PriceRecommendationModel recommendation;

  const PriceRecommendationCard({
    super.key,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    final isRising = recommendation.priceTrend == 'rising';
    final isFalling = recommendation.priceTrend == 'falling';

    final trendColor = isRising
        ? const Color(0xFFD97706)
        : (isFalling ? const Color(0xFF10B981) : KYCDashboardTheme.primaryBlue);

    final trendIcon = isRising
        ? Icons.trending_up
        : (isFalling ? Icons.trending_down : Icons.trending_flat);

    final mandi = recommendation.mandiBenchmark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KYCDashboardTheme.alertGreenBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KYCDashboardTheme.alertGreenBorder.withValues(alpha: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.auto_awesome,
                    color: KYCDashboardTheme.primaryBlue,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Fair Market Price Range',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: KYCDashboardTheme.textDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: trendColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, size: 14, color: trendColor),
                    const SizedBox(width: 4),
                    Text(
                      recommendation.priceTrend.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Rs. ${recommendation.minPrice} - Rs. ${recommendation.maxPrice}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.primaryBlue,
                ),
              ),
              Text(
                ' / ${recommendation.unit}',
                style: const TextStyle(
                  fontSize: 13,
                  color: KYCDashboardTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            recommendation.marketNote,
            style: const TextStyle(
              fontSize: 12,
              color: KYCDashboardTheme.textMuted,
              height: 1.3,
            ),
          ),
          if (mandi != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KYCDashboardTheme.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_outlined, size: 16, color: KYCDashboardTheme.primaryBlue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${mandi.marketName}: Min Rs ${mandi.minPrice.toStringAsFixed(0)} • Max Rs ${mandi.maxPrice.toStringAsFixed(0)} • Avg Rs ${mandi.avgPrice.toStringAsFixed(0)} / ${mandi.unit}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: KYCDashboardTheme.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
