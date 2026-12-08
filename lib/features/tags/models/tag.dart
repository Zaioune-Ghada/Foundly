import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'tag_enums.dart';

/// A physical Foundly tag linked to one item.
///
/// Firestore: `tags/{tagId}` — [id] is the document id and is also stored as
/// `tagId` so the finder portal can resolve it without knowing the doc path.
class Tag {
  final String id;
  final String ownerId;
  final String itemName;
  final TagCategory category;
  final TagStatus status;
  final String? messageToFinder;

  /// Supabase Storage path (`{uid}/{timestamp}_tag_{id}.jpg`), not a URL.
  /// Older documents may still hold a full `photoUrl`; both are read.
  final String? photoPath;

  /// Local preview of the item picture. Not persisted: once the picture is
  /// uploaded, [photoPath] keeps the storage path.
  final Uint8List? photoBytes;
  final bool allowLocation;
  final bool showFirstName;
  final DateTime? lastScanAt;
  final String? lastScanPlace;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Tag({
    required this.id,
    required this.ownerId,
    required this.itemName,
    required this.category,
    this.status = TagStatus.protected,
    this.messageToFinder,
    this.photoPath,
    this.photoBytes,
    this.allowLocation = true,
    this.showFirstName = false,
    this.lastScanAt,
    this.lastScanPlace,
    this.createdAt,
    this.updatedAt,
  });

  factory Tag.fromMap(String id, Map<String, dynamic> data) {
    return Tag(
      id: id,
      ownerId: (data['ownerId'] ?? '') as String,
      itemName: (data['itemName'] ?? '') as String,
      category: TagCategory.fromKey(data['category'] as String?),
      status: TagStatus.fromKey(data['status'] as String?),
      messageToFinder: data['messageToFinder'] as String?,
      photoPath:
          _storageValue(data['photoPath']) ?? _storageValue(data['photoUrl']),
      allowLocation: (data['allowLocation'] ?? true) as bool,
      showFirstName: (data['showFirstName'] ?? false) as bool,
      lastScanAt: _date(data['lastScanAt']),
      lastScanPlace: data['lastScanPlace'] as String?,
      createdAt: _date(data['createdAt']),
      updatedAt: _date(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tagId': id,
      'ownerId': ownerId,
      'itemName': itemName,
      'category': category.key,
      'status': status.key,
      'messageToFinder': messageToFinder,
      'photoPath': photoPath,
      'allowLocation': allowLocation,
      'showFirstName': showFirstName,
      'lastScanAt': _timestamp(lastScanAt),
      'lastScanPlace': lastScanPlace,
      'createdAt': _timestamp(createdAt),
      'updatedAt': _timestamp(updatedAt),
    };
  }

  Tag copyWith({
    String? itemName,
    TagCategory? category,
    TagStatus? status,
    String? messageToFinder,
    String? photoPath,
    Uint8List? photoBytes,
    bool? allowLocation,
    bool? showFirstName,
    DateTime? lastScanAt,
    String? lastScanPlace,
    DateTime? updatedAt,
  }) {
    return Tag(
      id: id,
      ownerId: ownerId,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      status: status ?? this.status,
      messageToFinder: messageToFinder ?? this.messageToFinder,
      photoPath: photoPath ?? this.photoPath,
      photoBytes: photoBytes ?? this.photoBytes,
      allowLocation: allowLocation ?? this.allowLocation,
      showFirstName: showFirstName ?? this.showFirstName,
      lastScanAt: lastScanAt ?? this.lastScanAt,
      lastScanPlace: lastScanPlace ?? this.lastScanPlace,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Accepts both the new `photoPath` field and the legacy `photoUrl` field.
  static String? _storageValue(Object? value) {
    if (value is! String) return null;
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static Object? _timestamp(DateTime? value) {
    if (value == null) return null;
    return Timestamp.fromDate(value);
  }
}
