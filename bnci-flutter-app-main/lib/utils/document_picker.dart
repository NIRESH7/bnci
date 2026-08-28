import 'package:bnci/utils/document_picker_io.dart'
    if (dart.library.html) 'package:bnci/utils/document_picker_web.dart' as impl;
import 'package:file_picker/file_picker.dart';

Future<PlatformFile?> pickAboutMeDocument() => impl.pickAboutMeDocument();
