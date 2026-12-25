import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores small application secrets in Android Keystore/iOS Keychain-backed
/// secure storage.
class SecureKeyStore {
  SecureKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<List<int>> getOrCreate(String name) async {
    final existing = await _storage.read(key: name);
    if (existing != null && existing.isNotEmpty) {
      return base64Url.decode(existing);
    }

    final key = await AesGcm.with256bits().newSecretKey();
    final bytes = await key.extractBytes();
    await _storage.write(key: name, value: base64UrlEncode(bytes));
    return bytes;
  }
}

typedef SecretKeyLoader = Future<List<int>> Function();

/// AES-256-GCM file storage for sensitive app-private blobs.
class SecureFileStore {
  SecureFileStore({SecretKeyLoader? keyLoader})
    : _keyLoader = keyLoader ?? _loadDefaultKey;

  final SecretKeyLoader _keyLoader;
  static const _header = <int>[0x50, 0x44, 0x46, 0x54, 0x01];

  Future<void> write(File file, List<int> clearBytes) async {
    final keyBytes = await _keyLoader();
    if (keyBytes.length != 32) {
      throw StateError('Secure storage key must be 256 bits.');
    }
    final algorithm = AesGcm.with256bits();
    final box = await algorithm.encrypt(
      clearBytes,
      secretKey: SecretKey(keyBytes),
    );
    await file.writeAsBytes(
      Uint8List.fromList([..._header, ...box.concatenation()]),
      flush: true,
    );
  }

  Future<Uint8List> read(File file) async {
    final encoded = await file.readAsBytes();
    if (encoded.length <= _header.length ||
        !_header.indexed.every((entry) => encoded[entry.$1] == entry.$2)) {
      throw const FormatException('Not an encrypted PDF Tools file.');
    }

    final keyBytes = await _keyLoader();
    if (keyBytes.length != 32) {
      throw StateError('Secure storage key must be 256 bits.');
    }
    final algorithm = AesGcm.with256bits();
    final box = SecretBox.fromConcatenation(
      encoded.sublist(_header.length),
      nonceLength: algorithm.nonceLength,
      macLength: algorithm.macAlgorithm.macLength,
    );
    final bytes = await algorithm.decrypt(box, secretKey: SecretKey(keyBytes));
    return Uint8List.fromList(bytes);
  }

  static Future<List<int>> _loadDefaultKey() {
    return SecureKeyStore().getOrCreate('pdf_toolkit.file_key');
  }
}
