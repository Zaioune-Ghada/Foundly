import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../../../core/services/client_info.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/location_service.dart";
import "../../../core/services/push_service.dart";
import "../../chats/services/chat_service.dart";
import "../../notifications/services/notification_service.dart";

/// One anonymous open of a tag's finder page.
/// Nothing personal is stored: only a random anonymous uid and basic device
/// metadata. The owner sees the history without ever seeing a finder identity.
class ItemScan {
  final String id;
  final String tagId;
  final DateTime? createdAt;
  final bool finderAnonymous;
  final String finderId;
  final bool hasLocation;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final String platform;
  final String browser;
  final String os;
  final String screen;
  final String language;
  final String timezone;

  const ItemScan({
    required this.id,
    required this.tagId,
    this.createdAt,
    this.finderAnonymous = true,
    this.finderId = "",
    this.hasLocation = false,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.platform = "",
    this.browser = "",
    this.os = "",
    this.screen = "",
    this.language = "",
    this.timezone = "",
  });

  factory ItemScan.fromMap(String id, Map<String, dynamic> data) {
    final ts = data["createdAt"];
    final point = data["locationPoint"];
    var lat = (data["latitude"] as num?)?.toDouble();
    var lng = (data["longitude"] as num?)?.toDouble();
    if (point is GeoPoint) {
      lat = point.latitude;
      lng = point.longitude;
    }
    return ItemScan(
      id: id,
      tagId: (data["tagId"] ?? "") as String,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      finderAnonymous: data["finderAnonymous"] != false,
      finderId: (data["finderId"] ?? "") as String,
      hasLocation: data["hasLocation"] == true || (lat != null && lng != null),
      latitude: lat,
      longitude: lng,
      accuracy: (data["accuracy"] as num?)?.toDouble(),
      platform: (data["platform"] ?? "") as String,
      browser: (data["browser"] ?? "") as String,
      os: (data["os"] ?? "") as String,
      screen: (data["screen"] ?? "") as String,
      language: (data["language"] ?? "") as String,
      timezone: (data["timezone"] ?? "") as String,
    );
  }
}

class ScanService {
  ScanService._();

  static final ScanService instance = ScanService._();

  /// At most one owner alert per tag in this window. Every scan is still
  /// recorded in the history.
  static const Duration _alertWindow = Duration(minutes: 20);

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _scansRef =>
      _db.collection("scans");

  /// Records a scan immediately when the finder page opens. Fire-and-forget:
  /// a failure must never block the finder from helping.
  Future<String?> recordScan({
    required String tagId,
    required String ownerId,
    required String itemName,
  }) async {
    if (tagId.isEmpty || ownerId.isEmpty) return null;
    try {
      await FirebaseBootstrap.ensure();
      final user = await ChatService.instance.ensureSignedIn();
      if (user.uid == ownerId) return null;

      final now = Timestamp.now();
      final scanRef = _scansRef.doc();
      final notifyOwner = await _shouldAlert(tagId);
      final info = collectClientInfo();
      final platform = info.device.isEmpty ? _platformLabel() : info.device;
      final language = PlatformDispatcher.instance.locale.toLanguageTag();
      final timezone = DateTime.now().timeZoneName;

      final batch = _db.batch();
      batch.set(scanRef, {
        "tagId": tagId,
        "ownerId": ownerId,
        "finderId": user.uid,
        "finderAnonymous": user.isAnonymous,
        "platform": platform,
        "browser": info.browser,
        "os": info.os,
        "screen": info.screen,
        "userAgent": info.userAgent,
        "language": language,
        "timezone": timezone,
        "hasLocation": false,
        "createdAt": now,
      });

      // Update the public "last scan" summary in the same commit.
      batch.update(_db.collection("tags").doc(tagId), {
        "lastScanAt": now,
        "updatedAt": now,
      });

      DocumentReference<Map<String, dynamic>>? notification;
      if (notifyOwner) {
        notification = NotificationService.newDoc(ownerId);
        batch.set(
          notification,
          NotificationService.payload(
            type: "scan",
            title: "Tag scanned — $itemName",
            body:
                "Someone opened your tag's finder page. Tap to see your scan history.",
            tagId: tagId,
          ),
        );
      }

      await batch.commit();

      if (notification != null) {
        unawaited(
          PushService.instance.notify(
            recipientUid: ownerId,
            notificationId: notification.id,
          ),
        );
      }
      return scanRef.id;
    } catch (error) {
      debugPrint("scan record error: $error");
      return null;
    }
  }

  /// Adds the consent-based location snapshot to an existing scan.
  ///
  /// The finder cannot read the scan document back (only the owner may), so
  /// the tag id is supplied by the caller instead of re-reading the document.
  Future<bool> attachLocation(
    String scanId,
    FoundlyLocation location, {
    required String tagId,
  }) async {
    if (scanId.isEmpty) return false;
    try {
      await FirebaseBootstrap.ensure();
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      final scanRef = _scansRef.doc(scanId);
      final now = Timestamp.now();
      final batch = _db.batch();
      batch.update(scanRef, {
        "hasLocation": true,
        "latitude": location.latitude,
        "longitude": location.longitude,
        "accuracy": location.accuracy,
        "locationPoint": GeoPoint(location.latitude, location.longitude),
        "place": location.label,
        "locationAt": now,
      });
      if (tagId.isNotEmpty) {
        batch.update(_db.collection("tags").doc(tagId), {
          // The tag document is publicly readable for the finder portal, so it
          // gets a neutral label. The exact pin stays in `scans` (owner-only).
          "lastScanPlace": "Location shared",
          "updatedAt": now,
        });
      }
      await batch.commit();
      return true;
    } catch (error) {
      debugPrint("scan location error: $error");
      return false;
    }
  }

  /// Owner-only stream. The query is constrained by `ownerId` so the security
  /// rule can prove that every returned document belongs to this owner.
  Stream<List<ItemScan>> streamForOwner(String tagId) {
    return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream.value(const <ItemScan>[]);
      return _scansRef
          .where("ownerId", isEqualTo: user.uid)
          .snapshots()
          .map((snap) {
            final scans = snap.docs
                .map((doc) => ItemScan.fromMap(doc.id, doc.data()))
                .where((scan) => scan.tagId == tagId)
                .toList()
              ..sort(
                (a, b) =>
                    (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                        .compareTo(
                          a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
                        ),
              );
            return scans;
          });
    });
  }

  Future<bool> _shouldAlert(String tagId) async {
    try {
      final snap = await _db.collection("tags").doc(tagId).get();
      final last = snap.data()?["lastScanAt"];
      final lastDate = last is Timestamp
          ? last.toDate()
          : last is DateTime
          ? last
          : null;
      if (lastDate == null) return true;
      return DateTime.now().difference(lastDate) >= _alertWindow;
    } catch (_) {
      // The scan itself is more important than the alert.
      return false;
    }
  }

  static String _platformLabel() {
    if (kIsWeb) return "Browser";
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return "Android";
      case TargetPlatform.iOS:
        return "iPhone";
      case TargetPlatform.macOS:
        return "Mac";
      case TargetPlatform.windows:
        return "Windows";
      case TargetPlatform.linux:
        return "Linux";
      case TargetPlatform.fuchsia:
        return "Fuchsia";
    }
  }
}
