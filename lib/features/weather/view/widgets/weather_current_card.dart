// Path: lib/features/weather/view/widgets/weather_current_card.dart
// Feature: Weather Forecast (View Layer - Widgets)
// Description: Prominent Current Weather card displaying observation metrics, condition icons, and last updated time.

import 'package:flutter/material.dart';
import '../../model/weather_model.dart';

/// Prominent Current Weather Observation Card
class WeatherCurrentCard extends StatelessWidget {
  final CurrentWeather currentWeather;
  final String locationName;
  final bool isOfflineCached;

  const WeatherCurrentCard({
    super.key,
    required this.currentWeather,
    required this.locationName,
    this.isOfflineCached = false,
  });

  @override
  Widget build(BuildContext context) {
    final updateTimeStr = '${currentWeather.updatedAt.hour.toString().padLeft(2, '0')}:${currentWeather.updatedAt.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F7D3A), Color(0xFF15963F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F7D3A).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white70, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    locationName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isOfflineCached ? 'Cached ($updateTimeStr)' : 'Updated $updateTimeStr',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${currentWeather.temperature.toStringAsFixed(0)}°',
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text(
                          'C',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentWeather.conditionText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Feels like ${currentWeather.feelsLike.toStringAsFixed(0)}°C • H:${currentWeather.tempMax.toStringAsFixed(0)}° L:${currentWeather.tempMin.toStringAsFixed(0)}°',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Icon(
                WeatherCodeHelper.getIcon(currentWeather.weatherCode),
                color: Colors.amberAccent,
                size: 72,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetric('Humidity', '${currentWeather.humidity}%', Icons.water_drop_outlined),
              _buildMetric('Wind', '${currentWeather.windSpeed.toStringAsFixed(1)} km/h', Icons.air_rounded),
              _buildMetric('Rainfall', '${currentWeather.rainMm.toStringAsFixed(1)} mm', Icons.umbrella_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
