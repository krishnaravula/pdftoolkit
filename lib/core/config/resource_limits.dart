import '../errors/app_exception.dart';

/// Central safety budgets for files and in-memory PDF/image operations.
///
/// These limits are deliberately conservative for a mobile, offline app. They
/// prevent malformed or unexpectedly large inputs from exhausting storage or
/// memory while keeping ordinary document workflows unchanged.
class ResourceLimits {
  ResourceLimits._();

  static const maxPdfInputBytes = 100 * 1024 * 1024;
  static const maxAggregatePdfInputBytes = 250 * 1024 * 1024;
  static const maxPdfPages = 500;
  static const maxMergeInputs = 50;
  static const maxMergePages = 500;
  static const maxOrganizePages = 500;
  static const maxImageInputs = 50;
  static const maxAggregateImageInputBytes = 120 * 1024 * 1024;
  static const maxImageInputBytes = 24 * 1024 * 1024;
  static const maxImageInputPixels = 16 * 1000 * 1000;
  static const maxPageRenderPixels = 16 * 1000 * 1000;
  static const maxSignatureBytes = 8 * 1024 * 1024;

  static void checkPdfSize(int bytes) {
    if (bytes > maxPdfInputBytes) {
      throw const FileAccessException('Choose a PDF smaller than 100 MiB.');
    }
  }

  static void checkAggregatePdfSize(int bytes) {
    if (bytes > maxAggregatePdfInputBytes) {
      throw const FileAccessException(
        'The selected PDFs are too large to process together (max 250 MiB).',
      );
    }
  }

  static void checkPdfPages(int pages) {
    if (pages > maxPdfPages) {
      throw const PdfProcessingException(
        'This PDF has too many pages to process safely (max 500).',
      );
    }
  }

  static void checkAggregateImageSize(int bytes) {
    if (bytes > maxAggregateImageInputBytes) {
      throw const FileAccessException(
        'The selected images are too large to process together (max 120 MiB).',
      );
    }
  }

  static void checkRenderPixels(double width, double height) {
    if (width <= 0 || height <= 0 || width * height > maxPageRenderPixels) {
      throw const PdfProcessingException(
        'This page is too large to render safely.',
      );
    }
  }
}
