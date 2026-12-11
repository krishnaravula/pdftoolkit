import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_toolkit/core/errors/app_exception.dart';
import 'package:pdf_toolkit/core/utils/image_processing.dart';
import 'package:pdf_toolkit/domain/entities/scan_page.dart';

void main() {
  test('stops reading when the input exceeds the byte limit', () async {
    var readPastLimit = false;
    Stream<List<int>> input() async* {
      yield Uint8List(maxImageInputBytes);
      yield [0];
      readPastLimit = true;
      yield [0];
    }

    await expectLater(
      readImageBytes(input()),
      throwsA(isA<FileAccessException>()),
    );
    expect(readPastLimit, isFalse);
  });

  test('rejects dimensions over the pixel limit before decoding', () async {
    // Use a valid, compressed grayscale PNG so corruption or the byte limit
    // cannot account for the rejection.
    final bytes = img.encodePng(
      img.Image(width: 4001, height: 4000, numChannels: 1),
      level: 1,
    );
    expect(bytes.length, lessThan(maxImageInputBytes));
    final rejected = throwsA(isA<FileAccessException>());
    await expectLater(prepareImageForPdfInIsolate(bytes), rejected);
    await expectLater(normalizeSignatureImageInIsolate(bytes), rejected);
    await expectLater(
      enhanceScanImageInIsolate(bytes, ScanEnhancementMode.grayscale),
      rejected,
    );
    await expectLater(validateScanImageInIsolate(bytes), rejected);
  });

  test('accepts and resizes a supported image within the limits', () async {
    final bytes = img.encodePng(img.Image(width: 12, height: 8));
    final result = await prepareImageForPdfInIsolate(bytes, maxDimension: 6);
    expect(result.width, 6);
    expect(result.height, 4);
    expect(img.decodeJpg(result.jpegBytes), isNotNull);
  });
}
