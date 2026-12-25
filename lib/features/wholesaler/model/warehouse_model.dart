import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseModel {
  final String warehouseId;
  final String wholesalerId;
  final String name;
  final String address;
  final String province;
  final String district;
  final String municipality;
  final String ward;
  final double? latitude;
  final double? longitude;
  final double totalCapacityTonnes;
  final double occupiedCapacityTonnes;
  final String storageType; // 'General Storage', 'Cold Storage', etc.
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WarehouseModel({
    required this.warehouseId,
    required this.wholesalerId,
    required this.name,
    required this.address,
    required this.province,
    required this.district,
    required this.municipality,
    required this.ward,
    this.latitude,
    this.longitude,
    required this.totalCapacityTonnes,
    this.occupiedCapacityTonnes = 0.0,
    required this.storageType,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  double get availableCapacityTonnes => (totalCapacityTonnes - occupiedCapacityTonnes).clamp(0.0, totalCapacityTonnes);
  double get utilizationPercentage => totalCapacityTonnes > 0 ? (occupiedCapacityTonnes / totalCapacityTonnes * 100).clamp(0.0, 100.0) : 0.0;

  factory WarehouseModel.fromMap(Map<String, dynamic> map, String documentId) {
    return WarehouseModel(
      warehouseId: documentId,
      wholesalerId: map['wholesalerId'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      province: map['province'] ?? '',
      district: map['district'] ?? '',
      municipality: map['municipality'] ?? '',
      ward: map['ward'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      totalCapacityTonnes: (map['totalCapacityTonnes'] as num?)?.toDouble() ?? 0.0,
      occupiedCapacityTonnes: (map['occupiedCapacityTonnes'] as num?)?.toDouble() ?? 0.0,
      storageType: map['storageType'] ?? 'General Storage',
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wholesalerId': wholesalerId,
      'name': name,
      'address': address,
      'province': province,
      'district': district,
      'municipality': municipality,
      'ward': ward,
      'latitude': latitude,
      'longitude': longitude,
      'totalCapacityTonnes': totalCapacityTonnes,
      'occupiedCapacityTonnes': occupiedCapacityTonnes,
      'storageType': storageType,
      'isActive': isActive,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  WarehouseModel copyWith({
    String? name,
    String? address,
    String? province,
    String? district,
    String? municipality,
    String? ward,
    double? latitude,
    double? longitude,
    double? totalCapacityTonnes,
    double? occupiedCapacityTonnes,
    String? storageType,
    bool? isActive,
  }) {
    return WarehouseModel(
      warehouseId: warehouseId,
      wholesalerId: wholesalerId,
      name: name ?? this.name,
      address: address ?? this.address,
      province: province ?? this.province,
      district: district ?? this.district,
      municipality: municipality ?? this.municipality,
      ward: ward ?? this.ward,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      totalCapacityTonnes: totalCapacityTonnes ?? this.totalCapacityTonnes,
      occupiedCapacityTonnes: occupiedCapacityTonnes ?? this.occupiedCapacityTonnes,
      storageType: storageType ?? this.storageType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
