import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryRequestModel {
  final String id;
  final String requesterUid;
  final String title;
  final String? meta;
  final String? tag;
  final String pickupLocation;
  final String destinationLocation;
  final double distanceKm;
  final String? distanceText;
  final double offerPrice;
  final String priceLabel;
  final String status; // 'pending', 'in_transit', 'delivered', 'completed'
  final String? transporterUid;
  final DateTime? createdAt;

  const DeliveryRequestModel({
    required this.id,
    required this.requesterUid,
    required this.title,
    this.meta,
    this.tag,
    required this.pickupLocation,
    required this.destinationLocation,
    this.distanceKm = 0.0,
    this.distanceText,
    required this.offerPrice,
    this.priceLabel = 'Guaranteed Pay',
    this.status = 'pending',
    this.transporterUid,
    this.createdAt,
  });

  factory DeliveryRequestModel.fromMap(Map<String, dynamic> map, String docId) {
    return DeliveryRequestModel(
      id: docId,
      requesterUid: map['requesterUid'] ?? map['uid'] ?? map['farmerUid'] ?? '',
      title: map['title'] ?? map['commodity'] ?? 'Freight Load',
      meta: map['meta'] ?? map['subtitle'] ?? map['description'],
      tag: map['tag'] ?? map['category'],
      pickupLocation: map['pickupLocation'] ?? map['from'] ?? map['pickup'] ?? 'Location A',
      destinationLocation: map['destinationLocation'] ?? map['to'] ?? map['destination'] ?? 'Location B',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? (map['distance'] as num?)?.toDouble() ?? 0.0,
      distanceText: map['distanceText'] ?? (map['distanceKm'] != null ? 'Distance: ${map['distanceKm']} km' : null),
      offerPrice: (map['offerPrice'] as num?)?.toDouble() ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      priceLabel: map['priceLabel'] ?? 'Guaranteed Pay',
      status: map['status'] ?? 'pending',
      transporterUid: map['transporterUid'] ?? map['driverUid'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requesterUid': requesterUid,
      'title': title,
      'meta': meta,
      'tag': tag,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'distanceKm': distanceKm,
      'distanceText': distanceText,
      'offerPrice': offerPrice,
      'priceLabel': priceLabel,
      'status': status,
      'transporterUid': transporterUid,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
