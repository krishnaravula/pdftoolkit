import 'dart:io';

import '../../core/utils/image_processing.dart';
import '../../domain/entities/scan_page.dart';

class PageEnhancer {
  Future<String> applyEnhancement(
    String inputPath,
    ScanEnhancementMode mode, {
    required String outputPath,
  }) async {
    if (mode == ScanEnhancementMode.color) {
      await File(inputPath).copy(outputPath);
      return outputPath;
    }

    final bytes = await readImageFile(File(inputPath));
    final jpegBytes = await enhanceScanImageInIsolate(bytes, mode);
    await File(outputPath).writeAsBytes(jpegBytes);
    return outputPath;
  }

  Future<List<String>> applyEnhancements(
    List<ScanPage> pages,
    String tempDirectory,
  ) async {
    final outputs = <String>[];
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      final outPath = '$tempDirectory/enhanced_${page.id}.jpg';
      outputs.add(
        await applyEnhancement(
          page.imagePath,
          page.enhancement,
          outputPath: outPath,
        ),
      );
    }
    return outputs;
  }
}
