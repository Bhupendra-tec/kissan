// Path: lib/features/weather/viewmodel/weather_provider.dart
// Feature: Weather Forecast (ViewModel Layer)
// Description: State manager handling weather loading, manual district selection, & pull-to-refresh.

import 'package:flutter/foundation.dart';
import '../model/nepal_locations.dart';
import '../repository/weather_repository.dart';

/// Weather Provider state manager handling weather data loading & district updates.
class WeatherProvider extends ChangeNotifier {
  final WeatherRepository _repository;

  NepalLocation _selectedLocation = NepalLocation.defaultLocation;
  WeatherDataBundle? _weatherBundle;
  bool _isLoading = false;
  String? _errorMessage;

  WeatherProvider({WeatherRepository? repository})
      : _repository = repository ?? WeatherRepository() {
    loadWeather();
  }

  NepalLocation get selectedLocation => _selectedLocation;
  WeatherDataBundle? get weatherBundle => _weatherBundle;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Loads weather data for current selected Nepal location
  Future<void> loadWeather({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _weatherBundle = await _repository.getWeatherForLocation(
        _selectedLocation,
        forceRefresh: forceRefresh,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load weather: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Updates selected district location and refreshes weather data
  void selectLocation(NepalLocation location) {
    if (_selectedLocation.district != location.district) {
      _selectedLocation = location;
      loadWeather(forceRefresh: true);
    }
  }

  /// Pull-to-refresh handler
  Future<void> refreshWeather() async {
    await loadWeather(forceRefresh: true);
  }
}
