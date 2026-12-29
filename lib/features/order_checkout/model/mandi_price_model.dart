// Path: lib/features/order_checkout/model/mandi_price_model.dart
// Feature: Order Checkout & Price Recommendation (Model Layer)
// Description: Data model for official Nepal Government Kalimati & Regional Mandi daily wholesale commodity prices.

/// Model representing official daily wholesale prices from Kalimati Market & Nepal Regional Mandis.
class MandiPriceModel {
  final String commodityName;
  final String category;
  final String unit;
  final double minPrice;
  final double maxPrice;
  final double avgPrice;
  final String marketName;
  final String updatedDate;

  const MandiPriceModel({
    required this.commodityName,
    required this.category,
    required this.unit,
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.marketName,
    required this.updatedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'commodityName': commodityName,
      'category': category,
      'unit': unit,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'avgPrice': avgPrice,
      'marketName': marketName,
      'updatedDate': updatedDate,
    };
  }

  factory MandiPriceModel.fromMap(Map<String, dynamic> map) {
    return MandiPriceModel(
      commodityName: map['commodityName'] ?? '',
      category: map['category'] ?? 'Vegetables',
      unit: map['unit'] ?? 'kg',
      minPrice: (map['minPrice'] as num?)?.toDouble() ?? 0.0,
      maxPrice: (map['maxPrice'] as num?)?.toDouble() ?? 0.0,
      avgPrice: (map['avgPrice'] as num?)?.toDouble() ?? 0.0,
      marketName: map['marketName'] ?? 'Kalimati Wholesale',
      updatedDate: map['updatedDate'] ?? 'Today',
    );
  }

  /// Official pre-configured Kalimati & Regional Mandi daily rates database
  static final List<MandiPriceModel> kalimatiMandiPrices = [
    const MandiPriceModel(
      commodityName: 'Tomato (Local)',
      category: 'Vegetables',
      unit: 'kg',
      minPrice: 30.0,
      maxPrice: 40.0,
      avgPrice: 35.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Potato (Red)',
      category: 'Vegetables',
      unit: 'kg',
      minPrice: 45.0,
      maxPrice: 55.0,
      avgPrice: 50.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Onion (Dry)',
      category: 'Vegetables',
      unit: 'kg',
      minPrice: 65.0,
      maxPrice: 75.0,
      avgPrice: 70.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Paddy / Rice (IR-64)',
      category: 'Grains & Cereals',
      unit: 'kg',
      minPrice: 45.0,
      maxPrice: 52.0,
      avgPrice: 48.0,
      marketName: 'Chitwan Mandi',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Mustard Seed',
      category: 'Grains & Cereals',
      unit: 'kg',
      minPrice: 105.0,
      maxPrice: 115.0,
      avgPrice: 110.0,
      marketName: 'Bharatpur Mandi',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Apples (Mustang)',
      category: 'Fruits',
      unit: 'kg',
      minPrice: 220.0,
      maxPrice: 280.0,
      avgPrice: 250.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Cauliflower (Local)',
      category: 'Vegetables',
      unit: 'kg',
      minPrice: 35.0,
      maxPrice: 45.0,
      avgPrice: 40.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Cabbage',
      category: 'Vegetables',
      unit: 'kg',
      minPrice: 25.0,
      maxPrice: 35.0,
      avgPrice: 30.0,
      marketName: 'Kalimati Wholesale',
      updatedDate: 'Today',
    ),
    const MandiPriceModel(
      commodityName: 'Banana (Jhapali)',
      category: 'Fruits',
      unit: 'dozen',
      minPrice: 90.0,
      maxPrice: 120.0,
      avgPrice: 105.0,
      marketName: 'Birtamod Mandi',
      updatedDate: 'Today',
    ),
  ];
}
