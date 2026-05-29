import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show debugPrint;

class StorageService {
  StorageService([FirebaseStorage? storage])
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  static const String profileFolder = 'profile_photos';

  Reference _profileRef(String uid) {
    return _storage.ref().child('$profileFolder/$uid.jpg');
  }

  Future<String> uploadProfilePhoto(String uid, Uint8List bytes) async {
    final ref = _profileRef(uid);
    final path = '$profileFolder/$uid.jpg';
    debugPrint('[ProfilePhoto][Storage] upload start uid=$uid bytes=${bytes.length} path=$path');
    try {
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await ref.getDownloadURL();
      debugPrint('[ProfilePhoto][Storage] upload success path=$path');
      debugPrint('[ProfilePhoto][Storage] download URL: $url');
      return url;
    } catch (e, st) {
      debugPrint('[ProfilePhoto][Storage] upload ERROR: $e');
      debugPrint('[ProfilePhoto][Storage] stack: $st');
      rethrow;
    }
  }

  Future<void> deleteProfilePhoto(String uid) async {
    try {
      await _profileRef(uid).delete();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return;
      rethrow;
    }
  }
}
