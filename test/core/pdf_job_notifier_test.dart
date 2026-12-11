import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_toolkit/core/di/providers.dart';
import 'package:pdf_toolkit/domain/entities/pdf_job.dart';
import 'package:pdf_toolkit/services/pdf/pdf_job_runner.dart';

void main() {
  test('screen scopes have independent progress and cancellation', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = pdfJobNotifierProvider(Object());
    final second = pdfJobNotifierProvider(Object());
    container.listen(first, (_, _) {});
    container.listen(second, (_, _) {});
    final finish = Completer<void>();

    final firstRun = container.read(first.notifier).execute((reporter) async {
      reporter.update(1, 2, 'first');
      await finish.future;
      return 'first';
    });
    final secondRun = container.read(second.notifier).execute((reporter) async {
      reporter.update(1, 2, 'second');
      await finish.future;
      return 'second';
    });
    expect(container.read(first).message, 'first');
    expect(container.read(second).message, 'second');
    container.read(first.notifier).cancel();
    finish.complete();

    expect(await firstRun, isNull);
    expect(await secondRun, 'second');
    expect(container.read(first).status, PdfJobStatus.cancelled);
    expect(container.read(second).status, PdfJobStatus.success);
  });

  test('execute rethrows unrelated StateErrors', () async {
    final notifier = PdfJobNotifier(PdfJobRunner());
    addTearDown(notifier.dispose);

    await expectLater(
      notifier.execute<String>((_) async => throw StateError('boom')),
      throwsA(isA<StateError>()),
    );
    expect(notifier.state.status, PdfJobStatus.failure);
  });

  test('execute maps cancellation StateError to cancelled', () async {
    final notifier = PdfJobNotifier(PdfJobRunner());
    addTearDown(notifier.dispose);

    final result = await notifier.execute<String>(
      (_) async => throw StateError('cancelled'),
    );

    expect(result, isNull);
    expect(notifier.state.status, PdfJobStatus.cancelled);
  });
}
