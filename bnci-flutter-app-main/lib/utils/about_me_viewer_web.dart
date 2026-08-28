import 'dart:html' as html;
import 'dart:typed_data';

Future<void> openBytesInBrowser({
  required Uint8List bytes,
  required String fileName,
}) async {
  final lower = fileName.toLowerCase();
  final mime = lower.endsWith('.pdf')
      ? 'application/pdf'
      : lower.endsWith('.docx')
          ? 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
          : lower.endsWith('.doc')
              ? 'application/msword'
              : 'application/octet-stream';

  final blob = html.Blob([bytes], mime);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.window.open(url, '_blank');
  // Keep the blob URL alive briefly so the new tab can load it.
  Future<void>.delayed(const Duration(minutes: 2), () {
    html.Url.revokeObjectUrl(url);
  });
}
