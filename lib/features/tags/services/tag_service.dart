import 'package:flutter/foundation.dart';

import '../models/tag.dart';
import '../models/tag_enums.dart';

/// In-memory tag store used while the backend is being wired.
///
/// The public surface is the one the Firestore implementation will keep, so
/// swapping the body of these methods is the only change needed later.
class TagService extends ChangeNotifier {
  TagService._();
  static final TagService instance = TagService._();

  final List<Tag> _tags = <Tag>[];
  final Set<String> _seededOwners = <String>{};

  List<Tag> tagsFor(String ownerId) {
    _ensureSeeded(ownerId);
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
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final id = (tagCode != null && tagCode.trim().isNotEmpty)
        ? normaliseCode(tagCode)
        : _generateId();

    if (_tags.any((tag) => tag.id == id)) {
      throw StateError('tag_exists');
    }

    final now = DateTime.now();
    final tag = Tag(
      id: id,
      ownerId: ownerId,
      itemName: itemName.trim(),
      category: category,
      messageToFinder: (messageToFinder ?? '').trim().isEmpty
          ? null
          : messageToFinder!.trim(),
      photoBytes: photoBytes,
      allowLocation: allowLocation,
      showFirstName: showFirstName,
      createdAt: now,
      updatedAt: now,
    );

    _tags.insert(0, tag);
    notifyListeners();
    return tag;
  }

  Future<void> updateStatus(String tagId, TagStatus status) async {
    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index == -1) return;
    _tags[index] = _tags[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Attaches or replaces the picture shown on the tag card and its details.
  Future<void> setPhoto(String tagId, Uint8List bytes) async {
    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index == -1) return;
    _tags[index] = _tags[index].copyWith(
      photoBytes: bytes,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  Future<void> deleteTag(String tagId) async {
    _tags.removeWhere((tag) => tag.id == tagId);
    notifyListeners();
  }

  /// Used by the finder portal later; kept here so the demo can simulate a scan.
  Future<void> recordScan(String tagId, {String? place}) async {
    final index = _tags.indexWhere((tag) => tag.id == tagId);
    if (index == -1) return;
    _tags[index] = _tags[index].copyWith(
      lastScanAt: DateTime.now(),
      lastScanPlace: place,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  static String normaliseCode(String raw) {
    var code = raw.trim().toUpperCase().replaceAll(' ', '');
    if (!code.startsWith('TAG-')) code = 'TAG-$code';
    return code;
  }

  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _generateId() {
    final random = _secureRandom();
    for (var attempt = 0; attempt < 20; attempt++) {
      final body = List.generate(
        8,
        (_) => _alphabet[random.nextInt(_alphabet.length)],
      ).join();
      final candidate = 'TAG-$body';
      if (_tags.every((tag) => tag.id != candidate)) return candidate;
    }
    throw StateError('could_not_allocate_tag_id');
  }

  static _Random _secureRandom() => _Random();

  void _ensureSeeded(String ownerId) {
    if (!_seededOwners.add(ownerId)) return;
    final now = DateTime.now();
    _tags.addAll(<Tag>[
      Tag(
        id: 'TAG-MVUAAD6E',
        ownerId: ownerId,
        itemName: 'My phone',
        category: TagCategory.phones,
        status: TagStatus.protected,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      Tag(
        id: 'TAG-MVUAA360',
        ownerId: ownerId,
        itemName: 'Kitty',
        category: TagCategory.pets,
        status: TagStatus.recovered,
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      Tag(
        id: 'TAG-MVUAB172',
        ownerId: ownerId,
        itemName: 'Backpack',
        category: TagCategory.bags,
        status: TagStatus.protected,
        createdAt: now.subtract(const Duration(days: 45)),
      ),
    ]);
  }
}

/// Tiny wrapper so the demo does not depend on `dart:math` imports everywhere.
class _Random {
  int _state = DateTime.now().microsecondsSinceEpoch;

  int nextInt(int max) {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state % max;
  }
}
