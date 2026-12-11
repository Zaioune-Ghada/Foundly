import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../../../core/config/app_links.dart";
import "../../../core/db/local_db.dart";
import "../../../core/services/analytics_service.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/location_service.dart";
import "../../../core/services/push_service.dart";
import "../../notifications/services/notification_service.dart";
import "../models/chat.dart";
import "../models/message.dart";

class ChatService extends ChangeNotifier {
  ChatService._() {
    _init();
  }

  static final ChatService instance = ChatService._();

  /// XP a registered finder earns when the owner confirms a return.
  static const int rewardXp = 10;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<Chat> _chats = [];
  final Map<String, List<Message>> _messages = {};
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _msgSubs = {};
  final Set<String> _marking = {};

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatSub;

  bool loading = true;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _db.collection("chats");

  // ------------------------------------------------------------ listeners

  void _init() {
    FirebaseBootstrap.ensure().then((_) {
      _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        _chatSub?.cancel();
        for (final s in _msgSubs.values) {
          s.cancel();
        }
        _msgSubs.clear();
        _messages.clear();
        _marking.clear();
        _chats.clear();

        if (user == null) {
          loading = false;
          notifyListeners();
          return;
        }
        loading = true;
        notifyListeners();
        _listenUserChats(user.uid);
      });
    });
  }

  void _listenUserChats(String myUid) {
    unawaited(_hydrateChats(myUid));
    _chatSub = _chatsRef
        .where("participantIds", arrayContains: myUid)
        .snapshots()
        .listen(
          (snap) {
            unawaited(
              LocalDb.instance.replaceAll(LocalStores.chatsFor(myUid), {
                for (final doc in snap.docs) doc.id: doc.data(),
              }),
            );
            final loaded = snap.docs.map((doc) {
              final chat = Chat.fromDoc(doc, myUid);
              chat.messages = List<Message>.from(_messages[doc.id] ?? const []);
              return chat;
            }).toList();
            _chats
              ..clear()
              ..addAll(loaded);
            loading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint("chats stream error: $e");
            loading = false;
            notifyListeners();
            unawaited(_hydrateChats(myUid));
          },
        );
  }

  Future<void> _hydrateChats(String myUid) async {
    if (_chats.isNotEmpty) return;
    final cached = await LocalDb.instance.readAll(LocalStores.chatsFor(myUid));
    if (cached.isEmpty || _chats.isNotEmpty) return;
    _chats
      ..clear()
      ..addAll(
        cached.map((doc) {
          final chat = Chat.fromMap(doc.id, doc.data, myUid);
          chat.messages = List<Message>.from(_messages[doc.id] ?? const []);
          return chat;
        }),
      );
    loading = false;
    notifyListeners();
  }

  List<Chat> get chats {
    final result = List<Chat>.from(_chats);
    result.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
    return result;
  }

  Chat? getChatById(String id) {
    for (final chat in _chats) {
      if (chat.id == id) return chat;
    }
    return null;
  }

  int get totalUnread => _chats.fold(0, (acc, chat) => acc + chat.unreadCount);

  /// Streams one chat's messages. Called by ChatScreen.initState.
  void openChat(String chatId) {
    if (_msgSubs.containsKey(chatId)) return;
    final me = uid ?? "";
    unawaited(_hydrateMessages(chatId, me));
    _msgSubs[chatId] = _chatsRef
        .doc(chatId)
        .collection("messages")
        .orderBy("timestamp")
        .snapshots()
        .listen((snap) {
          unawaited(
            LocalDb.instance.replaceAll(LocalStores.messages(chatId), {
              for (final m in snap.docs) m.id: m.data(),
            }),
          );
          final msgs = snap.docs.map((m) {
            final md = m.data();
            final ts = md["timestamp"];
            return Message(
              id: m.id,
              text: (md["text"] ?? "") as String,
              timestamp: ts is Timestamp ? ts.toDate() : DateTime.now(),
              isMine: (md["senderId"] ?? "") == me,
              isSystem: (md["type"] ?? "text") == "system",
              photoPath: (md["photoPath"] ?? "") as String,
            );
          }).toList();
          _messages[chatId] = msgs;
          getChatById(chatId)?.messages = msgs;
          notifyListeners();
        }, onError: (Object e) => debugPrint("messages stream error: $e"));
  }

  Future<void> _hydrateMessages(String chatId, String me) async {
    final cached = await LocalDb.instance.readAll(
      LocalStores.messages(chatId),
    );
    if (cached.isEmpty || _messages.containsKey(chatId)) return;
    final msgs = cached.map((m) {
      final md = m.data;
      final ts = md["timestamp"];
      return Message(
        id: m.id,
        text: (md["text"] ?? "") as String,
        timestamp: ts is DateTime ? ts : DateTime.now(),
        isMine: (md["senderId"] ?? "") == me,
        isSystem: (md["type"] ?? "text") == "system",
        photoPath: (md["photoPath"] ?? "") as String,
      );
    }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    _messages[chatId] = msgs;
    getChatById(chatId)?.messages = msgs;
    notifyListeners();
  }

  /// Called from ChatScreen.dispose (does not notify).
  void closeChat(String chatId) {
    _msgSubs.remove(chatId)?.cancel();
    _messages.remove(chatId);
    _marking.remove(chatId);
  }

  Future<void> markAsRead(String chatId) async {
    final me = uid;
    final chat = getChatById(chatId);
    if (me == null || chat == null || chat.unreadCount == 0) return;
    if (_marking.contains(chatId)) return;
    _marking.add(chatId);
    try {
      await _chatsRef.doc(chatId).update({
        "unread.$me": 0,
        if (chat.ownerId.isEmpty) "unreadCount": 0,
      });
      _marking.remove(chatId);
    } catch (e) {
      // Stays in _marking so we do not retry in a loop; cleared on reopen.
      debugPrint("markAsRead error: $e");
    }
  }

  // ------------------------------------------------------------ sign-in

  /// Finders scan the QR without an account: sign them in anonymously.
  Future<User> ensureSignedIn() async {
    await FirebaseBootstrap.ensure();
    final auth = FirebaseAuth.instance;
    final current = auth.currentUser;
    if (current != null) return current;
    final cred = await auth.signInAnonymously();
    return cred.user!;
  }

  // ------------------------------------------------------------ create chat

  /// Called when someone taps "I've seen it" on a community post. Opens (or
  /// reuses) a private chat between the viewer and the post author.
  Future<String> createChatFromPost({
    required String postId,
    required String ownerId,
    required String itemName,
    required String firstMessage,
  }) async {
    if (ownerId.isEmpty) {
      throw Exception("This post has no author.");
    }
    final user = await ensureSignedIn();
    final me = user.uid;
    if (me == ownerId) {
      throw Exception("This is your own post.");
    }

    final text = firstMessage.trim().isEmpty
        ? "Hello! I've seen your post about $itemName and I think I can help."
        : firstMessage.trim();

    final mine = await _chatsRef
        .where("participantIds", arrayContains: me)
        .get();
    for (final d in mine.docs) {
      final data = d.data();
      if (data["postId"] == postId &&
          data["finderId"] == me &&
          data["status"] != "returned") {
        final batch = _db.batch();
        final notification = _queueMessage(batch, d.id, me, ownerId, text);
        await batch.commit();
        if (notification != null) {
          unawaited(
            PushService.instance.notify(
              recipientUid: ownerId,
              notificationId: notification.id,
            ),
          );
        }
        return d.id;
      }
    }

    final chatRef = _chatsRef.doc();
    final batch = _db.batch();

    batch.set(chatRef, {
      "participantIds": [ownerId, me],
      "ownerId": ownerId,
      "finderId": me,
      "finderAnonymous": user.isAnonymous,
      "tagId": "",
      "postId": postId,
      "itemName": itemName,
      "locationText": "",
      "scannedAt": FieldValue.serverTimestamp(),
      "lastMessage": text,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "unread": {ownerId: 1, me: 0},
      "status": "open",
      "contactShared": <String, bool>{},
    });

    batch.set(chatRef.collection("messages").doc(), {
      "senderId": me,
      "text": text,
      "type": "text",
      "timestamp": FieldValue.serverTimestamp(),
    });

    final notification = NotificationService.newDoc(ownerId);
    batch.set(
      notification,
      NotificationService.payload(
        type: "message",
        title: "Someone saw your post — $itemName",
        body: text,
        chatId: chatRef.id,
      ),
    );

    await batch.commit();
    unawaited(
      PushService.instance.notify(
        recipientUid: ownerId,
        notificationId: notification.id,
      ),
    );
    return chatRef.id;
  }

  /// Called by the finder flow. Reuses an unfinished chat for the same tag.
  Future<String> createChatFromFoundReport({
    required String tagId,
    required String itemName,
    required String ownerId,
    required String firstMessage,
    String locationText = "",
    double? latitude,
    double? longitude,
  }) async {
    if (ownerId.isEmpty) {
      throw Exception("This tag has no owner yet.");
    }
    final user = await ensureSignedIn();
    final me = user.uid;
    if (me == ownerId) {
      throw Exception(
        "This is your own tag. Use a second account to act as the finder.",
      );
    }

    final text = firstMessage.trim().isEmpty
        ? "Hello! I found $itemName and I would like to help return it."
        : firstMessage.trim();
    final place = locationText.trim();

    final mine = await _chatsRef
        .where("participantIds", arrayContains: me)
        .get();
    for (final d in mine.docs) {
      final data = d.data();
      if (data["tagId"] == tagId &&
          data["finderId"] == me &&
          data["status"] != "returned") {
        final batch = _db.batch();
        final notification = _queueMessage(batch, d.id, me, ownerId, text);
        await batch.commit();
        if (notification != null) {
          unawaited(
            PushService.instance.notify(
              recipientUid: ownerId,
              notificationId: notification.id,
            ),
          );
        }
        return d.id;
      }
    }

    final chatRef = _chatsRef.doc();
    final batch = _db.batch();

    batch.set(chatRef, {
      "participantIds": [ownerId, me],
      "ownerId": ownerId,
      "finderId": me,
      "finderAnonymous": user.isAnonymous,
      "tagId": tagId,
      "itemName": itemName,
      "locationText": place,
      if (latitude != null && longitude != null)
        "locationPoint": GeoPoint(latitude, longitude),
      "scannedAt": FieldValue.serverTimestamp(),
      "lastMessage": text,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "unread": {ownerId: 1, me: 0},
      "status": "open",
      "contactShared": <String, bool>{},
    });

    batch.set(chatRef.collection("messages").doc(), {
      "senderId": me,
      "text": text,
      "type": "text",
      "timestamp": FieldValue.serverTimestamp(),
    });

    final scanNotification = NotificationService.newDoc(ownerId);
    batch.set(
      scanNotification,
      NotificationService.payload(
        type: "scan",
        title: 'Tag scanned — $itemName',
        body: place.isEmpty
            ? "A finder contacted you."
            : "$place · shared by the finder",
        chatId: chatRef.id,
        place: place,
      ),
    );

    final messageNotification = NotificationService.newDoc(ownerId);
    batch.set(
      messageNotification,
      NotificationService.payload(
        type: "message",
        title: "New message",
        body: text,
        chatId: chatRef.id,
      ),
    );

    await batch.commit();
    unawaited(
      PushService.instance.notify(
        recipientUid: ownerId,
        notificationId: messageNotification.id,
      ),
    );
    return chatRef.id;
  }

  // ------------------------------------------------------------ messages

  DocumentReference<Map<String, dynamic>>? _queueMessage(
    WriteBatch batch,
    String chatId,
    String me,
    String other,
    String text, {
    String type = "text",
    String photoPath = "",
    String? preview,
  }) {
    final summary = preview ?? text;
    batch.set(_chatsRef.doc(chatId).collection("messages").doc(), {
      "senderId": me,
      "text": text,
      "type": type,
      if (photoPath.isNotEmpty) "photoPath": photoPath,
      "timestamp": FieldValue.serverTimestamp(),
    });
    batch.update(_chatsRef.doc(chatId), {
      "lastMessage": summary,
      "lastMessageTime": FieldValue.serverTimestamp(),
      if (other.isNotEmpty) "unread.$other": FieldValue.increment(1),
    });
    if (other.isEmpty) return null;

    final notification = NotificationService.newDoc(other);
    batch.set(
      notification,
      NotificationService.payload(
        type: "message",
        title: "New message",
        body: summary,
        chatId: chatId,
      ),
    );
    return notification;
  }

  Future<void> sendMessage(String chatId, String text) async {
    final clean = text.trim();
    final me = uid;
    final chat = await _chatOrFetch(chatId);
    if (me == null || chat == null || clean.isEmpty) return;
    if (chat.returned) throw Exception("This conversation is closed.");

    final batch = _db.batch();
    final notification = _queueMessage(batch, chatId, me, chat.otherUid, clean);
    await batch.commit();
    AnalyticsService.instance.log("message_sent");
    if (notification != null) {
      unawaited(
        PushService.instance.notify(
          recipientUid: chat.otherUid,
          notificationId: notification.id,
        ),
      );
    }
  }

  Future<void> sendImage(
    String chatId,
    String photoPath, {
    String caption = "",
  }) async {
    final clean = caption.trim();
    final me = uid;
    final chat = await _chatOrFetch(chatId);
    if (me == null || chat == null || photoPath.isEmpty) return;
    if (chat.returned) throw Exception("This conversation is closed.");

    final preview = clean.isEmpty ? "Photo" : clean;
    final batch = _db.batch();
    final notification = _queueMessage(
      batch,
      chatId,
      me,
      chat.otherUid,
      clean,
      type: "image",
      photoPath: photoPath,
      preview: preview,
    );
    await batch.commit();
    AnalyticsService.instance.log("chat_photo_sent");
    if (notification != null) {
      unawaited(
        PushService.instance.notify(
          recipientUid: chat.otherUid,
          notificationId: notification.id,
        ),
      );
    }
  }

  Future<Chat?> _chatOrFetch(String chatId) async {
    final cached = getChatById(chatId);
    if (cached != null) return cached;
    final doc = await _chatsRef.doc(chatId).get();
    if (!doc.exists) return null;
    return Chat.fromDoc(doc, uid ?? "");
  }

  void _queueSystem(WriteBatch batch, String chatId, String text) {
    batch.set(_chatsRef.doc(chatId).collection("messages").doc(), {
      "senderId": "system",
      "text": text,
      "type": "system",
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  // ------------------------------------------------------------ return flow

  /// FINDER taps "Mark as returned": creates a pending reward (registered
  /// finders only) and asks the owner to confirm.
  Future<void> requestReturn(String chatId) async {
    final me = uid;
    final chat = getChatById(chatId);
    if (me == null || chat == null) return;
    if (chat.role != "Finder" || chat.status != "open") return;

    const text =
        "The finder marked the item as returned. Waiting for the owner to confirm.";
    final batch = _db.batch();

    if (!chat.finderAnonymous) {
      batch.set(_db.collection("rewards").doc(chatId), {
        "chatId": chatId,
        "finderId": me,
        "ownerId": chat.ownerId,
        "itemName": chat.itemName,
        "amount": rewardXp,
        "status": "pending",
        "createdAt": FieldValue.serverTimestamp(),
      });
    }

    batch.update(_chatsRef.doc(chatId), {
      "status": "return_requested",
      "lastMessage": text,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "unread.${chat.ownerId}": FieldValue.increment(1),
    });

    _queueSystem(batch, chatId, text);

    final notification = NotificationService.newDoc(chat.ownerId);
    batch.set(
      notification,
      NotificationService.payload(
        type: "return_request",
        title: "Return awaiting confirmation",
        body:
            'The finder says "${chat.itemName}" was returned. Tap to confirm.',
        chatId: chatId,
      ),
    );

    await batch.commit();
    unawaited(
      PushService.instance.notify(
        recipientUid: chat.ownerId,
        notificationId: notification.id,
      ),
    );
  }

  /// OWNER confirms: closes the chat, confirms the reward and gives the
  /// finder XP, all in one transaction. Cannot run twice.
  Future<void> confirmReturn(String chatId) async {
    final me = uid;
    if (me == null) throw Exception("You must be signed in.");

    final chatRef = _chatsRef.doc(chatId);
    final rewardRef = _db.collection("rewards").doc(chatId);

    DocumentReference<Map<String, dynamic>>? notificationRef;
    String? notificationRecipient;

    await _db.runTransaction((tx) async {
      final chatSnap = await tx.get(chatRef);
      final chat = chatSnap.data();
      if (!chatSnap.exists || chat == null) {
        throw Exception("Conversation not found.");
      }
      if (chat["ownerId"] != me) {
        throw Exception("Only the owner can confirm the return.");
      }
      if (chat["status"] != "return_requested") {
        throw Exception("This return was already confirmed or not requested.");
      }

      final anonymous = chat["finderAnonymous"] == true;
      final finderId = chat["finderId"] as String;
      final item = (chat["itemName"] ?? "item") as String;

      var amount = 0;
      if (!anonymous) {
        final rewardSnap = await tx.get(rewardRef);
        final reward = rewardSnap.data();
        if (!rewardSnap.exists ||
            reward == null ||
            reward["status"] != "pending") {
          throw Exception("This reward was already confirmed.");
        }
        amount = (reward["amount"] as num?)?.toInt() ?? rewardXp;
      }

      final text = anonymous
          ? "Return confirmed ✅ Install Foundly on iOS via ${AppLinks.ios} or Android via ${AppLinks.apk}, or via ${AppLinks.download}"
          : "Return confirmed ✅ The finder earned $amount XP. Thank you!";

      tx.update(chatRef, {
        "status": "returned",
        "lastMessage": text,
        "lastMessageTime": FieldValue.serverTimestamp(),
        "unread.$finderId": FieldValue.increment(1),
      });

      if (!anonymous) {
        tx.update(rewardRef, {
          "status": "confirmed",
          "confirmedAt": FieldValue.serverTimestamp(),
        });
        tx.update(_db.collection("users").doc(finderId), {
          "xp": FieldValue.increment(amount),
          "lastRewardId": chatId,
        });
      }

      tx.set(chatRef.collection("messages").doc(), {
        "senderId": "system",
        "text": text,
        "type": "system",
        "timestamp": FieldValue.serverTimestamp(),
      });

      notificationRef = NotificationService.newDoc(finderId);
      notificationRecipient = finderId;
      tx.set(
        notificationRef!,
        NotificationService.payload(
          type: anonymous ? "message" : "xp",
          title: anonymous ? "Return confirmed" : "+$amount XP earned",
          body: anonymous
              ? 'The owner confirmed the return of "$item". Install Foundly to earn XP next time.'
              : 'The owner confirmed your return of "$item". Open Foundly to see your XP.',
          chatId: chatId,
          link: anonymous ? AppLinks.download : AppLinks.ios,
        ),
      );
    });

    AnalyticsService.instance.log("return_confirmed");
    final recipient = notificationRecipient;
    final notification = notificationRef;
    if (recipient != null && notification != null) {
      unawaited(
        PushService.instance.notify(
          recipientUid: recipient,
          notificationId: notification.id,
        ),
      );
    }
  }

  /// For the Finder reward screen: "N reward pending · awaiting owner".
  Stream<int> pendingRewardsCount() {
    final me = uid;
    if (me == null) return Stream.value(0);
    return _db
        .collection("rewards")
        .where("finderId", isEqualTo: me)
        .where("status", isEqualTo: "pending")
        .snapshots()
        .map((s) => s.docs.length);
  }

  // ------------------------------------------------------------ contact

  /// Attaches a consent-based GPS pin to the conversation. The pin stays
  /// inside the private chat and is never shown publicly.
  Future<void> shareLocation(String chatId, FoundlyLocation location) async {
    final me = uid;
    final chat = await _chatOrFetch(chatId);
    if (me == null || chat == null || chat.otherUid.isEmpty) return;
    if (chat.returned) throw Exception("This conversation is closed.");

    const text = "A location pin was shared in this conversation.";
    final batch = _db.batch();

    batch.update(_chatsRef.doc(chatId), {
      "locationPoint": GeoPoint(location.latitude, location.longitude),
      "locationText": location.label,
      "lastMessage": text,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "unread.${chat.otherUid}": FieldValue.increment(1),
    });

    _queueSystem(batch, chatId, text);

    final notification = NotificationService.newDoc(chat.otherUid);
    batch.set(
      notification,
      NotificationService.payload(
        type: "message",
        title: "Location shared",
        body: "A location pin was shared in your conversation about ${chat.itemName}.",
        chatId: chatId,
      ),
    );

    await batch.commit();
    unawaited(
      PushService.instance.notify(
        recipientUid: chat.otherUid,
        notificationId: notification.id,
      ),
    );
  }

  /// Phone goes to chats/{id}/private/{myUid}: only the OTHER participant
  /// can read it (see firestore.rules).
  Future<void> shareContact(String chatId, String phone) async {
    final me = uid;
    final chat = getChatById(chatId);
    if (me == null || chat == null || chat.otherUid.isEmpty) return;

    final who = chat.role == "Owner" ? "The owner" : "The finder";
    final text = "$who shared their contact details.";
    final batch = _db.batch();

    batch.set(_chatsRef.doc(chatId).collection("private").doc(me), {
      "phone": phone,
      "sharedAt": FieldValue.serverTimestamp(),
    });

    batch.update(_chatsRef.doc(chatId), {
      "contactShared.$me": true,
      "lastMessage": text,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "unread.${chat.otherUid}": FieldValue.increment(1),
    });

    _queueSystem(batch, chatId, text);

    final notification = NotificationService.newDoc(chat.otherUid);
    batch.set(
      notification,
      NotificationService.payload(
        type: "message",
        title: "Contact shared",
        body: text,
        chatId: chatId,
      ),
    );

    await batch.commit();
    unawaited(
      PushService.instance.notify(
        recipientUid: chat.otherUid,
        notificationId: notification.id,
      ),
    );
  }

  Future<String?> getOtherContact(Chat chat) async {
    if (chat.otherUid.isEmpty) return null;
    final doc = await _chatsRef
        .doc(chat.id)
        .collection("private")
        .doc(chat.otherUid)
        .get();
    if (!doc.exists) return null;
    return doc.data()?["phone"] as String?;
  }

  // ------------------------------------------------------------ report

  Future<void> reportChat(String chatId, String reason) async {
    final me = uid;
    if (me == null) return;
    await _db.collection("reports").add({
      "chatId": chatId,
      "reporterId": me,
      "reason": reason,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
