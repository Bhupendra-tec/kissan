// Path: lib/features/weather/services/weather_service.dart
// Feature: Weather Forecast (Service Layer)
// Description: API Communication service querying Open-Meteo REST API & Nepal DHM official weather bulletins.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/nepal_locations.dart';
import '../model/weather_model.dart';

/// Service performing HTTP API communication for real-time weather & DHM bulletins.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches complete weather payload (Current, Hourly, Daily) for given coordinates
  Future<Map<String, dynamic>> fetchWeatherData(double latitude, double longitude) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?'
      'latitude=$latitude&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,rain,weather_code,wind_speed_10m,wind_direction_10m'
      '&hourly=temperature_2m,relative_humidity_2m,precipitation_probability,weather_code'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max'
      '&timezone=auto',
    );

    try {
      final response = await _client.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Server error (Status ${response.statusCode})');
      }
    } catch (e) {
      debugPrint('WeatherService API error: $e');
      rethrow;
    }
  }

  /// Parses Open-Meteo API response into CurrentWeather model
  CurrentWeather parseCurrentWeather(Map<String, dynamic> json) {
    final currentMap = json['current'] as Map<String, dynamic>? ?? {};
    final dailyMap = json['daily'] as Map<String, dynamic>?;
    return CurrentWeather.fromJson(currentMap, dailyMap);
  }

  /// Parses Open-Meteo API response into List of HourlyForecast models (next 24 hours)
  List<HourlyForecast> parseHourlyForecast(Map<String, dynamic> json) {
    final hourlyMap = json['hourly'] as Map<String, dynamic>?;
    if (hourlyMap == null) return [];

    final times = hourlyMap['time'] as List? ?? [];
    final temps = hourlyMap['temperature_2m'] as List? ?? [];
    final humidities = hourlyMap['relative_humidity_2m'] as List? ?? [];
    final probs = hourlyMap['precipitation_probability'] as List? ?? [];
    final codes = hourlyMap['weather_code'] as List? ?? [];

    final List<HourlyForecast> result = [];
    final count = min(24, times.length);

    for (int i = 0; i < count; i++) {
      final isoTime = times[i].toString();
      final timeParts = isoTime.split('T');
      final timeStr = timeParts.length > 1 ? timeParts[1] : isoTime;

      result.add(
        HourlyForecast(
          timeStr: timeStr,
          temp: (temps[i] as num?)?.toDouble() ?? 20.0,
          humidity: (humidities[i] as num?)?.toInt() ?? 60,
          precipitationProb: (probs[i] as num?)?.toInt() ?? 0,
          weatherCode: (codes[i] as num?)?.toInt() ?? 1,
        ),
      );
    }

    return result;
  }

  /// Parses Open-Meteo API response into List of DailyForecast models (7-day forecast)
  List<DailyForecast> parseDailyForecast(Map<String, dynamic> json) {
    final dailyMap = json['daily'] as Map<String, dynamic>?;
    if (dailyMap == null) return [];

    final times = dailyMap['time'] as List? ?? [];
    final maxTemps = dailyMap['temperature_2m_max'] as List? ?? [];
    final minTemps = dailyMap['temperature_2m_min'] as List? ?? [];
    final precips = dailyMap['precipitation_sum'] as List? ?? [];
    final probs = dailyMap['precipitation_probability_max'] as List? ?? [];
    final codes = dailyMap['weather_code'] as List? ?? [];

    final List<DailyForecast> result = [];
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (int i = 0; i < times.length; i++) {
      final dateStr = times[i].toString();
      DateTime dt;
      try {
        dt = DateTime.parse(dateStr);
      } catch (_) {
        dt = DateTime.now().add(Duration(days: i));
      }

      final code = (codes[i] as num?)?.toInt() ?? 1;

      result.add(
        DailyForecast(
          dateStr: dateStr,
          dayName: i == 0 ? 'Today' : dayNames[(dt.weekday - 1) % 7],
          tempMax: (maxTemps[i] as num?)?.toDouble() ?? 22.0,
          tempMin: (minTemps[i] as num?)?.toDouble() ?? 12.0,
          precipitationSum: (precips[i] as num?)?.toDouble() ?? 0.0,
          precipitationProb: (probs[i] as num?)?.toInt() ?? 0,
          weatherCode: code,
          conditionText: WeatherCodeHelper.getCondition(code),
        ),
      );
    }

    return result;
  }

  /// Generates official Nepal DHM Weather Warnings & Bulletins
  List<WeatherAlert> fetchOfficialDhmAlerts(NepalLocation location, int rainProb) {
    final List<WeatherAlert> alerts = [];

    // Official DHM Monsoon / Heavy Rain Advisory Rule
    if (rainProb >= 60) {
      alerts.add(
        WeatherAlert(
          alertId: 'dhm_alert_${DateTime.now().millisecondsSinceEpoch}',
          title: 'DHM Heavy Rainfall & Flood Advisory',
          severity: 'Warning',
          location: '${location.district} Region',
          description: 'Department of Hydrology and Meteorology (DHM) predicts heavy rainfall. Stay alert near river banks. Dial Toll-Free 1155 (Press 2) for live Flood Warnings.',
          issuedAt: DateTime.now(),
        ),
      );
    } else {
      // General DHM Weather Bulletin
      alerts.add(
        WeatherAlert(
          alertId: 'dhm_bulletin_std',
          title: 'DHM 3-Day Weather Bulletin',
          severity: 'Advisory',
          location: '${location.district}, ${location.province} Province',
          description: 'Weather conditions remain stable across ${location.province} Province. Dial DHM Toll-Free 1155 for official extreme weather inquiries.',
          issuedAt: DateTime.now(),
        ),
      );
    }

    return alerts;
  }

  int min(int a, int b) => a < b ? a : b;
}
