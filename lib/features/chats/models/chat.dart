import 'package:cloud_firestore/cloud_firestore.dart';

import 'message.dart';

/// Firestore: chats/{chatId}
/// participantIds, ownerId, finderId, finderAnonymous, tagId, itemName,
/// locationText, locationPoint, scannedAt, lastMessage, lastMessageTime,
/// unread{uid:n}, status (open | return_requested | returned),
/// contactShared{uid:bool}
class Chat {
  final String id;
  final String myUid;
  final String participantName; // chats list title
  final String headerName; // chat screen title
  final String itemName;
  final String role; // 'Owner' | 'Finder' (role of the CURRENT user)
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isUnread;
  final bool hasLocation;
  List<Message> messages;

  final String ownerId;
  final String finderId;
  final bool finderAnonymous;
  final String tagId;
  final String locationText;
  final double? latitude;
  final double? longitude;
  final DateTime? scannedAt;
  final String status;
  final Map<String, bool> contactShared;

  Chat({
    required this.id,
    required this.myUid,
    required this.participantName,
    required this.headerName,
    required this.itemName,
    required this.role,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.isUnread,
    required this.hasLocation,
    this.ownerId = '',
    this.finderId = '',
    this.finderAnonymous = false,
    this.tagId = '',
    this.locationText = '',
    this.latitude,
    this.longitude,
    this.scannedAt,
    this.status = 'open',
    this.contactShared = const {},
    List<Message>? messages,
  }) : messages = messages ?? <Message>[];

  factory Chat.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc, String myUid) {
    return Chat.fromMap(doc.id, doc.data() ?? <String, dynamic>{}, myUid);
  }

  factory Chat.fromMap(
    String id,
    Map<String, dynamic> d,
    String myUid,
  ) {
    final ownerId = (d['ownerId'] ?? '') as String;
    final finderId = (d['finderId'] ?? '') as String;
    final modern = ownerId.isNotEmpty; // false for old demo chats
    final itemName = (d['itemName'] ?? 'Item') as String;

    final String role = modern
        ? (ownerId == myUid ? 'Owner' : 'Finder')
        : ((d['role'] ?? 'Owner') as String);

    final String participantName = modern
        ? (role == 'Owner' ? 'Finder of "$itemName"' : 'Anonymous owner')
        : ((d['participantName'] ?? 'Foundly Member') as String);

    final String headerName = modern
        ? (role == 'Owner' ? 'Finder · anonymous' : 'Anonymous owner')
        : participantName;

    final unreadField = d['unread'];
    final int unread = unreadField is Map
        ? ((unreadField[myUid] as num?)?.toInt() ?? 0)
        : ((d['unreadCount'] as num?)?.toInt() ?? 0);

    final shared = <String, bool>{};
    final rawShared = d['contactShared'];
    if (rawShared is Map) {
      rawShared.forEach((k, v) => shared['$k'] = v == true);
    }

    final lastTs = d['lastMessageTime'];
    final scanTs = d['scannedAt'];
    final locationText = (d['locationText'] ?? '') as String;
    final point = d['locationPoint'];
    var latitude = (d['latitude'] as num?)?.toDouble();
    var longitude = (d['longitude'] as num?)?.toDouble();
    if (point is GeoPoint) {
      latitude = point.latitude;
      longitude = point.longitude;
    }

    return Chat(
      id: id,
      myUid: myUid,
      participantName: participantName,
      headerName: headerName,
      itemName: itemName,
      role: role,
      lastMessage: (d['lastMessage'] ?? '') as String,
      lastMessageTime: lastTs is Timestamp
          ? lastTs.toDate()
          : lastTs is DateTime
          ? lastTs
          : DateTime.now(),
      unreadCount: unread,
      isUnread: unread > 0,
      hasLocation: modern
          ? locationText.isNotEmpty ||
                (latitude != null && longitude != null)
          : ((d['hasLocation'] ?? false) as bool),
      ownerId: ownerId,
      finderId: finderId,
      finderAnonymous: d['finderAnonymous'] == true,
      tagId: (d['tagId'] ?? '') as String,
      locationText: locationText,
      latitude: latitude,
      longitude: longitude,
      scannedAt: scanTs is Timestamp
          ? scanTs.toDate()
          : scanTs is DateTime
          ? scanTs
          : null,
      status: (d['status'] ?? 'open') as String,
      contactShared: shared,
    );
  }

  String get otherUid => role == 'Owner' ? finderId : ownerId;
  bool get hasMapLocation => latitude != null && longitude != null;
  bool get returnRequested => status == 'return_requested';
  bool get returned => status == 'returned';
  bool get iSharedContact => contactShared[myUid] == true;
  bool get otherSharedContact =>
      otherUid.isNotEmpty && contactShared[otherUid] == true;
}