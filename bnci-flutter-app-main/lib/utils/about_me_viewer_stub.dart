import 'dart:typed_data';

Future<void> openBytesInBrowser({
  required Uint8List bytes,
  required String fileName,
}) async {
  throw UnsupportedError('Browser document preview is only available on web');
}
