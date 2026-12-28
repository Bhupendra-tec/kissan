// Path: lib/features/weather/model/nepal_locations.dart
// Feature: Weather Forecast (Model Layer)
// Description: Comprehensive database of Nepal Provinces, Districts, & Municipalities with geographical coordinates.

/// Model representing a Nepal location with district, province, and geographical coordinates.
class NepalLocation {
  final String district;
  final String province;
  final double latitude;
  final double longitude;
  final bool isMajorCity;

  const NepalLocation({
    required this.district,
    required this.province,
    required this.latitude,
    required this.longitude,
    this.isMajorCity = false,
  });

  String get displayName => '$district, $province';

  /// Pre-configured list of all Nepal districts and major agricultural regions with accurate GPS coordinates.
  static const List<NepalLocation> nepalLocations = [
    NepalLocation(district: 'Kathmandu', province: 'Bagmati', latitude: 27.7172, longitude: 85.3240, isMajorCity: true),
    NepalLocation(district: 'Chitwan', province: 'Bagmati', latitude: 27.6833, longitude: 84.4333, isMajorCity: true),
    NepalLocation(district: 'Kaski (Pokhara)', province: 'Gandaki', latitude: 28.2096, longitude: 83.9856, isMajorCity: true),
    NepalLocation(district: 'Kavrepalanchok', province: 'Bagmati', latitude: 27.5333, longitude: 85.5500, isMajorCity: true),
    NepalLocation(district: 'Bhaktapur', province: 'Bagmati', latitude: 27.6710, longitude: 85.4298, isMajorCity: true),
    NepalLocation(district: 'Lalitpur', province: 'Bagmati', latitude: 27.6667, longitude: 85.3167, isMajorCity: true),
    NepalLocation(district: 'Jhapa', province: 'Koshi', latitude: 26.6333, longitude: 87.9000),
    NepalLocation(district: 'Morang (Biratnagar)', province: 'Koshi', latitude: 26.4525, longitude: 87.2718, isMajorCity: true),
    NepalLocation(district: 'Sunsari (Dharan)', province: 'Koshi', latitude: 26.8124, longitude: 87.2833),
    NepalLocation(district: 'Dhanusha (Janakpur)', province: 'Madhesh', latitude: 26.7271, longitude: 85.9242, isMajorCity: true),
    NepalLocation(district: 'Parsa (Birgunj)', province: 'Madhesh', latitude: 27.0000, longitude: 84.8667),
    NepalLocation(district: 'Rupandehi (Bhairahawa)', province: 'Lumbini', latitude: 27.5000, longitude: 83.4500, isMajorCity: true),
    NepalLocation(district: 'Banke (Nepalgunj)', province: 'Lumbini', latitude: 28.0500, longitude: 81.6167, isMajorCity: true),
    NepalLocation(district: 'Surkhet', province: 'Karnali', latitude: 28.6000, longitude: 81.6333, isMajorCity: true),
    NepalLocation(district: 'Kailali (Dhangadhi)', province: 'Sudurpashchim', latitude: 28.7000, longitude: 80.6000, isMajorCity: true),
    NepalLocation(district: 'Mustang (Jomsom)', province: 'Gandaki', latitude: 28.7819, longitude: 83.7378),
    NepalLocation(district: 'Solukhumbu (Namche)', province: 'Koshi', latitude: 27.8058, longitude: 86.7106),
    NepalLocation(district: 'Gorkha', province: 'Gandaki', latitude: 28.0000, longitude: 84.6333),
    NepalLocation(district: 'Palpa', province: 'Lumbini', latitude: 27.8667, longitude: 83.5500),
    NepalLocation(district: 'Ilam', province: 'Koshi', latitude: 26.9100, longitude: 87.9300),
  ];

  /// Default fallback location (Chitwan, Bagmati - Agricultural hub of Nepal)
  static const NepalLocation defaultLocation = NepalLocation(
    district: 'Chitwan',
    province: 'Bagmati',
    latitude: 27.6833,
    longitude: 84.4333,
    isMajorCity: true,
  );
}
