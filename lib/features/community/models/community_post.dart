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

  /// Exact pin of the last-seen place, shown publicly on the report card.
  final double? latitude;
  final double? longitude;

  /// When true the map also shows a fuzzy circle around the pin.
  final bool locationApproximate;
  final PostStatus status;
  final int seenCount;

  /// Local previews used immediately after picking. Persisted pictures are in
  /// [photoPaths]; [photos] is empty once the post is loaded from Firestore.
  final List<Uint8List> photos;

  /// Supabase Storage paths of the pictures (not URLs). Signed URLs are
  /// generated only when the pictures are displayed.
  final List<String> photoPaths;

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
    this.latitude,
    this.longitude,
    this.locationApproximate = false,
    this.status = PostStatus.active,
    this.seenCount = 0,
    this.photos = const <Uint8List>[],
    this.photoPaths = const <String>[],
    this.tagId,
    required this.createdAt,
    this.updatedAt,
  });

  int get photoCount =>
      photoPaths.isNotEmpty ? photoPaths.length : photos.length;

  bool get hasCoordinates => latitude != null && longitude != null;

  CommunityPost copyWith({
    String? title,
    String? description,
    PostCategory? category,
    String? lastSeenText,
    DateTime? lastSeenAt,
    double? latitude,
    double? longitude,
    bool? locationApproximate,
    PostStatus? status,
    int? seenCount,
    List<Uint8List>? photos,
    List<String>? photoPaths,
    String? tagId,
    bool clearTag = false,
    bool clearLocation = false,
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
      latitude: clearLocation ? null : (latitude ?? this.latitude),
      longitude: clearLocation ? null : (longitude ?? this.longitude),
      locationApproximate: clearLocation
          ? false
          : (locationApproximate ?? this.locationApproximate),
      status: status ?? this.status,
      seenCount: seenCount ?? this.seenCount,
      photos: photos ?? this.photos,
      photoPaths: photoPaths ?? this.photoPaths,
      tagId: clearTag ? null : (tagId ?? this.tagId),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
