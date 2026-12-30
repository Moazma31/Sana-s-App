import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Save or update donor profile
  Future<void> saveDonor({
    required String userId,
    required String name,
    required String email,
    required String phone,
    required String bloodGroup,
  }) async {
    await _firestore.collection('donors').doc(userId).set({
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Search donors by blood group
  Future<List<Map<String, dynamic>>> searchDonors(
      String bloodGroup,
      ) async {
    final snapshot = await _firestore
        .collection('donors')
        .where('bloodGroup', isEqualTo: bloodGroup)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // Get all donors
  Future<List<Map<String, dynamic>>> getAllDonors() async {
    final snapshot = await _firestore.collection('donors').get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // Real-time donor updates
  Stream<QuerySnapshot<Map<String, dynamic>>> getDonorsStream() {
    return _firestore.collection('donors').snapshots();
  }

  // Get a specific donor
  Future<Map<String, dynamic>?> getDonorById(String userId) async {
    final doc = await _firestore.collection('donors').doc(userId).get();

    if (!doc.exists) {
      return null;
    }

    return doc.data();
  }
}