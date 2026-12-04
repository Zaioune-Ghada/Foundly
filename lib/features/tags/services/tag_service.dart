import "dart:async";
import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../../core/services/firebase_bootstrap.dart";
import "../models/tag.dart";
import "../models/tag_enums.dart";

class TagService extends ChangeNotifier {
  TagService._();
  static final TagService instance = TagService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<Tag> _tags = <Tag>[];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _listeningOwnerId;

  CollectionReference<Map<String, dynamic>> get _tagsRef =>
      _db.collection("tags");

  void _listenForOwner(String ownerId) {
    if (ownerId.isEmpty || _listeningOwnerId == ownerId) return;
    _listeningOwnerId = ownerId;
    _sub?.cancel();

    FirebaseBootstrap.ensure().then((_) {
      _sub = _tagsRef.where("ownerId", isEqualTo: ownerId).snapshots().listen((
        snap,
      ) {
        final localBytes = <String, Uint8List?>{
          for (final t in _tags) t.id: t.photoBytes,
        };
        _tags
          ..clear()
          ..addAll(
            snap.docs.map((doc) {
              final parsed = Tag.fromMap(doc.id, doc.data());
              return parsed.copyWith(photoBytes: localBytes[doc.id]);
            }),
          );
        notifyListeners();
      });
    });
  }

  List<Tag> tagsFor(String ownerId) {
    _listenForOwner(ownerId);
    final owned = _tags.where((tag) => tag.ownerId == ownerId).toList();
    owned.sort(
      (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
        a.createdAt ?? DateTime(2000),
      ),
    );
    return owned;
  }

  Tag? byId(String tagId) {
    for (final tag in _tags) {
      if (tag.id == tagId) return tag;
    }
    return null;
  }

  Future<Tag?> fetchById(String tagId) async {
    await FirebaseBootstrap.ensure();
    final doc = await _tagsRef.doc(tagId).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return Tag.fromMap(doc.id, data);
  }

  Future<Tag> createTag({
    required String ownerId,
    required String itemName,
    required TagCategory category,
    String? messageToFinder,
    String? tagCode,
    Uint8List? photoBytes,
    bool allowLocation = true,
    bool showFirstName = false,
  }) async {
    await FirebaseBootstrap.ensure();

    final id = (tagCode != null && tagCode.trim().isNotEmpty)
        ? normaliseCode(tagCode)
        : await _generateUniqueId();

    final existing = await _tagsRef.doc(id).get();
    if (existing.exists) {
      throw StateError("tag_exists");
    }

    final now = DateTime.now();
    final tag = Tag(
      id: id,
      ownerId: ownerId,
      itemName: itemName.trim(),
      category: category,
      messageToFinder: (messageToFinder ?? "").trim().isEmpty
          ? null
          : messageToFinder!.trim(),
      photoBytes: photoBytes,
      allowLocation: allowLocation,
      showFirstName: showFirstName,
      createdAt: now,
      updatedAt: now,
    );

    await _tagsRef.doc(id).set(tag.toMap());
    _tags.removeWhere((t) => t.id == id);
    _tags.insert(0, tag);
    notifyListeners();
    return tag;
  }

  Future<void> updateStatus(String tagId, TagStatus status) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    await _tagsRef.doc(tagId).update({
      "status": status.key,
      "updatedAt": Timestamp.fromDate(now),
    });
    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index != -1) {
      _tags[index] = _tags[index].copyWith(status: status, updatedAt: now);
      notifyListeners();
    }
  }

  Future<void> setPhoto(String tagId, Uint8List bytes) async {
    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index != -1) {
      _tags[index] = _tags[index].copyWith(
        photoBytes: bytes,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<void> deleteTag(String tagId) async {
    await FirebaseBootstrap.ensure();
    await _tagsRef.doc(tagId).delete();
    _tags.removeWhere((tag) => tag.id == tagId);
    notifyListeners();
  }

  Future<void> recordScan(String tagId, {String? place}) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    await _tagsRef.doc(tagId).update({
      "lastScanAt": Timestamp.fromDate(now),
      "lastScanPlace": place,
      "updatedAt": Timestamp.fromDate(now),
    });
  }

  static String normaliseCode(String raw) {
    var code = raw.trim().toUpperCase().replaceAll(" ", "");
    if (!code.startsWith("TAG-")) code = "TAG-$code";
    return code;
  }

  static const String _alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

  Future<String> _generateUniqueId() async {
    final random = Random.secure();
    for (var attempt = 0; attempt < 20; attempt++) {
      final body = List.generate(
        8,
        (_) => _alphabet[random.nextInt(_alphabet.length)],
      ).join();
      final candidate = "TAG-$body";
      final snap = await _tagsRef.doc(candidate).get();
      if (!snap.exists) return candidate;
    }
    throw StateError("could_not_allocate_tag_id");
  }
}
