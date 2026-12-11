import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/local_db.dart';
import '../models/app_notification.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ------------------------------------------------------------
  // Firestore references
  // ------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> _notificationsRef(String userId) {
    return _db.collection('users').doc(userId).collection('notifications');
  }

  // Creates a notification document for another user.
  // Used by ChatService inside Firestore batches and transactions.
  static DocumentReference<Map<String, dynamic>> newDoc(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc();
  }

  // Builds the notification data.
  // fromUid is required by the Firestore security rules.
  static Map<String, dynamic> payload({
    required String type,
    required String title,
    required String body,
    String chatId = '',
    String place = '',
    String link = '',
    String tagId = '',
  }) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) {
      throw StateError(
        'A signed-in user is required to create a notification.',
      );
    }

    return {
      'fromUid': currentUid,
      'type': type,
      'title': title,
      'body': body,
      'chatId': chatId,
      'place': place,
      'link': link,
      'tagId': tagId,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // ------------------------------------------------------------
  // Create notifications
  // ------------------------------------------------------------

  Future<String?> push(
    String userId, {
    required String type,
    required String title,
    required String body,
    String chatId = '',
    String place = '',
    String link = '',
    String tagId = '',
  }) async {
    final currentUid = _auth.currentUser?.uid;

    if (currentUid == null) {
      return null;
    }

    final doc = await _notificationsRef(userId).add({
      'fromUid': currentUid,
      'type': type,
      'title': title,
      'body': body,
      'chatId': chatId,
      'place': place,
      'link': link,
      'tagId': tagId,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  // ------------------------------------------------------------
  // Listen to notifications
  // ------------------------------------------------------------

  Stream<List<AppNotification>> stream() async* {
    await for (final user in _auth.authStateChanges()) {
      if (user == null) {
        yield <AppNotification>[];
        continue;
      }

      final store = LocalStores.notificationsFor(user.uid);

      // Offline first: show what we already have on this device, then let the
      // Firestore stream replace it as soon as a connection is available.
      final cached = await LocalDb.instance.readAll(store);
      if (cached.isNotEmpty) {
        final items = cached
            .map((doc) => AppNotification.fromMap(doc.id, doc.data))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        yield items;
      }

      try {
        await for (final snapshot
            in _notificationsRef(user.uid)
                .orderBy('createdAt', descending: true)
                .snapshots()) {
          unawaited(
            LocalDb.instance.replaceAll(store, {
              for (final doc in snapshot.docs) doc.id: doc.data(),
            }),
          );
          yield snapshot.docs
              .map((doc) => AppNotification.fromDoc(doc))
              .toList();
        }
      } catch (error) {
        // The cache (when present) is already on screen.
        debugPrint('notifications stream error: $error');
      }
    }
  }

  // ------------------------------------------------------------
  // Unread notification count
  // ------------------------------------------------------------

  Stream<int> unreadCount() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) {
        return Stream.value(0);
      }

      return _notificationsRef(user.uid)
          .where('read', isEqualTo: false)
          .snapshots()
          .map((snapshot) => snapshot.docs.length);
    });
  }

  // ------------------------------------------------------------
  // Mark one notification as read
  // ------------------------------------------------------------

  Future<void> markRead(String notificationId) async {
    final user = _auth.currentUser;

    if (user == null) return;

    await _notificationsRef(user.uid)
        .doc(notificationId)
        .update({'read': true});
  }

  // ------------------------------------------------------------
  // Mark all notifications as read
  // ------------------------------------------------------------

  Future<void> markAllRead() async {
    final user = _auth.currentUser;

    if (user == null) return;

    final snapshot = await _notificationsRef(user.uid)
        .where('read', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    // Firestore batches support a maximum of 500 writes.
    for (var i = 0; i < snapshot.docs.length; i += 500) {
      final batch = _db.batch();
      final end = (i + 500 < snapshot.docs.length)
          ? i + 500
          : snapshot.docs.length;

      for (final doc in snapshot.docs.sublist(i, end)) {
        batch.update(doc.reference, {'read': true});
      }

      await batch.commit();
    }
  }
}
