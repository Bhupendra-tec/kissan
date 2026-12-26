// Path: lib/features/market/models/produce_model.dart
//
// Static catalogue data for the Kisan Marketplace.
// Produce photographs live in `assets/fvl_images/`
// (fruits/, vegetables/ and leaves/).

/// Top-level produce categories shown in the horizontal category bar.
enum ProduceCategory {
  all('All'),
  fruits('Fruits'),
  vegetables('Vegetables'),
  leafyGreens('Leafy Greens');

  const ProduceCategory(this.label);

  final String label;
}

/// A single produce listing shown in the marketplace.
class ProduceItem {
  const ProduceItem({
    required this.name,
    required this.imagePath,
    required this.price,
    required this.unit,
    required this.location,
    required this.seller,
    required this.availableQty,
    required this.category,
    this.featured = false,
    this.organic = false,
  });

  final String name;
  final String imagePath;

  /// Price per [unit] in NPR.
  final num price;
  final String unit;

  final String location;
  final String seller;
  final String availableQty;
  final ProduceCategory category;

  /// Whether this item appears in "Today's Featured Harvest".
  final bool featured;

  /// Whether the produce is marked organic.
  final bool organic;

  String get priceLabel => 'Rs. ${price.toStringAsFixed(0)}';
}

/// The full marketplace catalogue.
class ProduceCatalogue {
  const ProduceCatalogue._();

  static const String _fruits = 'assets/fvl_images/fruits';
  static const String _veg = 'assets/fvl_images/vegetables';
  static const String _leaves = 'assets/fvl_images/leaves';

