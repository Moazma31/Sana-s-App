
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/req_model.dart';
import '../models/notify_model.dart';
import 'notify_service.dart';

class ReqService {
final FirebaseFirestore _db = FirebaseFirestore.instance;
final NotifyService _notifyService = NotifyService();

// PHONE VALIDATION
bool _isValidPhone(String phone) {
final cleaned = phone.replaceAll(RegExp(r'[\s-]'), '');
return RegExp(r'^(\+92|92|0)?3[0-9]{9}$').hasMatch(cleaned);
}

// SUSPICIOUS REQUEST DETECTION
Future<List<String>> _detectSuspiciousRequest(
Map<String, dynamic> data,
String userId,
) async {
final reasons = <String>[];

final patient = (data['patient'] ?? '').toString().trim();
final hospital = (data['hospital'] ?? '').toString().trim();
final city = (data['city'] ?? '').toString().trim();
final phone = (data['phone'] ?? '').toString().trim();
final bloodGroup = (data['bloodGroup'] ?? '').toString().trim();

if (patient.isEmpty) reasons.add('Patient name missing');
if (hospital.isEmpty) reasons.add('Hospital name missing');
if (city.isEmpty) reasons.add('City missing');
if (bloodGroup.isEmpty) reasons.add('Blood group missing');

if (!_isValidPhone(phone)) {
reasons.add('Invalid phone number');
}

final units = num.tryParse((data['units'] ?? '').toString());

if (units == null || units <= 0 || units > 10) {
reasons.add('Unusual or invalid blood units');
}

final previous = await _db
    .collection('requests')
    .where('userId', isEqualTo: userId)
    .get();

final now = DateTime.now();
var recentRequests = 0;

for (final doc in previous.docs) {
final oldData = doc.data();

if (oldData['status'] == 'Cancelled') continue;

final createdAt = oldData['createdAt'];

if (createdAt is! Timestamp) continue;

final difference = now.difference(createdAt.toDate());

if (!difference.isNegative && difference.inMinutes <= 60) {
recentRequests++;
}

final oldPatient = (oldData['patient'] ?? '')
    .toString()
    .trim()
    .toLowerCase();

final oldHospital = (oldData['hospital'] ?? '')
    .toString()
    .trim()
    .toLowerCase();

final oldBlood = (oldData['bloodGroup'] ?? '')
    .toString()
    .trim()
    .toLowerCase();

final sameRequest =
oldPatient == patient.toLowerCase() &&
oldHospital == hospital.toLowerCase() &&
oldBlood == bloodGroup.toLowerCase();

if (sameRequest &&
!difference.isNegative &&
difference.inHours <= 24) {
reasons.add('Possible duplicate request');
break;
}
}

if (recentRequests >= 2) {
reasons.add('Multiple requests within one hour');
}

return reasons.toSet().toList();
}

// ADD REQUEST
Future<void> addReq(ReqModel req) async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
throw Exception('Please login first');
}

if (!user.emailVerified) {
throw Exception('Please verify your email first');
}

final requestData = req.toMap();
requestData['userId'] = user.uid;

final reasons = await _detectSuspiciousRequest(
requestData,
user.uid,
);

final needsReview = reasons.isNotEmpty;

debugPrint('SUSPICIOUS REASONS: $reasons');
debugPrint('NEEDS REVIEW: $needsReview');

requestData['needsReview'] = needsReview;
requestData['reviewReason'] = reasons.join(', ');
requestData['reviewStatus'] =
needsReview ? 'Pending' : 'Not Required';

requestData['status'] = 'Pending';
requestData['createdAt'] = FieldValue.serverTimestamp();
requestData['updatedAt'] = FieldValue.serverTimestamp();

final docRef = _db.collection('requests').doc();

await docRef.set(requestData);

final savedDoc = await docRef.get();

if (!savedDoc.exists) {
throw Exception('Request was not saved');
}

final savedData = savedDoc.data()!;

debugPrint('SAVED REVIEW DATA: $savedData');

if (!savedData.containsKey('needsReview') ||
!savedData.containsKey('reviewReason') ||
!savedData.containsKey('reviewStatus')) {
throw Exception('Review fields missing in Firestore');
}

