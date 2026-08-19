import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;

MediaType getMediaType(String filePath) {
  final extension = path.extension(filePath).toLowerCase();
  switch (extension) {
    case '.png':
      return MediaType('image', 'png');
    case '.jpg':
    case '.jpeg':
      return MediaType('image', 'jpeg');
    case '.pdf':
      return MediaType('application', 'pdf');
    default:
      return MediaType('application', 'octet-stream');
  }
}


Future<MultipartFile> convertToMultipartFile(String imagePathOrUrl) async {
  if (imagePathOrUrl.startsWith('http://') ||
      imagePathOrUrl.startsWith('https://')) {
    final response = await Dio().get<List<int>>(
      imagePathOrUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return MultipartFile.fromBytes(
      response.data!,
      filename: imagePathOrUrl.split('/').last,
      contentType: getMediaType(imagePathOrUrl),
    );
  } else {
    return MultipartFile.fromFile(
      imagePathOrUrl,
      filename: imagePathOrUrl.split('/').last,
      contentType: getMediaType(imagePathOrUrl),
    );
  }
}

// Future<List<MultipartFile>> processFiles({
//   required List<String> localFiles,
//   required List<String> serverFilenames,
// }) async {
//   List<MultipartFile> multipartList = [];
//   for (var file in localFiles) {
//     multipartList.add(
//       await MultipartFile.fromFile(
//         file,
//         filename: file.split('/').last,
//         contentType: getMediaType(file),
//       ),
//     );
//   }
//   for (var filename in serverFilenames) {
//     String fullUrl = '${ApiRoutes.baseUrl}/${Keys.images}/$filename';
//     final response = await Dio().get<List<int>>(
//       fullUrl,
//       options: Options(responseType: ResponseType.bytes),
//     );
//     multipartList.add(
//       MultipartFile.fromBytes(
//         response.data!,
//         filename: filename,
//         contentType: getMediaType(filename),
//       ),
//     );
//   }
//   return multipartList;
// }
