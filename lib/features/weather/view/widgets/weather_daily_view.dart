// Path: lib/features/weather/view/widgets/weather_daily_view.dart
// Feature: Weather Forecast (View Layer - Widgets)
// Description: Multi-day 7-day weather forecast list view showing max/min temp and rain probability.

import 'package:flutter/material.dart';
import '../../../kyc/shared/theme/kyc_theme.dart';
import '../../model/weather_model.dart';

/// 7-Day Multi-Day Forecast List Widget
class WeatherDailyView extends StatelessWidget {
  final List<DailyForecast> dailyForecasts;

  const WeatherDailyView({
    super.key,
    required this.dailyForecasts,
  });

  @override
  Widget build(BuildContext context) {
    if (dailyForecasts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '7-Day Weather Outlook',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: KYCDashboardTheme.textDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: KYCDashboardTheme.borderLight),
          ),
          child: Column(
            children: List.generate(dailyForecasts.length, (index) {
              final item = dailyForecasts[index];
              final isLast = index == dailyForecasts.length - 1;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(
                            item.dayName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: KYCDashboardTheme.textDark,
                            ),
                          ),
                        ),
                        Icon(
                          WeatherCodeHelper.getIcon(item.weatherCode),
                          color: KYCDashboardTheme.primaryBlue,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.conditionText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: KYCDashboardTheme.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.precipitationProb > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '💧${item.precipitationProb}%',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        const SizedBox(width: 12),
                        Text(
                          '${item.tempMax.toStringAsFixed(0)}° / ${item.tempMin.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: KYCDashboardTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast) const Divider(height: 1, color: KYCDashboardTheme.borderLight),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
