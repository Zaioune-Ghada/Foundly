import 'message.dart';

class Chat {
  final String id;
  final String participantName;
  final String itemName;
  final String role;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isUnread;
  final bool hasLocation;
  final List<Message> messages;

  Chat({
    required this.id,
    required this.participantName,
    required this.itemName,
    required this.role,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.isUnread,
    required this.hasLocation,
    required this.messages,
  });
}