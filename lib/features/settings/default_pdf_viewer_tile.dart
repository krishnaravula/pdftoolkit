import 'package:material_ui/material_ui.dart';

class DefaultPdfViewerTile extends StatelessWidget {
  const DefaultPdfViewerTile({super.key, required this.onOpenAppInfo});

  final Future<void> Function() onOpenAppInfo;

  Future<void> _showGuide(BuildContext context) async {
    final openAppInfo = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set your default PDF viewer'),
        scrollable: true,
        content: const Text(
          '1. Open a downloaded PDF in your Files app.\n\n'
          '2. If asked which app to use, select PDF Tools and tap Always '
          'if available.\n\n'
          '3. If another viewer opens automatically, go to Android Settings '
          '> Apps > that viewer > Open by default and clear its defaults '
          'if available. Then try opening the PDF again.\n\n'
          'Some file managers use their own viewer or offer only Open with. '
          'Android controls whether a permanent choice is available. '
          'Verified links are for websites, not PDF files.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('PDF Tools app info'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (openAppInfo == true && context.mounted) {
      await onOpenAppInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.picture_as_pdf_outlined),
      title: const Text('Open PDFs by default'),
      subtitle: const Text('Learn how to choose PDF Tools in Android Files.'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showGuide(context),
    );
  }
}
