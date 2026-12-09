import 'package:sembast/sembast.dart';

import 'db_factory_stub.dart'
    if (dart.library.io) 'db_factory_io.dart'
    if (dart.library.js_interop) 'db_factory_web.dart';
import 'firestore_json.dart';

/// One cached document read back from the local database.
class CachedDoc {
  const CachedDoc(this.id, this.data);

  final String id;
  final Map<String, dynamic> data;
}

/// A tiny offline cache used as the first paint for every Firestore list.
///
/// It stores the *raw* Firestore maps (with timestamps encoded) so the models
/// can rebuild themselves with the same `fromMap` constructors used online.
/// Every call is best-effort: a broken cache must never break the app, so
/// failures are swallowed and reported through [lastError].
class LocalDb {
  LocalDb._();

  static final LocalDb instance = LocalDb._();

  Database? _db;
  Future<Database>? _opening;
  Object? lastError;

  Future<Database> _database() {
    final existing = _db;
    if (existing != null) return Future.value(existing);
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    try {
      final db = await openLocalDatabase();
      _db = db;
      return db;
    } catch (error) {
      lastError = error;
      rethrow;
    } finally {
      _opening = null;
    }
  }

  StoreRef<String, Map<String, dynamic>> _store(String name) {
    return stringMapStoreFactory.store(name);
  }

  Future<void> put(String store, String id, Map<String, dynamic> data) async {
    try {
      final db = await _database();
      await _store(store).record(id).put(db, encodeFirestoreMap(data));
    } catch (error) {
      lastError = error;
    }
  }

  /// Replaces a whole collection with [items] keyed by document id.
  Future<void> replaceAll(
    String store,
    Map<String, Map<String, dynamic>> items,
  ) async {
    try {
      final db = await _database();
      final ref = _store(store);
      await db.transaction((txn) async {
        await ref.delete(txn);
        for (final entry in items.entries) {
          await ref
              .record(entry.key)
              .put(txn, encodeFirestoreMap(entry.value));
        }
      });
    } catch (error) {
      lastError = error;
    }
  }

  Future<void> delete(String store, String id) async {
    try {
      final db = await _database();
      await _store(store).record(id).delete(db);
    } catch (error) {
      lastError = error;
    }
  }

  Future<void> clear(String store) async {
    try {
      final db = await _database();
      await _store(store).delete(db);
    } catch (error) {
      lastError = error;
    }
  }

  Future<List<CachedDoc>> readAll(String store, {String? orderBy}) async {
    try {
      final db = await _database();
      final found = await _store(store).find(
        db,
        finder: orderBy == null
            ? null
            : Finder(sortOrders: [SortOrder(orderBy)]),
      );
      return found
          .map(
            (record) => CachedDoc(
              record.key,
              decodeFirestoreMap(record.value),
            ),
          )
          .toList();
    } catch (error) {
      lastError = error;
      return const [];
    }
  }

  Future<CachedDoc?> readOne(String store, String id) async {
    try {
      final db = await _database();
      final data = await _store(store).record(id).get(db);
      if (data == null) return null;
      return CachedDoc(id, decodeFirestoreMap(data));
    } catch (error) {
      lastError = error;
      return null;
    }
  }

  /// Removes cached documents that no longer exist remotely.
  Future<void> retainOnly(String store, Set<String> ids) async {
    try {
      final db = await _database();
      final ref = _store(store);
      final keys = await ref.findKeys(db);
      await db.transaction((txn) async {
        for (final key in keys) {
          if (!ids.contains(key)) {
            await ref.record(key).delete(txn);
          }
        }
      });
    } catch (error) {
      lastError = error;
    }
  }
}

/// Store names, kept in one place to avoid typos.
class LocalStores {
  LocalStores._();

  static const tags = 'tags';
  static const posts = 'posts';
  static const chats = 'chats';
  static const notifications = 'notifications';

  static String tagsFor(String ownerId) => '${tags}_$ownerId';
  static String chatsFor(String uid) => '${chats}_$uid';
  static String notificationsFor(String uid) => '${notifications}_$uid';
  static String messages(String chatId) => 'messages_$chatId';
}
