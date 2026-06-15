import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload un document vers Firebase Storage et retourne son URL de téléchargement.
  ///
  /// Le fichier est stocké sous : uploads/{uid}/requetes/{requeteId}/{fileName}
  /// Le callback [onProgress] reçoit la progression entre 0.0 et 1.0.
  Future<String> uploadDocument({
    required String uid,
    required String requeteId,
    required File file,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final ref = _storage.ref('uploads/$uid/requetes/$requeteId/$fileName');
    final task = ref.putFile(file);

    if (onProgress != null) {
      task.snapshotEvents.listen((snapshot) {
        if (snapshot.totalBytes > 0) {
          onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
        }
      });
    }

    await task;
    return await ref.getDownloadURL();
  }

  /// Supprime un document depuis son URL de téléchargement Firebase Storage.
  Future<void> deleteDocument(String downloadUrl) async {
    final ref = _storage.refFromURL(downloadUrl);
    await ref.delete();
  }
}
