import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/models/user_profile_model.dart';

class WholesalerProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String province;
  final String district;
  final String profileImage;
  final String profileImageUrl;

  // Optional / Future KYC fields (empty if not available yet)
  final String companyName;
  final String registrationNumber;
  final String panNumber;
  final String mandiLicense;

  final num annualIntake;
  final num totalDeals;
  final num trustScore;
  final DateTime? createdAt;

  const WholesalerProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.province,
    required this.district,
    required this.profileImage,
    this.profileImageUrl = '',
    required this.companyName,
    required this.registrationNumber,
    required this.panNumber,
    required this.mandiLicense,
    required this.annualIntake,
    required this.totalDeals,
    required this.trustScore,
    this.createdAt,
  });

  /// The Cloudinary URL saved for this user. Falls back to [profileImage]
  /// for documents created before the `profileImageUrl` field was used.
  String get effectiveProfileImageUrl =>
      profileImageUrl.isNotEmpty ? profileImageUrl : profileImage;

  factory WholesalerProfileModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final imageUrl = readProfileImageUrl(map);
    return WholesalerProfileModel(
      uid: documentId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phoneNumber'] ?? map['phone'] ?? '',
      address: map['address'] ?? '',
      province: map['province'] ?? '',
      district: map['district'] ?? '',
      profileImage: imageUrl,
      profileImageUrl: imageUrl,
      companyName: map['companyName'] ?? map['firmName'] ?? '',
      registrationNumber:
          map['registrationNumber'] ?? map['registrationNo'] ?? '',
      panNumber: map['panNumber'] ?? '',
      mandiLicense: map['mandiLicense'] ?? map['licenseNumber'] ?? '',
      annualIntake: map['annualIntake'] ?? 0,
      totalDeals: map['totalDeals'] ?? 0,
      trustScore: map['trustScore'] ?? 0,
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
       'profileImage': profileImage,
       'profileImageUrl': profileImageUrl.isNotEmpty ? profileImageUrl : profileImage,
      'companyName': companyName,
      'registrationNumber': registrationNumber,
      'panNumber': panNumber,
      'mandiLicense': mandiLicense,
      'annualIntake': annualIntake,
      'totalDeals': totalDeals,
      'trustScore': trustScore,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  WholesalerProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? province,
    String? district,
    String? profileImage,
    String? profileImageUrl,
    String? companyName,
    String? registrationNumber,
    String? panNumber,
    String? mandiLicense,
    num? annualIntake,
    num? totalDeals,
    num? trustScore,
  }) {
    return WholesalerProfileModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      province: province ?? this.province,
      district: district ?? this.district,
      profileImage: profileImage ?? this.profileImage,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      companyName: companyName ?? this.companyName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      panNumber: panNumber ?? this.panNumber,
      mandiLicense: mandiLicense ?? this.mandiLicense,
      annualIntake: annualIntake ?? this.annualIntake,
      totalDeals: totalDeals ?? this.totalDeals,
      trustScore: trustScore ?? this.trustScore,
      createdAt: createdAt,
    );
  }
}
