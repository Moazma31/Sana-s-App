import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/notify_model.dart';

class NotifyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add notification
  Future<void> addNotify(NotifyModel notify) async {
    await _db.collection('notifications').add(
      notify.toMap(),
    );
  }

  // Get notifications of logged-in user
  Stream<List<NotifyModel>> getNotify(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final notifications = snapshot.docs.map((doc) {
        return NotifyModel.fromMap(doc.data(), doc.id);
      }).toList();

      notifications.sort((a, b) {
        final dateA = a.createdAt ?? DateTime(2000);
        final dateB = b.createdAt ?? DateTime(2000);
        return dateB.compareTo(dateA);
      });

      return notifications;
    });
  }

  // Mark as read
  Future<void> readNotify(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first');
    }

    final doc = await _db.collection('notifications').doc(id).get();

    if (!doc.exists || doc.data()?['userId'] != user.uid) {
      throw Exception('Notification not found');
    }

    await doc.reference.update({
      'isRead': true,
    });
  }

  // Delete notification
  Future<void> deleteNotify(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first');
    }

    final doc = await _db.collection('notifications').doc(id).get();

    if (!doc.exists || doc.data()?['userId'] != user.uid) {
      throw Exception('Notification not found');
    }

    await doc.reference.delete();
  }
}