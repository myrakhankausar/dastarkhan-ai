import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'app_runtime.dart';

class StorageService {
  static const Duration _uploadTimeout = Duration(seconds: 2);

  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String?> uploadScanImage({
    required Uint8List bytes,
    required String uid,
    required String scanId,
    required String extension,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) return null;

    final sanitizedExtension = extension.isEmpty ? 'jpg' : extension;
    final ref = _storage.ref().child(
          'users/$uid/scans/$scanId.$sanitizedExtension',
        );

    final metadata = SettableMetadata(
      contentType: 'image/${sanitizedExtension.toLowerCase()}',
    );

    try {
      await ref.putData(bytes, metadata).timeout(_uploadTimeout);
      return await ref.getDownloadURL().timeout(_uploadTimeout);
    } catch (e) {
      debugPrint('SCAN_UPLOAD_SKIPPED');
      debugPrint('Scan upload error: $e');
      return null;
    }
  }

  Future<String?> uploadUserAvatar({
    required Uint8List bytes,
    required String uid,
    required String extension,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) return null;

    final sanitizedExtension = extension.isEmpty ? 'jpg' : extension;
    final ref = _storage.ref().child(
          'users/$uid/profile/avatar.$sanitizedExtension',
        );

    final metadata = SettableMetadata(
      contentType: 'image/${sanitizedExtension.toLowerCase()}',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<void> deleteByUrl(String? url) async {
    if (!AppRuntime.isFirebaseEnabled || url == null || url.isEmpty) return;
    await _storage.refFromURL(url).delete();
  }
}
