import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../shared/models/user_profile_model.dart';

class LogisticsProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String province;
  final String district;
  final String municipality;
  final String wardNumber;
  final String profileImage;

  // Logistics & Vehicle fields (empty if not provided)
  final String vehicleType;
  final String plateNumber;
  final String temperatureControl;
  final bool gpsActive;
  final String licenseExpiry;
  final String bluebookExpiry;
  final String insuranceExpiry;
  final List<Map<String, dynamic>> serviceRoutes;
  final List<Map<String, dynamic>> freightRates;
  final String baseCentre;
  final String operatingDays;
  final bool isNepaliLanguage;

  final num deliveriesCount;
  final num experienceYears;
  final DateTime? createdAt;

  const LogisticsProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.province,
    required this.district,
    required this.municipality,
    required this.wardNumber,
    required this.profileImage,
    required this.vehicleType,
    required this.plateNumber,
    required this.temperatureControl,
    required this.gpsActive,
    required this.licenseExpiry,
    required this.bluebookExpiry,
    required this.insuranceExpiry,
    required this.serviceRoutes,
    required this.freightRates,
    required this.baseCentre,
    required this.operatingDays,
    required this.isNepaliLanguage,
    required this.deliveriesCount,
    required this.experienceYears,
    this.createdAt,
  });

  factory LogisticsProfileModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    var rawRoutes = map['serviceRoutes'];
    List<Map<String, dynamic>> parsedRoutes = [];
    if (rawRoutes is List) {
      parsedRoutes = rawRoutes
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    var rawRates = map['freightRates'];
    List<Map<String, dynamic>> parsedRates = [];
    if (rawRates is List) {
      parsedRates = rawRates
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    return LogisticsProfileModel(
      uid: documentId,
      fullName: map['fullName'] ?? map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phoneNumber'] ?? map['phone'] ?? '',
      address: map['address'] ?? '',
      province: map['province'] ?? '',
      district: map['district'] ?? '',
      municipality: map['municipality'] ?? '',
      wardNumber: map['wardNumber'] ?? '',
      profileImage: readProfileImageUrl(map),
      vehicleType: map['vehicleType'] ?? '',
      plateNumber: map['plateNumber'] ?? '',
      temperatureControl: map['temperatureControl'] ?? '',
      gpsActive: map['gpsActive'] ?? true,
      licenseExpiry: map['licenseExpiry'] ?? '',
      bluebookExpiry: map['bluebookExpiry'] ?? '',
      insuranceExpiry: map['insuranceExpiry'] ?? '',
      serviceRoutes: parsedRoutes,
      freightRates: parsedRates,
      baseCentre: map['baseCentre'] ?? map['address'] ?? '',
      operatingDays: map['operatingDays'] ?? '',
      isNepaliLanguage: map['isNepaliLanguage'] ?? true,
      deliveriesCount: map['deliveriesCount'] ?? 0,
      experienceYears: map['experienceYears'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phone,
      'address': address,
      'province': province,
      'district': district,
      'municipality': municipality,
      'wardNumber': wardNumber,
      'profileImage': profileImage,
      'vehicleType': vehicleType,
      'plateNumber': plateNumber,
      'temperatureControl': temperatureControl,
      'gpsActive': gpsActive,
      'licenseExpiry': licenseExpiry,
      'bluebookExpiry': bluebookExpiry,
      'insuranceExpiry': insuranceExpiry,
      'serviceRoutes': serviceRoutes,
      'freightRates': freightRates,
      'baseCentre': baseCentre,
      'operatingDays': operatingDays,
      'isNepaliLanguage': isNepaliLanguage,
      'deliveriesCount': deliveriesCount,
      'experienceYears': experienceYears,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  LogisticsProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? province,
    String? district,
    String? municipality,
    String? wardNumber,
    String? profileImage,
    String? vehicleType,
    String? plateNumber,
    String? temperatureControl,
    bool? gpsActive,
    String? licenseExpiry,
    String? bluebookExpiry,
    String? insuranceExpiry,
    List<Map<String, dynamic>>? serviceRoutes,
    List<Map<String, dynamic>>? freightRates,
    String? baseCentre,
    String? operatingDays,
    bool? isNepaliLanguage,
    num? deliveriesCount,
    num? experienceYears,
  }) {
    return LogisticsProfileModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      province: province ?? this.province,
      district: district ?? this.district,
      municipality: municipality ?? this.municipality,
      wardNumber: wardNumber ?? this.wardNumber,
      profileImage: profileImage ?? this.profileImage,
      vehicleType: vehicleType ?? this.vehicleType,
      plateNumber: plateNumber ?? this.plateNumber,
      temperatureControl: temperatureControl ?? this.temperatureControl,
      gpsActive: gpsActive ?? this.gpsActive,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      bluebookExpiry: bluebookExpiry ?? this.bluebookExpiry,
      insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
      serviceRoutes: serviceRoutes ?? this.serviceRoutes,
      freightRates: freightRates ?? this.freightRates,
      baseCentre: baseCentre ?? this.baseCentre,
      operatingDays: operatingDays ?? this.operatingDays,
      isNepaliLanguage: isNepaliLanguage ?? this.isNepaliLanguage,
      deliveriesCount: deliveriesCount ?? this.deliveriesCount,
      experienceYears: experienceYears ?? this.experienceYears,
      createdAt: createdAt,
    );
  }
}
