import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The only media service: uploads to the private Supabase `foundly-media`
/// bucket and returns storage **paths** (never URLs) so Firestore keeps no
/// expiring links.
class SupabaseStorageService {
  /// Shared instance: the service is stateless apart from the Supabase client.
  static final SupabaseStorageService instance = SupabaseStorageService();

  static const String bucketName = 'foundly-media';

  SupabaseClient get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      throw StateError('Media storage is not available right now.');
    }
  }

  /// Uploads [fileBytes] into the current user's folder and returns the
  /// **storage path** (not a URL) to save in Firestore.
  Future<String> uploadFile(
    Uint8List fileBytes,
    String fileName, {
    String? contentType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    final filePath =
        '${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$fileName';

    await _client.storage
        .from(bucketName)
        .uploadBinary(
          filePath,
          fileBytes,
          fileOptions: FileOptions(
            contentType: contentType ?? _guessContentType(fileName),
          ),
        );

    return filePath;
  }

  /// Short-lived signed URL for a private object. Call this when displaying a
  /// picture; never persist the result.
  Future<String> getFileUrl(String filePath) async {
    return await _client.storage
        .from(bucketName)
        .createSignedUrl(filePath, 3600);
  }

  Future<void> deleteFile(String filePath) async {
    await _client.storage.from(bucketName).remove([filePath]);
  }

  /// Deletes [filePath] without failing the caller.
  ///
  /// Missing objects, offline devices, legacy full URLs and ownership errors
  /// must never prevent a Firestore document from being deleted.
  Future<void> deleteFileQuietly(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      // Stored by an older build as a full URL: nothing to delete by path.
      return;
    }
    try {
      await deleteFile(filePath);
    } catch (_) {
      // Best effort only.
    }
  }

  static String _guessContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
