import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../shared/models/user_profile_model.dart';

class ExpertProfileModel {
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

  // Professional Credentials & Qualifications
  final String professionalTitle;
  final String licenseNumber;
  final String licenseYear;
  final String degree;
  final String university;
  final String institution;
  final String professionalRegistration;
  final String councilRegistrationNumber;
  final String recognitionInfo;

  // Scope of Practice / Specialization
  final List<String> specializations;

  // Consultation Fees
  final List<Map<String, dynamic>> consultationServices;

  // Clinic Address and Availability
  final String clinicName;
  final String clinicAddress;
  final String serviceCentre;
  final String operatingDays;
  final String teleconsultationHours;
  final String farmVisitSchedule;
  final String emergencyAvailability;
  final String appointmentAvailability;

  // Account Management and Settings
  final bool emergencyAlarmEnabled;
  final bool isNepaliLanguage;
  final String? digitalSignaturePath;
  final String? officialStampPath;

  final num consultationCount;
  final num experienceYears;
  final DateTime? createdAt;

  const ExpertProfileModel({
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
    required this.professionalTitle,
    required this.licenseNumber,
    required this.licenseYear,
    required this.degree,
    required this.university,
    required this.institution,
    required this.professionalRegistration,
    required this.councilRegistrationNumber,
    required this.recognitionInfo,
    required this.specializations,
    required this.consultationServices,
    required this.clinicName,
    required this.clinicAddress,
    required this.serviceCentre,
    required this.operatingDays,
    required this.teleconsultationHours,
    required this.farmVisitSchedule,
    required this.emergencyAvailability,
    required this.appointmentAvailability,
    required this.emergencyAlarmEnabled,
    required this.isNepaliLanguage,
    this.digitalSignaturePath,
    this.officialStampPath,
    required this.consultationCount,
    required this.experienceYears,
    this.createdAt,
  });

  factory ExpertProfileModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    var rawSpecs = map['specializations'];
    List<String> parsedSpecs = [];
    if (rawSpecs is List) {
      parsedSpecs = rawSpecs.map((e) => e.toString()).toList();
    } else if (map['specialty'] != null &&
        map['specialty'].toString().isNotEmpty) {
      parsedSpecs = [map['specialty'].toString()];
    }

    var rawServices = map['consultationServices'];
    List<Map<String, dynamic>> parsedServices = [];
    if (rawServices is List) {
      parsedServices = rawServices
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    return ExpertProfileModel(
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
      professionalTitle: map['professionalTitle'] ?? map['title'] ?? '',
      licenseNumber: map['licenseNumber'] ?? map['licenseNo'] ?? '',
      licenseYear: map['licenseYear'] ?? '',
      degree: map['degree'] ?? map['qualification'] ?? '',
      university: map['university'] ?? '',
      institution: map['institution'] ?? '',
      professionalRegistration: map['professionalRegistration'] ?? '',
      councilRegistrationNumber: map['councilRegistrationNumber'] ?? '',
      recognitionInfo: map['recognitionInfo'] ?? '',
      specializations: parsedSpecs,
      consultationServices: parsedServices,
      clinicName: map['clinicName'] ?? '',
      clinicAddress: map['clinicAddress'] ?? '',
      serviceCentre: map['serviceCentre'] ?? '',
      operatingDays: map['operatingDays'] ?? '',
      teleconsultationHours: map['teleconsultationHours'] ?? '',
      farmVisitSchedule: map['farmVisitSchedule'] ?? '',
      emergencyAvailability: map['emergencyAvailability'] ?? '',
      appointmentAvailability: map['appointmentAvailability'] ?? '',
      emergencyAlarmEnabled: map['emergencyAlarmEnabled'] ?? true,
      isNepaliLanguage: map['isNepaliLanguage'] ?? true,
      digitalSignaturePath: map['digitalSignaturePath'],
      officialStampPath: map['officialStampPath'],
      consultationCount: map['consultationCount'] ?? 0,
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
      'professionalTitle': professionalTitle,
      'licenseNumber': licenseNumber,
      'licenseYear': licenseYear,
      'degree': degree,
      'university': university,
      'institution': institution,
      'professionalRegistration': professionalRegistration,
      'councilRegistrationNumber': councilRegistrationNumber,
      'recognitionInfo': recognitionInfo,
      'specializations': specializations,
      'consultationServices': consultationServices,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'serviceCentre': serviceCentre,
      'operatingDays': operatingDays,
      'teleconsultationHours': teleconsultationHours,
      'farmVisitSchedule': farmVisitSchedule,
      'emergencyAvailability': emergencyAvailability,
      'appointmentAvailability': appointmentAvailability,
      'emergencyAlarmEnabled': emergencyAlarmEnabled,
      'isNepaliLanguage': isNepaliLanguage,
      'digitalSignaturePath': digitalSignaturePath,
      'officialStampPath': officialStampPath,
      'consultationCount': consultationCount,
      'experienceYears': experienceYears,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ExpertProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? province,
    String? district,
    String? municipality,
    String? wardNumber,
    String? profileImage,
    String? professionalTitle,
    String? licenseNumber,
    String? licenseYear,
    String? degree,
    String? university,
    String? institution,
    String? professionalRegistration,
    String? councilRegistrationNumber,
    String? recognitionInfo,
    List<String>? specializations,
    List<Map<String, dynamic>>? consultationServices,
    String? clinicName,
    String? clinicAddress,
    String? serviceCentre,
    String? operatingDays,
    String? teleconsultationHours,
    String? farmVisitSchedule,
    String? emergencyAvailability,
    String? appointmentAvailability,
    bool? emergencyAlarmEnabled,
    bool? isNepaliLanguage,
    String? digitalSignaturePath,
    String? officialStampPath,
    num? consultationCount,
    num? experienceYears,
  }) {
    return ExpertProfileModel(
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
      professionalTitle: professionalTitle ?? this.professionalTitle,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseYear: licenseYear ?? this.licenseYear,
      degree: degree ?? this.degree,
      university: university ?? this.university,
      institution: institution ?? this.institution,
      professionalRegistration:
          professionalRegistration ?? this.professionalRegistration,
      councilRegistrationNumber:
          councilRegistrationNumber ?? this.councilRegistrationNumber,
      recognitionInfo: recognitionInfo ?? this.recognitionInfo,
      specializations: specializations ?? this.specializations,
      consultationServices: consultationServices ?? this.consultationServices,
      clinicName: clinicName ?? this.clinicName,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      serviceCentre: serviceCentre ?? this.serviceCentre,
      operatingDays: operatingDays ?? this.operatingDays,
      teleconsultationHours:
          teleconsultationHours ?? this.teleconsultationHours,
      farmVisitSchedule: farmVisitSchedule ?? this.farmVisitSchedule,
      emergencyAvailability:
          emergencyAvailability ?? this.emergencyAvailability,
      appointmentAvailability:
          appointmentAvailability ?? this.appointmentAvailability,
      emergencyAlarmEnabled:
          emergencyAlarmEnabled ?? this.emergencyAlarmEnabled,
      isNepaliLanguage: isNepaliLanguage ?? this.isNepaliLanguage,
      digitalSignaturePath: digitalSignaturePath ?? this.digitalSignaturePath,
      officialStampPath: officialStampPath ?? this.officialStampPath,
      consultationCount: consultationCount ?? this.consultationCount,
      experienceYears: experienceYears ?? this.experienceYears,
      createdAt: createdAt,
    );
  }
}
