import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<PlatformFile?> pickAboutMeDocument() async {
  final uploadInput = html.FileUploadInputElement()
    ..accept = '.pdf,.doc,.docx'
    ..multiple = false
    ..style.display = 'none';

  html.document.body?.append(uploadInput);

  final completer = Completer<PlatformFile?>();
  StreamSubscription<html.Event>? changeSub;
  var reading = false;
  var settled = false;

  void finish(PlatformFile? value) {
    if (settled) return;
    settled = true;
    changeSub?.cancel();
    uploadInput.remove();
    if (!completer.isCompleted) completer.complete(value);
  }

  changeSub = uploadInput.onChange.listen((_) async {
    reading = true;
    try {
      final files = uploadInput.files;
      if (files == null || files.isEmpty) {
        finish(null);
        return;
      }

      final file = files.first;
      final reader = html.FileReader();
      final loadCompleter = Completer<Object?>();
      reader.onLoad.listen((_) => loadCompleter.complete(reader.result));
      reader.onError.listen((_) => loadCompleter.completeError('read failed'));
      reader.readAsArrayBuffer(file);

      final result = await loadCompleter.future;
      late final Uint8List bytes;
      if (result is ByteBuffer) {
        bytes = result.asUint8List();
      } else if (result is Uint8List) {
        bytes = result;
      } else if (result is List<int>) {
        bytes = Uint8List.fromList(result);
      } else {
        finish(null);
        return;
      }

      finish(
        PlatformFile(
          name: file.name,
          size: bytes.length,
          bytes: bytes,
        ),
      );
    } catch (_) {
      finish(null);
    }
  });

  // Cancel only if the dialog closed with no file and we are not reading.
  html.window.onFocus.listen((_) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!settled && !reading) finish(null);
    });
  });

  uploadInput.click();
  return completer.future;
}
