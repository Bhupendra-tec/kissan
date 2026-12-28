// Path: lib/features/weather/view/widgets/weather_hourly_view.dart
// Feature: Weather Forecast (View Layer - Widgets)
// Description: Horizontal scroll view displaying 24-hour hourly weather forecast with rain probability.

import 'package:flutter/material.dart';
import '../../../kyc/shared/theme/kyc_theme.dart';
import '../../model/weather_model.dart';

/// Hourly Forecast Horizontal List View
class WeatherHourlyView extends StatelessWidget {
  final List<HourlyForecast> hourlyForecasts;

  const WeatherHourlyView({
    super.key,
    required this.hourlyForecasts,
  });

  @override
  Widget build(BuildContext context) {
    if (hourlyForecasts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hourly Forecast (Next 24 Hours)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: KYCDashboardTheme.textDark,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hourlyForecasts.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = hourlyForecasts[index];
              return Container(
                width: 72,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KYCDashboardTheme.borderLight),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.timeStr,
                      style: const TextStyle(
                        fontSize: 11,
                        color: KYCDashboardTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(
                      WeatherCodeHelper.getIcon(item.weatherCode),
                      color: KYCDashboardTheme.primaryBlue,
                      size: 24,
                    ),
                    Text(
                      '${item.temp.toStringAsFixed(0)}°C',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: KYCDashboardTheme.textDark,
                      ),
                    ),
                    if (item.precipitationProb > 0)
                      Text(
                        '💧${item.precipitationProb}%',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
