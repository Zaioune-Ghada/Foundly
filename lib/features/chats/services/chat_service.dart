import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../../../core/services/firebase_bootstrap.dart";
import "../models/chat.dart";
import "../models/message.dart";

class ChatService extends ChangeNotifier {
  ChatService._() {
    _init();
  }

  static final ChatService instance = ChatService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<Chat> _chats = [];
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatSub;

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _db.collection("chats");

  void _init() {
    FirebaseBootstrap.ensure().then((_) {
      _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        _chatSub?.cancel();
        if (user == null) {
          _chats.clear();
          notifyListeners();
          return;
        }
        _listenUserChats(user.uid);
      });
    });
  }

  void _listenUserChats(String uid) {
    _chatSub = _chatsRef
        .where("participantIds", arrayContains: uid)
        .snapshots()
        .listen((snap) async {
          final loaded = <Chat>[];
          for (final doc in snap.docs) {
            final d = doc.data();
            final msgSnap = await doc.reference
                .collection("messages")
                .orderBy("timestamp")
                .get();
            final msgs = msgSnap.docs.map((m) {
              final md = m.data();
              final ts = md["timestamp"];
              return Message(
                id: m.id,
                text: (md["text"] ?? "") as String,
                timestamp: ts is Timestamp ? ts.toDate() : DateTime.now(),
                isMine: (md["senderId"] ?? "") == uid,
              );
            }).toList();

            final lastTs = d["lastMessageTime"];
            final unread = (d["unreadCount"] as num?)?.toInt() ?? 0;
            loaded.add(
              Chat(
                id: doc.id,
                participantName:
                    (d["participantName"] ?? "Foundly Member") as String,
                itemName: (d["itemName"] ?? "Item") as String,
                role: (d["role"] ?? "Owner") as String,
                lastMessage: (d["lastMessage"] ?? "") as String,
                lastMessageTime: lastTs is Timestamp
                    ? lastTs.toDate()
                    : DateTime.now(),
                unreadCount: unread,
                isUnread: unread > 0,
                hasLocation: (d["hasLocation"] ?? false) as bool,
                messages: msgs,
              ),
            );
          }
          _chats
            ..clear()
            ..addAll(loaded);
          notifyListeners();
        });
  }

  List<Chat> get chats {
    final result = List<Chat>.from(_chats);
    result.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
    return result;
  }

  Chat? getChatById(String id) {
    try {
      return _chats.firstWhere((chat) => chat.id == id);
    } catch (_) {
      return null;
    }
  }

  int get totalUnread => _chats.fold(0, (acc, chat) => acc + chat.unreadCount);

  void markAsRead(String chatId) {
    final index = _chats.indexWhere((chat) => chat.id == chatId);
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

    unawaited(_chatsRef.doc(chatId).update({"unreadCount": 0}));
  }

  void sendMessage(String chatId, String text) {
    final clean = text.trim();
    final index = _chats.indexWhere((chat) => chat.id == chatId);
    if (index == -1 || clean.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser?.uid ?? "";
    final now = DateTime.now();
    final chat = _chats[index];

    final message = Message(
      id: now.microsecondsSinceEpoch.toString(),
      text: clean,
      timestamp: now,
      isMine: true,
    );

    final updatedMessages = List<Message>.from(chat.messages)..add(message);

    _chats[index] = Chat(
      id: chat.id,
      participantName: chat.participantName,
      itemName: chat.itemName,
      role: chat.role,
      lastMessage: clean,
      lastMessageTime: now,
      unreadCount: chat.unreadCount,
      isUnread: chat.isUnread,
      hasLocation: chat.hasLocation,
      messages: updatedMessages,
    );
    notifyListeners();

    unawaited(_persistMessage(chatId, uid, clean, now));
  }

  Future<void> _persistMessage(
    String chatId,
    String senderId,
    String text,
    DateTime now,
  ) async {
    await FirebaseBootstrap.ensure();
    final ts = Timestamp.fromDate(now);
    await _chatsRef.doc(chatId).collection("messages").add({
      "senderId": senderId,
      "text": text,
      "timestamp": ts,
    });
    await _chatsRef.doc(chatId).update({
      "lastMessage": text,
      "lastMessageTime": ts,
    });
  }
}
