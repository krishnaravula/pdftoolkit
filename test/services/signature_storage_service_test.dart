import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_toolkit/services/storage/signature_storage_service.dart';
import 'package:pdf_toolkit/services/storage/secure_data_store.dart';

void main() {
  test('saved signature can be loaded and deleted', () async {
    final directory = Directory.systemTemp.createTempSync('saved_signature');
    addTearDown(() => directory.deleteSync(recursive: true));
    final storage = SignatureStorageService(
      supportDirectory: () async => directory,
      secureFileStore: SecureFileStore(
        keyLoader: () async => List<int>.filled(32, 7),
      ),
    );
    const bytes = [137, 80, 78, 71, 1, 2, 3];

    expect(await storage.loadSignature(), isNull);
    await storage.saveSignature(bytes);
    expect(await storage.loadSignature(), bytes);
    await storage.deleteSignature();
    expect(await storage.loadSignature(), isNull);
  });

  test('does not leave the reusable signature as plaintext', () async {
    final directory = Directory.systemTemp.createTempSync(
      'encrypted_signature',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    final storage = SignatureStorageService(
      supportDirectory: () async => directory,
      secureFileStore: SecureFileStore(
        keyLoader: () async => List<int>.filled(32, 9),
      ),
    );
    const bytes = [137, 80, 78, 71, 1, 2, 3];

    await storage.saveSignature(bytes);
    final stored = await File(
      '${directory.path}/PDF Tools/signatures/saved_signature.png',
    ).readAsBytes();
    expect(stored, isNot(bytes));
    expect(await storage.loadSignature(), bytes);
  });
}
