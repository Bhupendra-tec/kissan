import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../home/screens/main_navigation_screen.dart';

class AppUserModel {
  final String uid;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? profileImage;
  final UserRole? role;
  final String authProvider;
  final bool emailVerified;
  final bool isProfileComplete;
  final String accountStatus;
  final String kycStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;

  AppUserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.profileImage,
    this.role,
    required this.authProvider,
    required this.emailVerified,
    required this.isProfileComplete,
    required this.accountStatus,
    required this.kycStatus,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  factory AppUserModel.fromMap(Map<String, dynamic> map, String documentId) {
    UserRole? parsedRole;
    if (map['role'] != null) {
      try {
        parsedRole = UserRole.values.firstWhere((e) => e.name == map['role']);
      } catch (_) {}
    }

    return AppUserModel(
      uid: documentId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'],
      profileImage: map['profileImage'],
      role: parsedRole,
      authProvider: map['authProvider'] ?? 'email',
      emailVerified: map['emailVerified'] ?? false,
      isProfileComplete: map['isProfileComplete'] ?? false,
      accountStatus: map['accountStatus'] ?? 'active',
      kycStatus: map['kycStatus'] ?? 'not_submitted',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'role': role?.name,
      'authProvider': authProvider,
      'emailVerified': emailVerified,
      'isProfileComplete': isProfileComplete,
      'accountStatus': accountStatus,
      'kycStatus': kycStatus,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastLoginAt': lastLoginAt != null
          ? Timestamp.fromDate(lastLoginAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  AppUserModel copyWith({
    String? fullName,
    String? phoneNumber,
    String? profileImage,
    UserRole? role,
    bool? emailVerified,
    bool? isProfileComplete,
    String? accountStatus,
    String? kycStatus,
    DateTime? lastLoginAt,
  }) {
    return AppUserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
      authProvider: authProvider,
      emailVerified: emailVerified ?? this.emailVerified,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      accountStatus: accountStatus ?? this.accountStatus,
      kycStatus: kycStatus ?? this.kycStatus,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
