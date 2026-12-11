import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../../core/db/local_db.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/supabase_storage_service.dart";
import "../../auth/services/auth_service.dart";
import "../../chats/services/chat_service.dart";
import "../../tags/models/tag_enums.dart";
import "../../tags/services/tag_service.dart";
import "../models/community_post.dart";
import "../models/post_enums.dart";

class CommunityService extends ChangeNotifier {
  CommunityService._() {
    _startListening();
  }

  static final CommunityService instance = CommunityService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<CommunityPost> _posts = <CommunityPost>[];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  CollectionReference<Map<String, dynamic>> get _postsRef =>
      _db.collection("community_posts");

  void _startListening() {
    FirebaseBootstrap.ensure().then((_) {
      unawaited(_hydratePosts());
      _sub?.cancel();
      _sub = _postsRef.snapshots().listen((snap) {
        unawaited(
          LocalDb.instance.replaceAll(LocalStores.posts, {
            for (final doc in snap.docs) doc.id: doc.data(),
          }),
        );
        _applySnapshot(snap.docs);
      }, onError: (Object error) {
        debugPrint("community stream error: $error");
        unawaited(_hydratePosts(force: true));
      });
    });
  }

  void _applySnapshot(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final localPhotos = <String, List<Uint8List>>{
      for (final p in _posts) p.id: p.photos,
    };
    _posts
      ..clear()
      ..addAll(
        docs.map((doc) {
          final post = _fromMap(doc.id, doc.data());
          final local = localPhotos[post.id];
          return local == null
              ? post
              : post.copyWith(photos: local);
        }),
      );
    notifyListeners();
  }

  Future<void> _hydratePosts({bool force = false}) async {
    if (_posts.isNotEmpty && !force) return;
    final cached = await LocalDb.instance.readAll(LocalStores.posts);
    if (cached.isEmpty) return;
    if (_posts.isNotEmpty && !force) return;
    _posts
      ..clear()
      ..addAll(cached.map((doc) => _fromMap(doc.id, doc.data)));
    notifyListeners();
  }

  CommunityPost _fromMap(String id, Map<String, dynamic> d) {
    final paths = _stringList(d["photoPaths"]);
    return CommunityPost(
      id: id,
      userId: (d["userId"] ?? "") as String,
      title: (d["title"] ?? "") as String,
      description: (d["description"] ?? "") as String,
      category: PostCategory.fromKey(d["category"] as String?),
      lastSeenText: d["lastSeenText"] as String?,
      lastSeenAt: _toDate(d["lastSeenAt"]),
      latitude: _latitude(d["location"], d["latitude"]),
      longitude: _longitude(d["location"], d["longitude"]),
      locationApproximate: d["locationApproximate"] == true,
      status: PostStatus.fromKey(d["status"] as String?),
      seenCount: (d["seenCount"] as num?)?.toInt() ?? 0,
      photos: const <Uint8List>[],
      photoPaths: paths.isNotEmpty ? paths : _stringList(d["photoUrls"]),
      tagId: d["tagId"] as String?,
      createdAt: _toDate(d["createdAt"]) ?? DateTime.now(),
      updatedAt: _toDate(d["updatedAt"]),
    );
  }

  static DateTime? _toDate(Object? v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
  }

  static double? _latitude(Object? point, Object? fallback) {
    if (point is GeoPoint) return point.latitude;
    return (fallback as num?)?.toDouble();
  }

  static double? _longitude(Object? point, Object? fallback) {
    if (point is GeoPoint) return point.longitude;
    return (fallback as num?)?.toDouble();
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const <String>[];
    return value.whereType<String>().where((e) => e.isNotEmpty).toList();
  }

  List<CommunityPost> feed({PostCategory? category, String query = ""}) {
    final needle = query.trim().toLowerCase();
    final items = _posts.where((post) {
      if (post.status != PostStatus.active) return false;
      if (category != null && post.category != category) return false;
      if (needle.isEmpty) return true;
      return post.title.toLowerCase().contains(needle) ||
          post.description.toLowerCase().contains(needle) ||
          (post.lastSeenText ?? "").toLowerCase().contains(needle);
    }).toList();

    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  CommunityPost? byId(String postId) {
    for (final post in _posts) {
      if (post.id == postId) return post;
    }
    return null;
  }

  int get activeCount =>
      _posts.where((post) => post.status == PostStatus.active).length;

  Future<CommunityPost> addPost({
    required String userId,
    required String title,
    required String description,
    required PostCategory category,
    String? lastSeenText,
    DateTime? lastSeenAt,
    double? latitude,
    double? longitude,
    bool locationApproximate = false,
    List<Uint8List> photos = const <Uint8List>[],
    String? tagId,
  }) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    final docRef = _postsRef.doc();
    final cleanLastSeen = (lastSeenText ?? "").trim().isEmpty
        ? null
        : lastSeenText!.trim();
    final point = latitude != null && longitude != null
        ? GeoPoint(latitude, longitude)
        : null;

    final photoPaths = <String>[];
    try {
      for (var i = 0; i < photos.length; i++) {
        photoPaths.add(
          await SupabaseStorageService.instance.uploadFile(
            photos[i],
            "post_${docRef.id}_$i.jpg",
          ),
        );
      }
    } catch (_) {
      for (final path in photoPaths) {
        await SupabaseStorageService.instance.deleteFileQuietly(path);
      }
      rethrow;
    }

    final post = CommunityPost(
      id: docRef.id,
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      lastSeenText: cleanLastSeen,
      lastSeenAt: lastSeenAt,
      latitude: latitude,
      longitude: longitude,
      locationApproximate: locationApproximate,
      photos: photos,
      photoPaths: photoPaths,
      tagId: tagId,
      createdAt: now,
    );

    try {
      await docRef.set({
        "userId": post.userId,
        "title": post.title,
        "description": post.description,
        "category": post.category.key,
        "lastSeenText": post.lastSeenText,
        "lastSeenAt": lastSeenAt != null
            ? Timestamp.fromDate(lastSeenAt)
            : null,
        "location": point,
        "locationApproximate": locationApproximate,
        "status": PostStatus.active.key,
        "seenCount": 0,
        "tagId": tagId,
        "photoPaths": photoPaths,
        "createdAt": Timestamp.fromDate(now),
        "updatedAt": Timestamp.fromDate(now),
      });
    } catch (_) {
      for (final path in photoPaths) {
        await SupabaseStorageService.instance.deleteFileQuietly(path);
      }
      rethrow;
    }

    _posts.removeWhere((p) => p.id == post.id);
    _posts.insert(0, post);
    notifyListeners();
    return post;
  }

