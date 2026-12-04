import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";

import "../../../core/services/firebase_bootstrap.dart";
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
      _sub?.cancel();
      _sub = _postsRef.snapshots().listen((snap) {
        final localPhotos = <String, List<Uint8List>>{
          for (final p in _posts) p.id: p.photos,
        };
        _posts
          ..clear()
          ..addAll(
            snap.docs.map((doc) {
              final d = doc.data();
              return CommunityPost(
                id: doc.id,
                userId: (d["userId"] ?? "") as String,
                title: (d["title"] ?? "") as String,
                description: (d["description"] ?? "") as String,
                category: PostCategory.fromKey(d["category"] as String?),
                lastSeenText: d["lastSeenText"] as String?,
                lastSeenAt: _toDate(d["lastSeenAt"]),
                status: PostStatus.fromKey(d["status"] as String?),
                seenCount: (d["seenCount"] as num?)?.toInt() ?? 0,
                photos: localPhotos[doc.id] ?? const <Uint8List>[],
                tagId: d["tagId"] as String?,
                createdAt: _toDate(d["createdAt"]) ?? DateTime.now(),
                updatedAt: _toDate(d["updatedAt"]),
              );
            }),
          );
        notifyListeners();
      });
    });
  }

  static DateTime? _toDate(Object? v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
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
    List<Uint8List> photos = const <Uint8List>[],
    String? tagId,
  }) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    final docRef = _postsRef.doc();
    final cleanLastSeen = (lastSeenText ?? "").trim().isEmpty
        ? null
        : lastSeenText!.trim();

    final post = CommunityPost(
      id: docRef.id,
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      lastSeenText: cleanLastSeen,
      lastSeenAt: lastSeenAt,
      photos: photos,
      tagId: tagId,
      createdAt: now,
    );

    await docRef.set({
      "userId": post.userId,
      "title": post.title,
      "description": post.description,
      "category": post.category.key,
      "lastSeenText": post.lastSeenText,
      "lastSeenAt": lastSeenAt != null ? Timestamp.fromDate(lastSeenAt) : null,
      "status": PostStatus.active.key,
      "seenCount": 0,
      "tagId": tagId,
      "createdAt": Timestamp.fromDate(now),
      "updatedAt": Timestamp.fromDate(now),
    });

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
    List<Uint8List>? photos,
    String? tagId,
  }) async {
    await FirebaseBootstrap.ensure();
    final now = DateTime.now();
    await _postsRef.doc(postId).update({
      "title": title.trim(),
      "description": description.trim(),
      "category": category.key,
      "lastSeenText": lastSeenText,
      "lastSeenAt": lastSeenAt != null ? Timestamp.fromDate(lastSeenAt) : null,
      "tagId": tagId,
      "updatedAt": Timestamp.fromDate(now),
    });

    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        title: title.trim(),
        description: description.trim(),
        category: category,
        lastSeenText: lastSeenText,
        lastSeenAt: lastSeenAt,
        photos: photos,
        tagId: tagId,
        clearTag: tagId == null,
        updatedAt: now,
      );
      notifyListeners();
    }
  }

  Future<void> deletePost(String postId) async {
    await FirebaseBootstrap.ensure();
    await _postsRef.doc(postId).delete();
    _posts.removeWhere((post) => post.id == postId);
    notifyListeners();
  }

  Future<void> markSeen(String postId) async {
    await FirebaseBootstrap.ensure();
    await _postsRef.doc(postId).update({"seenCount": FieldValue.increment(1)});
  }

  Future<void> markRecovered(String postId) async {
    await FirebaseBootstrap.ensure();
    await _postsRef.doc(postId).update({
      "status": PostStatus.recovered.key,
      "updatedAt": Timestamp.fromDate(DateTime.now()),
    });
  }
}
