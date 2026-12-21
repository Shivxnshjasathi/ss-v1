import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(FirebaseStorage.instance);
});

/// Single entry point for Firebase Storage uploads. Paths mirror
/// `storage.rules`; keep the two in sync.
class StorageService {
  StorageService(this._storage);

  final FirebaseStorage _storage;

  static const Map<String, String> _contentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'heic': 'image/heic',
    'gif': 'image/gif',
    'pdf': 'application/pdf',
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
  };

  /// Content type for [path], which the storage rules validate.
  static String contentTypeFor(String path) {
    final dot = path.lastIndexOf('.');
    final ext = dot == -1 ? '' : path.substring(dot + 1).toLowerCase();
    return _contentTypes[ext] ?? 'application/octet-stream';
  }

  /// Uploads [file] to [path] and returns its download URL.
  Future<String> upload(File file, String path) async {
    final ref = _storage.ref().child(path);
    await ref.putFile(
      file,
      SettableMetadata(contentType: contentTypeFor(path)),
    );
    return ref.getDownloadURL();
  }

  static String propertyVaultPath(String propertyId, String fileName) =>
      'property_vault/$propertyId/$fileName';

  /// [kind] is `loans`, `insurance` or `docs`.
  static String serviceRequestPath(String kind, String uid, String fileName) =>
      'service_requests/$kind/$uid/$fileName';

  static String chatMediaPath(String chatId, String fileName) =>
      'chat_media/$chatId/$fileName';
}
