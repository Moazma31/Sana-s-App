import 'package:cloud_firestore/cloud_firestore.dart';

class ReqModel {
  final String id;
  final String userId;
  final String patient;
  final String bloodGroup;
  final String units;
  final String hospital;
  final String city;
  final String phone;
  final String urgency;
  final String details;
  final String status;
  final DateTime? createdAt;

  // TrustGuard fields
  final bool needsReview;
  final String reviewReason;
  final String reviewStatus;

  ReqModel({
    this.id = '',
    required this.userId,
    required this.patient,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.city,
    required this.phone,
    required this.urgency,
    required this.details,
    this.status = 'Pending',
    this.createdAt,
    this.needsReview = false,
    this.reviewReason = '',
    this.reviewStatus = 'None',
  });

  // Convert model into Firestore map
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'patient': patient,
      'bloodGroup': bloodGroup,
      'units': units,
      'hospital': hospital,
      'city': city,
      'phone': phone,
      'urgency': urgency,
      'details': details,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),

      // TrustGuard data
      'needsReview': needsReview,
      'reviewReason': reviewReason,
      'reviewStatus': reviewStatus,
    };
  }

  // Convert Firestore data into model
  factory ReqModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    final timestamp = map['createdAt'];

    return ReqModel(
      id: documentId,
      userId: map['userId'] ?? '',
      patient: map['patient'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      units: (map['units'] ?? '').toString(),
      hospital: map['hospital'] ?? '',
      city: map['city'] ?? '',
      phone: map['phone'] ?? '',
      urgency: map['urgency'] ?? '',
      details: map['details'] ?? '',
      status: map['status'] ?? 'Pending',

      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,

      needsReview: map['needsReview'] ?? false,
      reviewReason: map['reviewReason'] ?? '',
      reviewStatus: map['reviewStatus'] ?? 'None',
    );
  }
}