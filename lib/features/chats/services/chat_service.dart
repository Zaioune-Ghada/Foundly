import 'package:flutter/foundation.dart';

import '../models/chat.dart';
import '../models/message.dart';

class ChatService extends ChangeNotifier {
  ChatService._();

  static final ChatService instance = ChatService._();

  final List<Chat> _chats = [
    Chat(
      id: 'chat_1',
      participantName: 'Finder of "My phone"',
      itemName: 'My phone',
      role: 'Owner',
      lastMessage: "I'm near the tram station.",
      lastMessageTime: DateTime.now().subtract(
        const Duration(minutes: 2),
      ),
      unreadCount: 2,
      isUnread: true,
      hasLocation: true,
      messages: [
        Message(
          id: 'm1',
          text: 'I found a blue phone near the Bab Ezzouar tram stop.',
          timestamp: DateTime.now().subtract(
            const Duration(minutes: 15),
          ),
          isMine: false,
        ),
        Message(
          id: 'm2',
          text: 'Thank you! Can we meet at the tram station?',
          timestamp: DateTime.now().subtract(
            const Duration(minutes: 10),
          ),
          isMine: true,
        ),
        Message(
          id: 'm3',
          text: "I'm near the tram station.",
          timestamp: DateTime.now().subtract(
            const Duration(minutes: 2),
          ),
          isMine: false,
        ),
      ],
    ),

    Chat(
      id: 'chat_2',
      participantName: 'Anonymous owner',
      itemName: 'Keys',
      role: 'Finder',
      lastMessage: 'Thank you again!',
      lastMessageTime: DateTime.now().subtract(
        const Duration(hours: 2),
      ),
      unreadCount: 0,
      isUnread: false,
      hasLocation: false,
      messages: [
        Message(
          id: 'm4',
          text: 'I found a set of keys near the library.',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 3),
          ),
          isMine: true,
        ),
        Message(
          id: 'm5',
          text: 'Thank you again!',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 2),
          ),
          isMine: false,
        ),
      ],
    ),

    Chat(
      id: 'chat_3',
      participantName: 'Finder of "Keys"',
      itemName: 'Keys',
      role: 'Owner',
      lastMessage: 'I can meet tomorrow.',
      lastMessageTime: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      unreadCount: 0,
      isUnread: false,
      hasLocation: false,
      messages: [
        Message(
          id: 'm6',
          text: 'I found your keys.',
          timestamp: DateTime.now().subtract(
            const Duration(days: 1, hours: 2),
          ),
          isMine: false,
        ),
        Message(
          id: 'm7',
          text: 'I can meet tomorrow.',
          timestamp: DateTime.now().subtract(
            const Duration(days: 1),
          ),
          isMine: true,
        ),
      ],
    ),

    Chat(
      id: 'chat_4',
      participantName: 'Anonymous member',
      itemName: 'Black backpack',
      role: 'Finder',
      lastMessage: 'Is it still available at...',
      lastMessageTime: DateTime.now().subtract(
        const Duration(days: 2),
      ),
      unreadCount: 0,
      isUnread: false,
      hasLocation: false,
      messages: [
        Message(
          id: 'm8',
          text: 'I found a black backpack.',
          timestamp: DateTime.now().subtract(
            const Duration(days: 2, hours: 1),
          ),
          isMine: true,
        ),
        Message(
          id: 'm9',
          text: 'Is it still available at...',
          timestamp: DateTime.now().subtract(
            const Duration(days: 2),
          ),
          isMine: false,
        ),
      ],
    ),
  ];

  List<Chat> get chats {
    final result = List<Chat>.from(_chats);

    result.sort(
      (a, b) => b.lastMessageTime.compareTo(a.lastMessageTime),
    );

    return result;
  }

  Chat? getChatById(String id) {
    try {
      return _chats.firstWhere((chat) => chat.id == id);
    } catch (_) {
      return null;
    }
  }

  int get totalUnread {
    return _chats.fold(
      0,
      (total, chat) => total + chat.unreadCount,
    );
  }

  void markAsRead(String chatId) {
    final index = _chats.indexWhere(
      (chat) => chat.id == chatId,
    );

    if (index == -1) return;

    final chat = _chats[index];

    if (chat.unreadCount == 0) return;

    _chats[index] = Chat(
      id: chat.id,
      participantName: chat.participantName,
      itemName: chat.itemName,
      role: chat.role,
      lastMessage: chat.lastMessage,
      lastMessageTime: chat.lastMessageTime,
      unreadCount: 0,
      isUnread: false,
      hasLocation: chat.hasLocation,
      messages: chat.messages,
    );

    notifyListeners();
  }

  void sendMessage(String chatId, String text) {
    final index = _chats.indexWhere(
      (chat) => chat.id == chatId,
    );

    if (index == -1 || text.trim().isEmpty) return;

    final chat = _chats[index];

    final message = Message(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text.trim(),
      timestamp: DateTime.now(),
      isMine: true,
    );

    final updatedMessages = List<Message>.from(chat.messages)
      ..add(message);

    _chats[index] = Chat(
      id: chat.id,
      participantName: chat.participantName,
      itemName: chat.itemName,
      role: chat.role,
      lastMessage: message.text,
      lastMessageTime: message.timestamp,
      unreadCount: chat.unreadCount,
      isUnread: chat.isUnread,
      hasLocation: chat.hasLocation,
      messages: updatedMessages,
    );

    notifyListeners();
  }
}