await _notifyService.addNotify(
NotifyModel(
userId: user.uid,
title: 'Blood Request Submitted',
message: needsReview
? 'Your request was submitted and is pending admin review.'
    : 'Your blood request has been submitted successfully. Your request is now pending.',
type: 'request_submitted',
),
);
}

// MY REQUESTS
Stream<List<ReqModel>> myReq(String userId) {
return _db
    .collection('requests')
    .where('userId', isEqualTo: userId)
    .snapshots()
    .map((snapshot) {
return snapshot.docs.map((doc) {
return ReqModel.fromMap(doc.data(), doc.id);
}).toList();
});
}

// ALL REQUESTS
Stream<List<ReqModel>> allReq() {
return _db.collection('requests').snapshots().map((snapshot) {
return snapshot.docs.map((doc) {
return ReqModel.fromMap(doc.data(), doc.id);
}).toList();
});
}

// UPDATE STATUS
Future<void> updateStatus(String id, String status) async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
throw Exception('Please login first');
}

final token = await user.getIdTokenResult(true);

if (token.claims?['admin'] != true) {
throw Exception('Admin permission required');
}

final docRef = _db.collection('requests').doc(id);
final doc = await docRef.get();

if (!doc.exists) {
throw Exception('Request not found');
}

final data = doc.data()!;
final oldStatus = data['status'] ?? 'Pending';

if (oldStatus == status) return;

await docRef.update({
'status': status,
'updatedAt': FieldValue.serverTimestamp(),
});

final ownerId = data['userId'];

if (ownerId != null && ownerId.toString().isNotEmpty) {
await _notifyService.addNotify(
NotifyModel(
userId: ownerId,
title: 'Request Status Updated',
message:
'Your blood request status changed from $oldStatus to $status.',
type: 'request_status_updated',
),
);
}
}

// CANCEL REQUEST
Future<void> cancelReq(String id) async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
throw Exception('Please login first');
}

final docRef = _db.collection('requests').doc(id);
final doc = await docRef.get();

if (!doc.exists) {
throw Exception('Request not found');
}

final data = doc.data()!;

if (data['userId'] != user.uid) {
throw Exception('You cannot cancel this request');
}

if (data['status'] == 'Cancelled') {
throw Exception('Request is already cancelled');
}

await docRef.update({
'status': 'Cancelled',
'updatedAt': FieldValue.serverTimestamp(),
});

await _notifyService.addNotify(
NotifyModel(
userId: user.uid,
title: 'Request Cancelled',
message: 'Your blood request has been cancelled.',
type: 'cancellation',
),
);
}

// FLAG FOR REVIEW
Future<void> flagForReview(String id, String reason) async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
throw Exception('Please login first');
}

final docRef = _db.collection('requests').doc(id);
final doc = await docRef.get();

if (!doc.exists) {
throw Exception('Request not found');
}

final data = doc.data()!;
final token = await user.getIdTokenResult(true);

final isAdmin = token.claims?['admin'] == true;
final isOwner = data['userId'] == user.uid;

if (!isAdmin && !isOwner) {
throw Exception('You cannot flag this request');
}

await docRef.update({
'needsReview': true,
'reviewReason': reason,
'flaggedBy': user.uid,
'reviewStatus': 'Pending',
'updatedAt': FieldValue.serverTimestamp(),
});
}

// DONOR REMINDER
Future<void> sendDonorReminder({
required String donorId,
required String requestId,
required String bloodGroup,
required String hospital,
}) async {
await _notifyService.addNotify(
NotifyModel(
userId: donorId,
title: 'Blood Donation Reminder',
message:
'A $bloodGroup blood request is available at $hospital. Please contact the hospital and confirm your eligibility with qualified staff before donating.',
type: 'donor_reminder',
),
);
}

// DELETE REQUEST
Future<void> deleteReq(String id) async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) {
throw Exception('Please login first');
}

final doc = await _db.collection('requests').doc(id).get();

if (!doc.exists || doc.data()?['userId'] != user.uid) {
throw Exception('You cannot delete this request');
}

await _db.collection('requests').doc(id).delete();
}
}
