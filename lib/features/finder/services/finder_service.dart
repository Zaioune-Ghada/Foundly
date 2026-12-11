import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../../core/db/local_db.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../chats/services/chat_service.dart";
import "../models/found_report.dart";

class PublicFoundItem {
  final String tagId;
  final String name;
  final String description;
  final String imagePath;
  final String category;
  final String ownerDisplayName;
  final String ownerId;
  final bool allowLocation;

  const PublicFoundItem({
    required this.tagId,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.category,
    required this.ownerDisplayName,
    this.ownerId = "",
    this.allowLocation = true,
  });
}

class FinderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<PublicFoundItem?> getPublicItem(String tagId) async {
    final clean = tagId.trim().toUpperCase();
    if (clean.isEmpty) return null;

    try {
      await FirebaseBootstrap.ensure();
      var snap = await _db.collection("tags").doc(clean).get();
      var resolvedId = clean;
      if (!snap.exists && !clean.startsWith("TAG-")) {
        resolvedId = "TAG-$clean";
        snap = await _db.collection("tags").doc(resolvedId).get();
      }
      final data = snap.data();
      if (!snap.exists || data == null) {
        await LocalDb.instance.delete(LocalStores.tags, clean);
        await LocalDb.instance.delete(LocalStores.tags, resolvedId);
        return null;
      }

      unawaited(
        LocalDb.instance.put(LocalStores.tags, resolvedId, data),
      );

      final itemName = (data["itemName"] ?? "Foundly Item") as String;
      final showFirstName = (data["showFirstName"] ?? false) as bool;
      final ownerId = (data["ownerId"] ?? "") as String;

      var ownerLabel = "$itemName’s owner";
      if (showFirstName && ownerId.isNotEmpty) {
        // The finder portal is public. Anonymous auth is enough for the
        // `users/{uid}` read rule, and a failure must not hide the whole tag.
        try {
          await ChatService.instance.ensureSignedIn();
          final userSnap = await _db.collection("users").doc(ownerId).get();
          final fullName = (userSnap.data()?["name"] ?? "") as String;
          final first = fullName.trim().split(RegExp(r"\s+")).first;
          if (first.isNotEmpty) ownerLabel = first;
        } catch (_) {
          // Keep the generic label when anonymous auth or the read is blocked.
        }
      }

      return _itemFromMap(resolvedId, data, ownerLabel);
    } catch (error) {
      // Offline (or Firestore unavailable): use the last copy on this device.
      debugPrint("finder public item error: $error");
      final cached =
          await LocalDb.instance.readOne(LocalStores.tags, clean) ??
          await LocalDb.instance.readOne(LocalStores.tags, "TAG-$clean");
      if (cached == null) return null;
      final name = (cached.data["itemName"] ?? "Foundly Item") as String;
      return _itemFromMap(cached.id, cached.data, "$name’s owner");
    }
  }

  PublicFoundItem _itemFromMap(
    String id,
    Map<String, dynamic> data,
    String ownerLabel,
  ) {
    final itemName = (data["itemName"] ?? "Foundly Item") as String;
    final rawMsg = (data["messageToFinder"] ?? "") as String;
    return PublicFoundItem(
      tagId: id,
      name: itemName,
      description: rawMsg.isNotEmpty
          ? rawMsg
          : "Help $itemName get back safely. The owner’s details stay private.",
      imagePath: ((data["photoPath"] ?? data["photoUrl"] ?? "") as String)
          .trim(),
      category: (data["category"] ?? "Personal item") as String,
      ownerDisplayName: ownerLabel,
      ownerId: (data["ownerId"] ?? "") as String,
      allowLocation: (data["allowLocation"] ?? true) as bool,
    );
  }

  Future<bool> submitFoundReport(FoundReport report) async {
    await FirebaseBootstrap.ensure();
    final clean = report.tagId.trim().toUpperCase();
    var docId = clean;
    var tagSnap = await _db.collection("tags").doc(clean).get();
    if (!tagSnap.exists && !clean.startsWith("TAG-")) {
      final prefixed = "TAG-$clean";
      final altSnap = await _db.collection("tags").doc(prefixed).get();
      if (altSnap.exists) {
        tagSnap = altSnap;
        docId = prefixed;
      }
    }

    final ownerId = (tagSnap.data()?["ownerId"] ?? "") as String;
    final now = Timestamp.fromDate(report.createdAt);
    final point = report.hasCoordinates
        ? GeoPoint(report.latitude!, report.longitude!)
        : null;

    await _db.collection("found_reports").add({
      "tagId": docId,
      "ownerId": ownerId,
      "location": report.location,
      "locationPoint": point,
      "latitude": report.latitude,
      "longitude": report.longitude,
      "accuracy": report.accuracy,
      "message": report.message,
      "createdAt": now,
    });

    if (tagSnap.exists) {
      await _db.collection("tags").doc(docId).update({
        "lastScanAt": now,
        if (report.location != null && report.location!.trim().isNotEmpty)
          "lastScanPlace": report.location!.trim(),
        "updatedAt": now,
      });
    }

    return true;
  }

  /// Creates (or reuses) the private chat between this finder and the owner.
  /// Signs the finder in anonymously if they have no account.
  /// Returns the chat id.
  Future<String> openChat({
    required PublicFoundItem item,
    String? firstMessage,
    String? location,
    double? latitude,
    double? longitude,
  }) {
    return ChatService.instance.createChatFromFoundReport(
      tagId: item.tagId,
      itemName: item.name,
      ownerId: item.ownerId,
      firstMessage: firstMessage ?? "",
      locationText: location ?? "",
      latitude: latitude,
      longitude: longitude,
    );
  }
}
