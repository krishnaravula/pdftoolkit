import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_toolkit/features/settings/default_pdf_viewer_tile.dart';

void main() {
  testWidgets('Default PDF viewer tile explains file associations first', (
    tester,
  ) async {
    var appInfoOpened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DefaultPdfViewerTile(
            onOpenAppInfo: () async {
              appInfoOpened++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open PDFs by default'));
    await tester.pumpAndSettle();

    expect(find.text('Set your default PDF viewer'), findsOneWidget);
    expect(find.textContaining('tap Always'), findsOneWidget);
    expect(find.textContaining('clear its defaults'), findsOneWidget);
    expect(find.textContaining('Verified links'), findsOneWidget);
    expect(appInfoOpened, 0);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Set your default PDF viewer'), findsNothing);
    expect(appInfoOpened, 0);

    await tester.tap(find.text('Open PDFs by default'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PDF Tools app info'));
    await tester.pumpAndSettle();

    expect(appInfoOpened, 1);
    expect(find.text('Set your default PDF viewer'), findsNothing);
  });
}
