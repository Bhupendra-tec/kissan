import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../shared/models/user_profile_model.dart';

class FarmerProfileModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String address;
  final String province;
  final String district;
  final String municipality;
  final String wardNumber;
  final String profileImage;

  // Optional / Future KYC & Farm fields (empty if not available yet)
  final String farmName;
  final String totalLandArea;
  final String farmingExperience;
  final String primaryCrops;
  final String soilHealthCardStatus;

  final num cropsCount;
  final num followersCount;
  final num transactionsCount;
  final DateTime? createdAt;

  const FarmerProfileModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.address,
    required this.province,
    required this.district,
    required this.municipality,
    required this.wardNumber,
    required this.profileImage,
    required this.farmName,
    required this.totalLandArea,
    required this.farmingExperience,
    required this.primaryCrops,
    required this.soilHealthCardStatus,
    required this.cropsCount,
    required this.followersCount,
    required this.transactionsCount,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory FarmerProfileModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    String fName = map['firstName'] ?? '';
    String lName = map['lastName'] ?? '';

    if (fName.isEmpty && lName.isEmpty) {
      final full = map['fullName'] ?? map['name'] ?? '';
      final parts = full.toString().trim().split(' ');
      if (parts.isNotEmpty && parts.first.isNotEmpty) {
        fName = parts.first;
        if (parts.length > 1) {
          lName = parts.sublist(1).join(' ');
        }
      }
    }

    return FarmerProfileModel(
      uid: documentId,
      firstName: fName,
      lastName: lName,
      email: map['email'] ?? '',
      phone: map['phoneNumber'] ?? map['phone'] ?? '',
      address: map['address'] ?? '',
      province: map['province'] ?? '',
      district: map['district'] ?? '',
      municipality: map['municipality'] ?? '',
      wardNumber: map['wardNumber'] ?? '',
      profileImage: readProfileImageUrl(map),
      farmName: map['farmName'] ?? '',
      totalLandArea: map['totalLandArea'] ?? map['landArea'] ?? '',
      farmingExperience: map['farmingExperience'] ?? map['experience'] ?? '',
      primaryCrops: map['primaryCrops'] ?? map['crops'] ?? '',
      soilHealthCardStatus: map['soilHealthCardStatus'] ?? '',
      cropsCount: map['cropsCount'] ?? 12,
      followersCount: map['followersCount'] ?? 248,
      transactionsCount: map['transactionsCount'] ?? 36,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phone,
      'address': address,
      'province': province,
      'district': district,
      'municipality': municipality,
      'wardNumber': wardNumber,
      'profileImage': profileImage,
      'farmName': farmName,
      'totalLandArea': totalLandArea,
      'farmingExperience': farmingExperience,
      'primaryCrops': primaryCrops,
      'soilHealthCardStatus': soilHealthCardStatus,
      'cropsCount': cropsCount,
      'followersCount': followersCount,
      'transactionsCount': transactionsCount,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  FarmerProfileModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? province,
    String? district,
    String? municipality,
    String? wardNumber,
    String? profileImage,
    String? farmName,
    String? totalLandArea,
    String? farmingExperience,
    String? primaryCrops,
    String? soilHealthCardStatus,
    num? cropsCount,
    num? followersCount,
    num? transactionsCount,
  }) {
    return FarmerProfileModel(
      uid: uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      province: province ?? this.province,
      district: district ?? this.district,
      municipality: municipality ?? this.municipality,
      wardNumber: wardNumber ?? this.wardNumber,
      profileImage: profileImage ?? this.profileImage,
      farmName: farmName ?? this.farmName,
      totalLandArea: totalLandArea ?? this.totalLandArea,
      farmingExperience: farmingExperience ?? this.farmingExperience,
      primaryCrops: primaryCrops ?? this.primaryCrops,
      soilHealthCardStatus: soilHealthCardStatus ?? this.soilHealthCardStatus,
      cropsCount: cropsCount ?? this.cropsCount,
      followersCount: followersCount ?? this.followersCount,
      transactionsCount: transactionsCount ?? this.transactionsCount,
      createdAt: createdAt,
    );
  }
}
