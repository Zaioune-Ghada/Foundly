import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String type; // scan | message | xp | order | return_request
  final String title;
  final String body;
  final String chatId;
  final String place;
  final String tagId;

  /// Optional link shown as a button in the tile, e.g. the download page the
  /// finder can open to claim XP after the owner confirms a return.
  final String link;
  final DateTime createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.chatId,
    required this.place,
    this.tagId = '',
    this.link = '',
    required this.createdAt,
    required this.read,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return AppNotification.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  factory AppNotification.fromMap(String id, Map<String, dynamic> d) {
    final ts = d['createdAt'];
    return AppNotification(
      id: id,
      type: (d['type'] ?? 'message') as String,
      title: (d['title'] ?? '') as String,
      body: (d['body'] ?? '') as String,
      chatId: (d['chatId'] ?? '') as String,
      place: (d['place'] ?? '') as String,
      tagId: (d['tagId'] ?? '') as String,
      link: (d['link'] ?? '') as String,
      createdAt: ts is Timestamp
          ? ts.toDate()
          : ts is DateTime
          ? ts
          : DateTime.now(),
      read: d['read'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'body': body,
      'chatId': chatId,
      'place': place,
      'tagId': tagId,
      'link': link,
      'createdAt': Timestamp.fromDate(createdAt),
      'read': read,
    };
  }
}
