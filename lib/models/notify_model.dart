import 'package:cloud_firestore/cloud_firestore.dart';

class NotifyModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  NotifyModel({
    this.id = '',
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': isRead,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory NotifyModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    final timestamp = map['createdAt'];

    return NotifyModel(
      id: documentId,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? '',
      isRead: map['isRead'] ?? false,
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
    );
  }
}