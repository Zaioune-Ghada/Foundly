import 'dart:typed_data';

import 'post_enums.dart';

/// A lost-item report in the community feed.
class CommunityPost {
  final String id;
  final String userId;
  final String title;
  final String description;
  final PostCategory category;
  final String? lastSeenText;
  final DateTime? lastSeenAt;
  final PostStatus status;
  final int seenCount;

  /// Local previews of the item pictures. Uploaded to Storage later; the post
  /// will then keep download URLs instead of bytes.
  final List<Uint8List> photos;

  /// Foundly tag this report belongs to, when the owner linked one.
  final String? tagId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const CommunityPost({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    this.lastSeenText,
    this.lastSeenAt,
    this.status = PostStatus.active,
    this.seenCount = 0,
    this.photos = const <Uint8List>[],
    this.tagId,
    required this.createdAt,
    this.updatedAt,
  });

  int get photoCount => photos.length;

  CommunityPost copyWith({
    String? title,
    String? description,
    PostCategory? category,
    String? lastSeenText,
    DateTime? lastSeenAt,
    PostStatus? status,
    int? seenCount,
    List<Uint8List>? photos,
    String? tagId,
    bool clearTag = false,
    DateTime? updatedAt,
  }) {
    return CommunityPost(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      lastSeenText: lastSeenText ?? this.lastSeenText,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      status: status ?? this.status,
      seenCount: seenCount ?? this.seenCount,
      photos: photos ?? this.photos,
      tagId: clearTag ? null : (tagId ?? this.tagId),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
