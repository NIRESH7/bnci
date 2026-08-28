import 'package:file_picker/file_picker.dart';

Future<PlatformFile?> pickAboutMeDocument() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['pdf', 'doc', 'docx'],
    withData: true,
    allowMultiple: false,
  );
  if (result == null || result.files.isEmpty) return null;
  return result.files.first;
}