  static const List<ProduceItem> items = [
    // ------------------------------------------------------------
    // FRUITS
    // ------------------------------------------------------------
    ProduceItem(
      name: 'Apples',
      imagePath: '$_fruits/apples.jpg',
      price: 250,
      unit: 'kg',
      location: 'Mustang, Gandaki',
      seller: 'Sunrise Orchards',
      availableQty: '80 kg available',
      category: ProduceCategory.fruits,
      organic: true,
    ),
    ProduceItem(
      name: 'Bananas',
      imagePath: '$_fruits/bananas.jpg',
      price: 120,
      unit: 'kg',
      location: 'Chitwan, Bagmati',
      seller: 'Green Valley Farm',
      availableQty: '150 kg available',
      category: ProduceCategory.fruits,
    ),
    ProduceItem(
      name: 'Grapes',
      imagePath: '$_fruits/grapes.jpg',
      price: 200,
      unit: 'kg',
      location: 'Kavre, Bagmati',
      seller: 'Green Valley Farm',
      availableQty: '90 kg available',
      category: ProduceCategory.fruits,
      featured: true,
    ),
    ProduceItem(
      name: 'Mangoes',
      imagePath: '$_fruits/mangoes.png',
      price: 180,
      unit: 'kg',
      location: 'Jhapa, Koshi',
      seller: 'Sunrise Orchards',
      availableQty: '100 kg available',
      category: ProduceCategory.fruits,
      featured: true,
    ),
    ProduceItem(
      name: 'Oranges',
      imagePath: '$_fruits/oranges.png',
      price: 140,
      unit: 'kg',
      location: 'Gorkha, Gandaki',
      seller: 'Sunrise Orchards',
      availableQty: '110 kg available',
      category: ProduceCategory.fruits,
      organic: true,
    ),
    ProduceItem(
      name: 'Pineapples',
      imagePath: '$_fruits/pineapples.png',
      price: 90,
      unit: 'piece',
      location: 'Jhapa, Koshi',
      seller: 'Green Valley Farm',
      availableQty: '70 pieces available',
      category: ProduceCategory.fruits,
    ),
    ProduceItem(
      name: 'Strawberries',
      imagePath: '$_fruits/strawberries.png',
      price: 400,
      unit: 'kg',
      location: 'Nuwakot, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '40 kg available',
      category: ProduceCategory.fruits,
      featured: true,
      organic: true,
    ),
    ProduceItem(
      name: 'Watermelons',
      imagePath: '$_fruits/watermelons.png',
      price: 60,
      unit: 'kg',
      location: 'Bardiya, Lumbini',
      seller: 'Green Valley Farm',
      availableQty: '300 kg available',
      category: ProduceCategory.fruits,
    ),

    // ------------------------------------------------------------
    // VEGETABLES
    // ------------------------------------------------------------
    ProduceItem(
      name: 'Beans',
      imagePath: '$_veg/beans.jpg',
      price: 110,
      unit: 'kg',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '85 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Broccoli',
      imagePath: '$_veg/broccoli.png',
      price: 120,
      unit: 'kg',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '60 kg available',
      category: ProduceCategory.vegetables,
      organic: true,
    ),
    ProduceItem(
      name: 'Cabbages',
      imagePath: '$_veg/cabbages.png',
      price: 45,
      unit: 'kg',
      location: 'Dhading, Bagmati',
      seller: 'Green Valley Farm',
      availableQty: '250 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Capsicum',
      imagePath: '$_veg/capsicum.png',
      price: 130,
      unit: 'kg',
      location: 'Chitwan, Bagmati',
      seller: 'Sunrise Orchards',
      availableQty: '70 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Carrots',
      imagePath: '$_veg/carrots.png',
      price: 80,
      unit: 'kg',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '140 kg available',
      category: ProduceCategory.vegetables,
      organic: true,
    ),
    ProduceItem(
      name: 'Cauliflower',
      imagePath: '$_veg/cauliflower.png',
      price: 70,
      unit: 'kg',
      location: 'Syangja, Gandaki',
      seller: 'Green Valley Farm',
      availableQty: '120 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Cucumber',
      imagePath: '$_veg/cucumber.jpg',
      price: 50,
      unit: 'kg',
      location: 'Bardiya, Lumbini',
      seller: 'Green Valley Farm',
      availableQty: '200 kg available',
      category: ProduceCategory.vegetables,
      organic: true,
    ),
    ProduceItem(
      name: 'EggPlant',
      imagePath: '$_veg/eggplant.png',
      price: 75,
      unit: 'kg',
      location: 'Chitwan, Bagmati',
      seller: 'Sunrise Orchards',
      availableQty: '95 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Onions',
      imagePath: '$_veg/onions.jpg',
      price: 60,
      unit: 'kg',
      location: 'Rupandehi, Lumbini',
      seller: 'Green Valley Farm',
      availableQty: '400 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Potatoes',
      imagePath: '$_veg/potatoes.png',
      price: 55,
      unit: 'kg',
      location: 'Nuwakot, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '500 kg available',
      category: ProduceCategory.vegetables,
    ),
    ProduceItem(
      name: 'Tomatoes',
      imagePath: '$_veg/tomatoes.png',
      price: 90,
      unit: 'kg',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '180 kg available',
      category: ProduceCategory.vegetables,
      featured: true,
    ),

    // ------------------------------------------------------------
    // LEAFY GREENS
    // ------------------------------------------------------------
    ProduceItem(
      name: 'Basil',
      imagePath: '$_leaves/basil.jpg',
      price: 35,
      unit: 'bundle',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '90 bundles available',
      category: ProduceCategory.leafyGreens,
      organic: true,
    ),
    ProduceItem(
      name: 'Coriander',
      imagePath: '$_leaves/coriander.png',
      price: 30,
      unit: 'bundle',
      location: 'Bardiya, Lumbini',
      seller: 'Sunrise Orchards',
      availableQty: '200 bundles available',
      category: ProduceCategory.leafyGreens,
    ),
    ProduceItem(
      name: 'Methi',
      imagePath: '$_leaves/methi.png',
      price: 30,
      unit: 'bundle',
      location: 'Dhading, Bagmati',
      seller: 'Green Valley Farm',
      availableQty: '120 bundles available',
      category: ProduceCategory.leafyGreens,
    ),
    ProduceItem(
      name: 'Mint',
      imagePath: '$_leaves/mint.png',
      price: 25,
      unit: 'bundle',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '180 bundles available',
      category: ProduceCategory.leafyGreens,
    ),
    ProduceItem(
      name: 'Red Amarnath',
      imagePath: '$_leaves/red_amarnath.png',
      price: 35,
      unit: 'bundle',
      location: 'Chitwan, Bagmati',
      seller: 'Sunrise Orchards',
      availableQty: '100 bundles available',
      category: ProduceCategory.leafyGreens,
    ),
    ProduceItem(
      name: 'Spinach',
      imagePath: '$_leaves/spinach.jpg',
      price: 40,
      unit: 'bundle',
      location: 'Kavre, Bagmati',
      seller: 'Thapa Krishi Farm',
      availableQty: '150 bundles available',
      category: ProduceCategory.leafyGreens,
      featured: true,
      organic: true,
    ),
  ];

  /// Items shown in "Today's Featured Harvest".
  static List<ProduceItem> get featured =>
      items.where((item) => item.featured).toList();

  /// Items filtered by [category] (All returns everything).
  static List<ProduceItem> byCategory(ProduceCategory category) {
    if (category == ProduceCategory.all) return items;
    return items.where((item) => item.category == category).toList();
  }
}
