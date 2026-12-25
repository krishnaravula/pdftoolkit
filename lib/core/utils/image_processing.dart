import 'dart:io' show File;
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../domain/entities/scan_page.dart';
import '../errors/app_exception.dart';
import '../config/resource_limits.dart';

const maxImageInputBytes = ResourceLimits.maxImageInputBytes;
const maxImageInputPixels = ResourceLimits.maxImageInputPixels;

Future<Uint8List> readImageFile(File file) => readImageBytes(file.openRead());

Future<Uint8List> readImageBytes(Stream<List<int>> chunks) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in chunks) {
    _checkImageByteLength(bytes.length + chunk.length);
    bytes.add(chunk);
  }
  return bytes.takeBytes();
}

void _checkImageByteLength(int length) {
  if (length > maxImageInputBytes) {
    throw const FileAccessException('Choose an image smaller than 24 MiB.');
  }
}

T _withImageLimits<T>(Uint8List bytes, T Function() decode) {
  _checkImageByteLength(bytes.length);
  final previousLimit = img.Decoder.defaultMaxPixels;
  // Decoder construction and use are synchronous within this isolate.
  img.Decoder.defaultMaxPixels = maxImageInputPixels;
  try {
    return decode();
  } on img.ImageException {
    throw _invalidImage();
  } finally {
    img.Decoder.defaultMaxPixels = previousLimit;
  }
}

img.Image _decodeImage(Uint8List bytes) => _withImageLimits(bytes, () {
  final image = img.decodeImage(bytes, frame: 0);
  if (image == null) throw _invalidImage();
  return image;
});

FileAccessException _invalidImage() => const FileAccessException(
  'This image could not be read. Use a supported image up to 16 megapixels.',
);

/// Checks the scan before passing its bytes to the crop widget's decoder.
Future<void> validateScanImageInIsolate(Uint8List bytes) =>
    compute(_validateScanImage, bytes);

void _validateScanImage(Uint8List bytes) => _withImageLimits(bytes, () {
  final info = img.findDecoderForData(bytes)?.startDecode(bytes);
  if (info == null ||
      info.width <= 0 ||
      info.height <= 0 ||
      info.width > maxImageInputPixels ~/ info.height) {
    throw _invalidImage();
  }
});

Future<Uint8List> enhanceScanImageInIsolate(
  Uint8List bytes,
  ScanEnhancementMode mode,
) => compute(_enhanceScanImage, (bytes, mode));

Uint8List _enhanceScanImage((Uint8List, ScanEnhancementMode) args) {
  final image = _decodeImage(args.$1);
  final processed = switch (args.$2) {
    ScanEnhancementMode.grayscale => img.grayscale(image),
    ScanEnhancementMode.blackAndWhite => img.luminanceThreshold(
      img.grayscale(image),
      threshold: 0.5,
    ),
    ScanEnhancementMode.color => image,
  };
  return encodeJpegFromImageBytes(processed, 90);
}

/// Top-level functions for [compute] — must be top-level or static.

Uint8List encodeJpegFromImageBytes(img.Image image, int quality) {
  return Uint8List.fromList(img.encodeJpg(image, quality: quality));
}

class ImageDimensions {
  const ImageDimensions({required this.width, required this.height});

  final double width;
  final double height;
}

Future<Uint8List> encodeJpegFromImageInIsolate(
  img.Image image, {
  int quality = 90,
}) {
  return compute(
    _encodeJpegFromImageWorker,
    _EncodeJpegFromImageArgs(image, quality),
  );
}

Future<ImageToPdfPayload> prepareImageForPdfInIsolate(
  Uint8List bytes, {
  int jpegQuality = 85,
  int maxDimension = 2000,
}) {
  return compute(
    _prepareImageForPdfWorker,
    _PrepareImageForPdfArgs(bytes, jpegQuality, maxDimension),
  );
}

ImageToPdfPayload _prepareImageForPdfWorker(_PrepareImageForPdfArgs args) {
  var image = _decodeImage(args.bytes);

  if (image.width > args.maxDimension || image.height > args.maxDimension) {
    image = img.copyResize(
      image,
      width: image.width > image.height ? args.maxDimension : null,
      height: image.height >= image.width ? args.maxDimension : null,
      interpolation: img.Interpolation.linear,
    );
  }

  return ImageToPdfPayload(
    jpegBytes: Uint8List.fromList(img.encodeJpg(image, quality: args.quality)),
    width: image.width.toDouble(),
    height: image.height.toDouble(),
  );
}

Future<Uint8List> normalizeSignatureImageInIsolate(
  Uint8List bytes, {
  int maxDimension = 1600,
}) {
  return compute(
    _normalizeSignatureImageWorker,
    _NormalizeImageArgs(bytes, maxDimension),
  );
}

Uint8List _normalizeSignatureImageWorker(_NormalizeImageArgs args) {
  var image = _decodeImage(args.bytes);
  if (image.width > args.maxDimension || image.height > args.maxDimension) {
    image = img.copyResize(
      image,
      width: image.width > image.height ? args.maxDimension : null,
      height: image.height >= image.width ? args.maxDimension : null,
      interpolation: img.Interpolation.linear,
    );
  }
  return Uint8List.fromList(img.encodePng(image));
}

class ImageToPdfPayload {
  const ImageToPdfPayload({
    required this.jpegBytes,
    required this.width,
    required this.height,
  });

  final Uint8List jpegBytes;
  final double width;
  final double height;
}

Uint8List _encodeJpegFromImageWorker(_EncodeJpegFromImageArgs args) {
  return encodeJpegFromImageBytes(args.image, args.quality);
}

class _EncodeJpegFromImageArgs {
  const _EncodeJpegFromImageArgs(this.image, this.quality);

  final img.Image image;
  final int quality;
}

class _PrepareImageForPdfArgs {
  const _PrepareImageForPdfArgs(this.bytes, this.quality, this.maxDimension);

  final Uint8List bytes;
  final int quality;
  final int maxDimension;
}

class _NormalizeImageArgs {
  const _NormalizeImageArgs(this.bytes, this.maxDimension);

  final Uint8List bytes;
  final int maxDimension;
}