  Future<void> updatePost({
    required String postId,
    required String title,
    required String description,
    required PostCategory category,
    String? lastSeenText,
    DateTime? lastSeenAt,
    double? latitude,
    double? longitude,
    bool locationApproximate = false,
    List<Uint8List> photos = const <Uint8List>[],
    List<String> keepPhotoPaths = const <String>[],
    String? tagId,
  }) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    final point = latitude != null && longitude != null
        ? GeoPoint(latitude, longitude)
        : null;

    final existing = byId(postId);
    final ownerId = existing?.userId ?? AuthService.instance.currentUserId;
    if (ownerId == null) {
      throw StateError("post_not_found");
    }

    final doc = await _postsRef.doc(postId).get();
    final docData = doc.data();
    final storedPaths = _stringList(docData?["photoPaths"]);
    final oldPhotoPaths =
        existing?.photoPaths ??
        (storedPaths.isNotEmpty
            ? storedPaths
            : _stringList(docData?["photoUrls"]));

    final uploaded = <String>[];
    try {
      for (var i = 0; i < photos.length; i++) {
        uploaded.add(
          await SupabaseStorageService.instance.uploadFile(
            photos[i],
            "post_${postId}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg",
          ),
        );
      }
    } catch (_) {
      for (final path in uploaded) {
        await SupabaseStorageService.instance.deleteFileQuietly(path);
      }
      rethrow;
    }

    final finalPhotoPaths = <String>[...keepPhotoPaths, ...uploaded];

    try {
      await _postsRef.doc(postId).update({
        "title": title.trim(),
        "description": description.trim(),
        "category": category.key,
        "lastSeenText": lastSeenText,
        "lastSeenAt": lastSeenAt != null
            ? Timestamp.fromDate(lastSeenAt)
            : null,
        "location": point,
        "locationApproximate": point == null ? false : locationApproximate,
        "tagId": tagId,
        "photoPaths": finalPhotoPaths,
        "updatedAt": Timestamp.fromDate(now),
      });
    } catch (_) {
      for (final path in uploaded) {
        await SupabaseStorageService.instance.deleteFileQuietly(path);
      }
      rethrow;
    }

    // Remove files the editor deleted.
    for (final path in oldPhotoPaths) {
      if (!keepPhotoPaths.contains(path)) {
        await SupabaseStorageService.instance.deleteFileQuietly(path);
      }
    }

    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        title: title.trim(),
        description: description.trim(),
        category: category,
        lastSeenText: lastSeenText,
        lastSeenAt: lastSeenAt,
        latitude: latitude,
        longitude: longitude,
        locationApproximate: point == null ? false : locationApproximate,
        photos: photos,
        photoPaths: finalPhotoPaths,
        tagId: tagId,
        clearTag: tagId == null,
        clearLocation: point == null,
        updatedAt: now,
      );
      notifyListeners();
    }
  }

  Future<void> deletePost(String postId) async {
    await FirebaseBootstrap.ensure();

    final existing = byId(postId);
    final docData = (await _postsRef.doc(postId).get()).data();
    final storedPaths = _stringList(docData?["photoPaths"]);
    final paths =
        existing?.photoPaths ??
        (storedPaths.isNotEmpty
            ? storedPaths
            : _stringList(docData?["photoUrls"]));

    await _postsRef.doc(postId).delete();
    _posts.removeWhere((post) => post.id == postId);
    notifyListeners();

    for (final path in paths) {
      await SupabaseStorageService.instance.deleteFileQuietly(path);
    }
  }

  Future<void> markSeen(String postId) async {
    await FirebaseBootstrap.ensure();
    await _postsRef.doc(postId).update({"seenCount": FieldValue.increment(1)});
  }

  /// Opens a chat with the author of [post] ("I've seen it").
  Future<String> startChatWithAuthor(CommunityPost post) {
    return ChatService.instance.createChatFromPost(
      postId: post.id,
      ownerId: post.userId,
      itemName: post.title,
      firstMessage:
          "Hi! I've seen your post \"${post.title}\". I think I can help.",
    );
  }

  Future<void> markRecovered(String postId) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    final post = byId(postId);

    await _postsRef.doc(postId).update({
      "status": PostStatus.recovered.key,
      "updatedAt": Timestamp.fromDate(now),
    });

    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        status: PostStatus.recovered,
        updatedAt: now,
      );
      notifyListeners();
    }

    // Keep a linked tag in sync, like the create/edit form does.
    final tagId = post?.tagId;
    if (tagId != null && tagId.isNotEmpty) {
      try {
        await TagService.instance.updateStatus(tagId, TagStatus.recovered);
      } catch (_) {
        // The post is already recovered; a tag update failure is non-fatal.
      }
    }
  }
}
