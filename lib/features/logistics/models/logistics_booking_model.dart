import 'package:cloud_firestore/cloud_firestore.dart';

class LogisticsBookingModel {
  final String id;
  final String requestId;
  final String offerId;
  final String farmerUid;
  final String farmerName;
  final String transporterUid;
  final String transporterName;
  final String commodity;
  final double quantity;
  final String unit;
  final String pickupLocation;
  final String destinationLocation;
  final double agreedPrice;
  final String status; // 'assigned', 'in_transit', 'delivered', 'completed'
  final DateTime? bookedAt;

  const LogisticsBookingModel({
    required this.id,
    required this.requestId,
    required this.offerId,
    required this.farmerUid,
    this.farmerName = 'Farmer',
    required this.transporterUid,
    this.transporterName = 'Logistics Partner',
    required this.commodity,
    required this.quantity,
    this.unit = 'tonne',
    required this.pickupLocation,
    required this.destinationLocation,
    required this.agreedPrice,
    this.status = 'assigned',
    this.bookedAt,
  });

  factory LogisticsBookingModel.fromMap(Map<String, dynamic> map, String docId) {
    return LogisticsBookingModel(
      id: docId,
      requestId: map['requestId'] ?? '',
      offerId: map['offerId'] ?? '',
      farmerUid: map['farmerUid'] ?? '',
      farmerName: map['farmerName'] ?? 'Farmer',
      transporterUid: map['transporterUid'] ?? map['driverUid'] ?? '',
      transporterName: map['transporterName'] ?? 'Logistics Partner',
      commodity: map['commodity'] ?? map['product'] ?? 'Freight Load',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: map['unit'] ?? 'tonne',
      pickupLocation: map['pickupLocation'] ?? 'Location A',
      destinationLocation: map['destinationLocation'] ?? 'Location B',
      agreedPrice: (map['agreedPrice'] as num?)?.toDouble() ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'assigned',
      bookedAt: (map['bookedAt'] as Timestamp?)?.toDate() ?? (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'offerId': offerId,
      'farmerUid': farmerUid,
      'farmerName': farmerName,
      'transporterUid': transporterUid,
      'transporterName': transporterName,
      'commodity': commodity,
      'quantity': quantity,
      'unit': unit,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'agreedPrice': agreedPrice,
      'status': status,
      'bookedAt': bookedAt != null
          ? Timestamp.fromDate(bookedAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
