import 'package:flutter/foundation.dart';

import '../models/community_post.dart';
import '../models/post_enums.dart';

/// In-memory community feed used while the backend is being wired.
class CommunityService extends ChangeNotifier {
  CommunityService._() {
    _seed();
  }

  static final CommunityService instance = CommunityService._();

  final List<CommunityPost> _posts = <CommunityPost>[];
  int _sequence = 100;

  List<CommunityPost> feed({PostCategory? category, String query = ''}) {
    final needle = query.trim().toLowerCase();
    final items = _posts.where((post) {
      if (post.status != PostStatus.active) return false;
      if (category != null && post.category != category) return false;
      if (needle.isEmpty) return true;
      return post.title.toLowerCase().contains(needle) ||
          post.description.toLowerCase().contains(needle) ||
          (post.lastSeenText ?? '').toLowerCase().contains(needle);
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
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _sequence += 1;

    final post = CommunityPost(
      id: 'PST-${_sequence.toString().padLeft(4, '0')}',
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      lastSeenText: (lastSeenText ?? '').trim().isEmpty
          ? null
          : lastSeenText!.trim(),
      lastSeenAt: lastSeenAt,
      photos: photos,
      tagId: tagId,
      createdAt: DateTime.now(),
    );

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
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    await Future<void>.delayed(const Duration(milliseconds: 200));

    _posts[index] = _posts[index].copyWith(
      title: title.trim(),
      description: description.trim(),
      category: category,
      lastSeenText: lastSeenText,
      lastSeenAt: lastSeenAt,
      photos: photos,
      tagId: tagId,
      clearTag: tagId == null,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  Future<void> deletePost(String postId) async {
    _posts.removeWhere((post) => post.id == postId);
    notifyListeners();
  }

  Future<void> markSeen(String postId) async {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(
      seenCount: _posts[index].seenCount + 1,
    );
    notifyListeners();
  }

  Future<void> markRecovered(String postId) async {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(status: PostStatus.recovered);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _posts.addAll(<CommunityPost>[
      CommunityPost(
        id: 'PST-0004',
        userId: 'usr_demo_01',
        title: 'Max — Golden Retriever',
        description: 'Friendly golden retriever, red collar. Last seen near the north gate of the park.',
        category: PostCategory.pets,
        lastSeenText: 'Ben Aknoun Park, Algiers',
        lastSeenAt: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      CommunityPost(
        id: 'PST-0003',
        userId: 'usr_demo_02',
        title: 'Car keys — Toyota fob',
        description: 'Black fob with a red keyring and two house keys.',
        category: PostCategory.keys,
        lastSeenText: 'Hydra, Algiers',
        lastSeenAt: now.subtract(const Duration(hours: 5)),
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      CommunityPost(
        id: 'PST-0002',
        userId: 'usr_demo_03',
        title: 'iPhone 13 — blue',
        description: 'Blue case, cracked corner. Lock screen shows a cat.',
        category: PostCategory.phones,
        lastSeenText: 'Bab Ezzouar tram stop',
        lastSeenAt: now.subtract(const Duration(hours: 9)),
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
      CommunityPost(
        id: 'PST-0001',
        userId: 'usr_demo_04',
        title: 'Black backpack',
        description: 'Laptop compartment, small white sticker on the front.',
        category: PostCategory.bags,
        lastSeenText: 'Rue Didouche Mourad',
        lastSeenAt: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
  }
}
