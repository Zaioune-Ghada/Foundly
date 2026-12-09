import "dart:async";
import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../../core/db/local_db.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/supabase_storage_service.dart";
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

    // Paint instantly from the last session, then refresh from Firestore.
    unawaited(_hydrateTags(ownerId));

    FirebaseBootstrap.ensure().then((_) {
      _sub = _tagsRef.where("ownerId", isEqualTo: ownerId).snapshots().listen((
        snap,
      ) {
        unawaited(
          LocalDb.instance.replaceAll(LocalStores.tags, {
            for (final doc in snap.docs) doc.id: doc.data(),
          }),
        );
        _applySnapshot(snap.docs);
      }, onError: (Object error) {
        debugPrint("tags stream error: $error");
        unawaited(_hydrateTags(ownerId, force: true));
      });
    });
  }

  void _applySnapshot(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final localBytes = <String, Uint8List?>{
      for (final t in _tags) t.id: t.photoBytes,
    };
    _tags
      ..clear()
      ..addAll(
        docs.map((doc) {
          final parsed = Tag.fromMap(doc.id, doc.data());
          return parsed.copyWith(photoBytes: localBytes[doc.id]);
        }),
      );
    notifyListeners();
  }

  Future<void> _hydrateTags(String ownerId, {bool force = false}) async {
    if (_tags.isNotEmpty && !force) return;
    final cached = await LocalDb.instance.readAll(LocalStores.tags);
    if (cached.isEmpty) return;
    if (_tags.isNotEmpty && !force) return;
    final parsed = cached
        .map((doc) => Tag.fromMap(doc.id, doc.data))
        .where((tag) => tag.ownerId == ownerId)
        .toList();
    if (parsed.isEmpty) return;
    _tags
      ..clear()
      ..addAll(parsed);
    notifyListeners();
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
    try {
      await FirebaseBootstrap.ensure();
      final doc = await _tagsRef.doc(tagId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        await LocalDb.instance.delete(LocalStores.tags, tagId);
        return null;
      }
      final tag = Tag.fromMap(doc.id, data);
      unawaited(LocalDb.instance.put(LocalStores.tags, tag.id, data));
      return tag;
    } catch (error) {
      // Offline: fall back to the last copy we saw on this device.
      debugPrint("tags fetch error: $error");
      final cached = await LocalDb.instance.readOne(LocalStores.tags, tagId);
      return cached == null ? null : Tag.fromMap(cached.id, cached.data);
    }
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

    // Upload first: if Storage is unavailable the tag is not created half
    // configured, and the caller gets a visible error instead of a silent
    // local-only photo.
    String? photoPath;
    if (photoBytes != null) {
      photoPath = await SupabaseStorageService.instance.uploadFile(
        photoBytes,
        "tag_$id.jpg",
      );
    }

    final tag = Tag(
      id: id,
      ownerId: ownerId,
      itemName: itemName.trim(),
      category: category,
      messageToFinder: (messageToFinder ?? "").trim().isEmpty
          ? null
          : messageToFinder!.trim(),
      photoPath: photoPath,
      photoBytes: photoBytes,
      allowLocation: allowLocation,
      showFirstName: showFirstName,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _tagsRef.doc(id).set(tag.toMap());
    } catch (_) {
      // Do not leave an orphaned file when the Firestore write fails.
      await SupabaseStorageService.instance.deleteFileQuietly(photoPath);
      rethrow;
    }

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
    await FirebaseBootstrap.ensure();

    final existing = byId(tagId) ?? await fetchById(tagId);
    if (existing == null) throw StateError("tag_not_found");

    final now = DateTime.now();
    final path = await SupabaseStorageService.instance.uploadFile(
      bytes,
      "tag_$tagId.jpg",
    );

    try {
      await _tagsRef.doc(tagId).update({
        "photoPath": path,
        "updatedAt": Timestamp.fromDate(now),
      });
    } catch (_) {
      await SupabaseStorageService.instance.deleteFileQuietly(path);
      rethrow;
    }

    // Replacing a picture should not keep the previous file forever.
    await SupabaseStorageService.instance.deleteFileQuietly(existing.photoPath);

    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index != -1) {
      _tags[index] = _tags[index].copyWith(
        photoBytes: bytes,
        photoPath: path,
        updatedAt: now,
      );
      notifyListeners();
    }
  }

  Future<void> deleteTag(String tagId) async {
    await FirebaseBootstrap.ensure();

    final existing = byId(tagId) ?? await fetchById(tagId);
    await _tagsRef.doc(tagId).delete();
    _tags.removeWhere((tag) => tag.id == tagId);
    notifyListeners();

    // Best effort: the document is already gone.
    await SupabaseStorageService.instance.deleteFileQuietly(
      existing?.photoPath,
    );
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
