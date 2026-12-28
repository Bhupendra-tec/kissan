// Path: lib/features/weather/services/location_service.dart
// Feature: Weather Forecast (Service Layer)
// Description: Device location service providing location permission handling and district coordinate matching.

import 'dart:math';
import '../model/nepal_locations.dart';

/// Location Service managing device GPS location & district lookup.
class LocationService {
  /// Finds the closest Nepal District location for given latitude/longitude coordinates.
  NepalLocation findClosestDistrict(double lat, double lng) {
    NepalLocation closest = NepalLocation.defaultLocation;
    double minDistance = double.maxFinite;

    for (final loc in NepalLocation.nepalLocations) {
      final distance = _calculateDistance(lat, lng, loc.latitude, loc.longitude);
      if (distance < minDistance) {
        minDistance = distance;
        closest = loc;
      }
    }

    return closest;
  }

  /// Calculates Euclidean distance between two GPS coordinates
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    final dLat = (lat2 - lat1) * (pi / 180.0);
    final dLon = (lon2 - lon1) * (pi / 180.0);
    return sqrt(dLat * dLat + dLon * dLon);
  }
}
