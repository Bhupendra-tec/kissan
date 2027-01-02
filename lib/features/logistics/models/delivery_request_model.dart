import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryRequestModel {
  final String id;
  final String requesterUid;
  final String farmerName;
  final String title;
  final double quantity;
  final String unit;
  final String? meta;
  final String? tag;
  final String pickupLocation;
  final String destinationLocation;
  final double? pickupLat;
  final double? pickupLng;
  final double? destLat;
  final double? destLng;
  final double distanceKm;
  final String? distanceText;
  final double offerPrice;
  final String priceLabel;
  final String? pickupDate;
  final String? instructions;
  final String status; // 'pending', 'broadcasting', 'receiving_offers', 'negotiating', 'assigned', 'in_transit', 'delivered', 'completed', 'cancelled'
  final int offersCount;
  final String? transporterUid;
  final String? transporterName;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const DeliveryRequestModel({
    required this.id,
    required this.requesterUid,
    this.farmerName = 'Farmer',
    required this.title,
    this.quantity = 1.0,
    this.unit = 'tonne',
    this.meta,
    this.tag,
    required this.pickupLocation,
    required this.destinationLocation,
    this.pickupLat,
    this.pickupLng,
    this.destLat,
    this.destLng,
    this.distanceKm = 0.0,
    this.distanceText,
    required this.offerPrice,
    this.priceLabel = 'Guaranteed Pay',
    this.pickupDate,
    this.instructions,
    this.status = 'pending',
    this.offersCount = 0,
    this.transporterUid,
    this.transporterName,
    this.createdAt,
    this.completedAt,
  });

  factory DeliveryRequestModel.fromMap(Map<String, dynamic> map, String docId) {
    final dist = (map['distanceKm'] as num?)?.toDouble() ?? (map['distance'] as num?)?.toDouble() ?? 0.0;
    return DeliveryRequestModel(
      id: docId,
      requesterUid: map['requesterUid'] ?? map['uid'] ?? map['farmerUid'] ?? '',
      farmerName: map['farmerName'] ?? map['userName'] ?? map['name'] ?? 'Farmer',
      title: map['title'] ?? map['commodity'] ?? map['productName'] ?? 'Freight Load',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: map['unit'] ?? map['quantityUnit'] ?? 'tonne',
      meta: map['meta'] ?? map['subtitle'] ?? map['description'],
      tag: map['tag'] ?? map['category'],
      pickupLocation: map['pickupLocation'] ?? map['from'] ?? map['pickup'] ?? 'Pickup Location',
      destinationLocation: map['destinationLocation'] ?? map['to'] ?? map['destination'] ?? 'Delivery Destination',
      pickupLat: (map['pickupLat'] as num?)?.toDouble(),
      pickupLng: (map['pickupLng'] as num?)?.toDouble(),
      destLat: (map['destLat'] as num?)?.toDouble(),
      destLng: (map['destLng'] as num?)?.toDouble(),
      distanceKm: dist,
      distanceText: map['distanceText'] ?? (dist > 0 ? 'Distance: ${dist.toStringAsFixed(0)} km' : null),
      offerPrice: (map['offerPrice'] as num?)?.toDouble() ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      priceLabel: map['priceLabel'] ?? 'Guaranteed Pay',
      pickupDate: map['pickupDate'] ?? map['date'],
      instructions: map['instructions'] ?? map['requirements'],
      status: map['status'] ?? 'pending',
      offersCount: (map['offersCount'] as num?)?.toInt() ?? 0,
      transporterUid: map['transporterUid'] ?? map['driverUid'],
      transporterName: map['transporterName'] ?? map['driverName'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requesterUid': requesterUid,
      'farmerUid': requesterUid,
      'uid': requesterUid,
      'farmerName': farmerName,
      'title': title,
      'quantity': quantity,
      'unit': unit,
      'meta': meta,
      'tag': tag,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'destLat': destLat,
      'destLng': destLng,
      'distanceKm': distanceKm,
      'distanceText': distanceText,
      'offerPrice': offerPrice,
      'priceLabel': priceLabel,
      'pickupDate': pickupDate,
      'instructions': instructions,
      'status': status,
      'offersCount': offersCount,
      'transporterUid': transporterUid,
      'transporterName': transporterName,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }
}
