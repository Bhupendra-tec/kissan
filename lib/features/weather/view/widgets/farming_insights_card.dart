// Path: lib/features/weather/view/widgets/farming_insights_card.dart
// Feature: Weather Forecast (View Layer - Widgets)
// Description: Actionable "Farming Weather Insights" card providing agricultural advice for irrigation, spraying, & harvest.

import 'package:flutter/material.dart';
import '../../../kyc/shared/theme/kyc_theme.dart';
import '../../model/farming_insights_model.dart';

/// "Farming Weather Insights" Decision Support Card for Farmers
class FarmingInsightsCard extends StatelessWidget {
  final FarmingInsightsModel insights;

  const FarmingInsightsCard({
    super.key,
    required this.insights,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: KYCDashboardTheme.alertGreenBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: KYCDashboardTheme.alertGreenBorder.withValues(alpha: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.psychology_alt_outlined,
                color: KYCDashboardTheme.primaryBlue,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Farming Weather Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Practical agricultural guidance based on local meteorological observations.',
            style: TextStyle(
              fontSize: 11.5,
              color: KYCDashboardTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          _buildAdviceTile(
            icon: Icons.water_drop_outlined,
            title: 'Irrigation Planning',
            description: insights.irrigationAdvice,
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildAdviceTile(
            icon: Icons.sanitizer_outlined,
            title: 'Pesticide & Fertilizer Spraying',
            description: insights.sprayingAdvice,
            color: Colors.amber.shade800,
          ),
          const SizedBox(height: 12),
          _buildAdviceTile(
            icon: Icons.agriculture_outlined,
            title: 'Harvesting & Fieldwork',
            description: insights.harvestingAdvice,
            color: KYCDashboardTheme.primaryBlue,
          ),
          const SizedBox(height: 12),
          _buildAdviceTile(
            icon: Icons.shield_outlined,
            title: 'Crop Disease & Frost Protection',
            description: insights.cropProtectionNote,
            color: Colors.purple.shade700,
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceTile({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KYCDashboardTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: KYCDashboardTheme.textDark,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
