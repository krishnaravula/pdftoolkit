import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/config/resource_limits.dart';
import 'secure_data_store.dart';

/// Stores an optional reusable signature in app-private storage.
class SignatureStorageService {
  SignatureStorageService({
    Future<Directory> Function()? supportDirectory,
    SecureFileStore? secureFileStore,
  }) : _supportDirectory = supportDirectory ?? getApplicationSupportDirectory,
       _secureFileStore = secureFileStore ?? SecureFileStore();

  final Future<Directory> Function() _supportDirectory;
  final SecureFileStore _secureFileStore;
  static const _signatureName = 'saved_signature.png';

  Future<Uint8List?> loadSignature() async {
    final file = File(await _signaturePath());
    if (!await file.exists()) return null;
    try {
      return await _secureFileStore.read(file);
    } on FormatException {
      // Migrate signatures written before encrypted storage was introduced.
      final clearBytes = await file.readAsBytes();
      await _secureFileStore.write(file, clearBytes);
      return clearBytes;
    }
  }

  Future<void> saveSignature(List<int> pngBytes) async {
    if (pngBytes.length > ResourceLimits.maxSignatureBytes) {
      throw StateError('Signature image is too large to store safely.');
    }
    final path = await _signaturePath();
    final file = File(path);
    await file.parent.create(recursive: true);
    await _secureFileStore.write(file, pngBytes);
  }

  Future<void> deleteSignature() async {
    final file = File(await _signaturePath());
    if (await file.exists()) await file.delete();
  }

  Future<String> _signaturePath() async {
    final root = await _supportDirectory();
    return p.join(root.path, 'PDF Tools', 'signatures', _signatureName);
  }
}
