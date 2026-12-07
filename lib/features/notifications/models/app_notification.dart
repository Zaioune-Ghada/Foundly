import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String type; // scan | message | xp | order | return_request
  final String title;
  final String body;
  final String chatId;
  final String place;
  final DateTime createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.chatId,
    required this.place,
    required this.createdAt,
    required this.read,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['createdAt'];
    return AppNotification(
      id: doc.id,
      type: (d['type'] ?? 'message') as String,
      title: (d['title'] ?? '') as String,
      body: (d['body'] ?? '') as String,
      chatId: (d['chatId'] ?? '') as String,
      place: (d['place'] ?? '') as String,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      read: d['read'] == true,
    );
  }
}