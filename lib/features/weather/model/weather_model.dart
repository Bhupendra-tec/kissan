// Path: lib/features/weather/model/weather_model.dart
// Feature: Weather Forecast (Model Layer)
// Description: Strongly typed models for Current Weather observations, Hourly Forecasts, 7-Day Forecasts, & DHM Alerts.

import 'package:flutter/material.dart';

/// Helper translating WMO weather codes to human-readable condition text and icons
class WeatherCodeHelper {
  static String getCondition(int code) {
    switch (code) {
      case 0:
        return 'Clear Sky';
      case 1:
        return 'Mainly Clear';
      case 2:
        return 'Partly Cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy / Mist';
      case 51:
      case 53:
      case 55:
        return 'Light Drizzle';
      case 61:
      case 63:
        return 'Moderate Rain';
      case 65:
        return 'Heavy Rainfall';
      case 80:
      case 81:
      case 82:
        return 'Rain Showers';
      case 95:
      case 96:
      case 99:
        return 'Thunderstorm Warning';
      default:
        return 'Partly Cloudy';
    }
  }

  static IconData getIcon(int code) {
    switch (code) {
      case 0:
      case 1:
        return Icons.wb_sunny_rounded;
      case 2:
      case 3:
        return Icons.cloud_rounded;
      case 45:
      case 48:
        return Icons.cloud_queue_rounded;
      case 51:
      case 53:
      case 55:
      case 61:
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return Icons.thunderstorm_outlined;
      case 95:
      case 96:
      case 99:
        return Icons.flash_on_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }
}

/// Current Weather Observation Model
class CurrentWeather {
  final double temperature;
  final double feelsLike;
  final double tempMax;
  final double tempMin;
  final int humidity;
  final double windSpeed;
  final int windDirection;
  final double rainMm;
  final int weatherCode;
  final String conditionText;
  final DateTime updatedAt;

  const CurrentWeather({
    required this.temperature,
    required this.feelsLike,
    required this.tempMax,
    required this.tempMin,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.rainMm,
    required this.weatherCode,
    required this.conditionText,
    required this.updatedAt,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json, Map<String, dynamic>? dailyJson) {
    final code = json['weather_code'] ?? 1;
    final maxTempList = dailyJson?['temperature_2m_max'] as List?;
    final minTempList = dailyJson?['temperature_2m_min'] as List?;

    final maxT = maxTempList != null && maxTempList.isNotEmpty
        ? (maxTempList.first as num).toDouble()
        : (json['temperature_2m'] as num?)?.toDouble() ?? 24.0;
    final minT = minTempList != null && minTempList.isNotEmpty
        ? (minTempList.first as num).toDouble()
        : (json['temperature_2m'] as num?)?.toDouble() ?? 14.0;

    return CurrentWeather(
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 22.0,
      feelsLike: (json['apparent_temperature'] as num?)?.toDouble() ?? 21.0,
      tempMax: maxT,
      tempMin: minT,
      humidity: (json['relative_humidity_2m'] as num?)?.toInt() ?? 65,
      windSpeed: (json['wind_speed_10m'] as num?)?.toDouble() ?? 4.5,
      windDirection: (json['wind_direction_10m'] as num?)?.toInt() ?? 180,
      rainMm: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: code,
      conditionText: WeatherCodeHelper.getCondition(code),
      updatedAt: DateTime.now(),
    );
  }
}

/// Hourly Forecast Model
class HourlyForecast {
  final String timeStr;
  final double temp;
  final int humidity;
  final int precipitationProb;
  final int weatherCode;

  const HourlyForecast({
    required this.timeStr,
    required this.temp,
    required this.humidity,
    required this.precipitationProb,
    required this.weatherCode,
  });
}

/// Multi-Day Daily Forecast Model
class DailyForecast {
  final String dateStr;
  final String dayName;
  final double tempMax;
  final double tempMin;
  final double precipitationSum;
  final int precipitationProb;
  final int weatherCode;
  final String conditionText;

  const DailyForecast({
    required this.dateStr,
    required this.dayName,
    required this.tempMax,
    required this.tempMin,
    required this.precipitationSum,
    required this.precipitationProb,
    required this.weatherCode,
    required this.conditionText,
  });
}

/// Official Weather Warning & Alert Model
class WeatherAlert {
  final String alertId;
  final String title;
  final String severity; // 'Warning', 'Advisory', 'Watch'
  final String location;
  final String description;
  final DateTime issuedAt;
  final String emergencyContact;

  const WeatherAlert({
    required this.alertId,
    required this.title,
    required this.severity,
    required this.location,
    required this.description,
    required this.issuedAt,
    this.emergencyContact = '1155 (Nepal DHM Toll-Free Hotline)',
  });
}
