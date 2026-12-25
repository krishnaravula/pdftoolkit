import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_toolkit/core/config/resource_limits.dart';
import 'package:pdf_toolkit/core/errors/app_exception.dart';

void main() {
  test('accepts inputs at the PDF size limit', () {
    expect(
      () => ResourceLimits.checkPdfSize(ResourceLimits.maxPdfInputBytes),
      returnsNormally,
    );
  });

  test('rejects oversized PDFs and aggregate inputs', () {
    expect(
      () => ResourceLimits.checkPdfSize(ResourceLimits.maxPdfInputBytes + 1),
      throwsA(isA<FileAccessException>()),
    );
    expect(
      () => ResourceLimits.checkAggregatePdfSize(
        ResourceLimits.maxAggregatePdfInputBytes + 1,
      ),
      throwsA(isA<FileAccessException>()),
    );
  });

  test('rejects excessive pages and render dimensions', () {
    expect(
      () => ResourceLimits.checkPdfPages(ResourceLimits.maxPdfPages + 1),
      throwsA(isA<PdfProcessingException>()),
    );
    expect(
      () => ResourceLimits.checkRenderPixels(5000, 5000),
      throwsA(isA<PdfProcessingException>()),
    );
  });
}
