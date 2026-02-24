import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a file under the current user's directory and returns the download URL.
  Future<String?> uploadFile(File file, String userId) async {
    final ref = _storage.ref().child('users/$userId/${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  /// Deletes a file by storage path
  Future<void> deleteFile(String path) async {
    final ref = _storage.refFromURL(path);
    await ref.delete();
  }
}
