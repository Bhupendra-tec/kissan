// Path: lib/features/weather/model/farming_insights_model.dart
// Feature: Weather Forecast (Model Layer)
// Description: Agricultural decision support model generating actionable insights for irrigation, spraying, & harvesting.

import 'weather_model.dart';

/// Farming Weather Insight Model providing actionable advice for farmers.
class FarmingInsightsModel {
  final String irrigationAdvice;
  final String sprayingAdvice;
  final String harvestingAdvice;
  final String cropProtectionNote;

  const FarmingInsightsModel({
    required this.irrigationAdvice,
    required this.sprayingAdvice,
    required this.harvestingAdvice,
    required this.cropProtectionNote,
  });

  /// Computes practical agricultural recommendations based on current weather and rain forecast.
  factory FarmingInsightsModel.generate(CurrentWeather currentWeather, int rainProbability) {
    String irrigation;
    String spraying;
    String harvesting;
    String protection;

    // 1. Irrigation Advice
    if (rainProbability > 40 || currentWeather.rainMm > 2.0) {
      irrigation = 'Rainfall expected ($rainProbability% probability). Hold off on artificial irrigation today to prevent waterlogging.';
    } else if (currentWeather.temperature > 30) {
      irrigation = 'High temperature (${currentWeather.temperature.toStringAsFixed(0)}°C). Irrigate crops early morning or evening to minimize evaporation.';
    } else {
      irrigation = 'Favorable soil moisture conditions. Maintain standard field channel irrigation schedule.';
    }

    // 2. Pesticide / Fertilizer Spraying Advice
    if (currentWeather.windSpeed > 15.0) {
      spraying = 'High wind speed (${currentWeather.windSpeed.toStringAsFixed(1)} km/h). Postpone foliar spraying of pesticides to avoid spray drift.';
    } else if (rainProbability > 50) {
      spraying = 'Avoid spraying fertilizers or bio-pesticides. Rain probability ($rainProbability%) will wash off leaf treatments.';
    } else {
      spraying = 'Calm weather conditions. Ideal window for pesticide, fungicide, and urea liquid spraying.';
    }

    // 3. Harvesting Considerations
    if (rainProbability < 20 && currentWeather.humidity < 70) {
      harvesting = 'Dry sunny weather. Favorable window for harvesting Paddy, Wheat, and Mustard crops.';
    } else {
      harvesting = 'Ensure harvested produce is covered with tarpaulin. Store grain bundles in safe dry sheds.';
    }

    // 4. Crop Disease & Protection
    if (currentWeather.humidity > 78) {
      protection = 'High humidity (${currentWeather.humidity}%). Monitor crops closely for fungal diseases like Late Blight in tomato and Leaf Blast in rice.';
    } else if (currentWeather.tempMin < 8.0) {
      protection = 'Cold wave night. Cover vegetable nursery beds with straw mulch to prevent frost damage.';
    } else {
      protection = 'Standard growing conditions. Keep field drainage channels clear of weed debris.';
    }

    return FarmingInsightsModel(
      irrigationAdvice: irrigation,
      sprayingAdvice: spraying,
      harvestingAdvice: harvesting,
      cropProtectionNote: protection,
    );
  }
}
