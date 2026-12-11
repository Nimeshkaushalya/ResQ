import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Handles private, access-controlled uploads for confidential identity and
/// professional verification documents (NIC, licenses, certificates).
class SecureStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a confidential verification file under `verification_docs/{uid}/`
  /// and returns the private Firebase Storage path (never a public URL).
  Future<String> uploadVerificationDocument({
    required String uid,
    required String docType,
    required File file,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = 'verification_docs/$uid/${docType}_$timestamp.jpg';
    final ref = _storage.ref().child(path);
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return path;
  }

  /// Resolves either a private Firebase Storage path (`verification_docs/...`)
  /// or a legacy `https://` URL into a displayable URL for authorized viewers.
  Future<String> resolveDocumentUrl(String pathOrUrl) async {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    return _storage.ref().child(pathOrUrl).getDownloadURL();
  }
}
