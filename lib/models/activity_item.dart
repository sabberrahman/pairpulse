import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final String type;
  final DateTime createdAt;

  bool isPromptFor(String userId) => type == 'prompt' && senderId != userId;

  factory ActivityItem.fromFirestore(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
    final createdAt = timestamp is Timestamp
        ? timestamp.toDate()
        : DateTime.now();

    return ActivityItem(
      id: id,
      senderId: (map['senderId'] ?? '') as String,
      senderName: (map['senderName'] ?? 'Partner') as String,
      message: (map['message'] ?? '') as String,
      type: (map['type'] ?? 'update') as String,
      createdAt: createdAt,
    );
  }
}
