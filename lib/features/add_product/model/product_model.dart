import 'package:cloud_firestore/cloud_firestore.dart';

/// Product Model for agricultural produce and farm supplies.
class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String unit;
  final String availableQty;
  final String location;
  final String sellerName;
  final String sellerUid;
  final String description;
  final bool isOrganic;
  final String? imagePath;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    required this.availableQty,
    required this.location,
    required this.sellerName,
    required this.sellerUid,
    required this.description,
    this.isOrganic = false,
    this.imagePath,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'unit': unit,
      'availableQty': availableQty,
      'location': location,
      'sellerName': sellerName,
      'sellerUid': sellerUid,
      'description': description,
      'isOrganic': isOrganic,
      'imagePath': imagePath,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Vegetables',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] ?? 'kg',
      availableQty: map['availableQty'] ?? '',
      location: map['location'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerUid: map['sellerUid'] ?? '',
      description: map['description'] ?? '',
      isOrganic: map['isOrganic'] ?? false,
      imagePath: map['imagePath'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    String? unit,
    String? availableQty,
    String? location,
    String? sellerName,
    String? sellerUid,
    String? description,
    bool? isOrganic,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      availableQty: availableQty ?? this.availableQty,
      location: location ?? this.location,
      sellerName: sellerName ?? this.sellerName,
      sellerUid: sellerUid ?? this.sellerUid,
      description: description ?? this.description,
      isOrganic: isOrganic ?? this.isOrganic,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
