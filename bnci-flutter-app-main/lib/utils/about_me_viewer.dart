import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

import 'package:bnci/utils/about_me_viewer_stub.dart'
    if (dart.library.html) 'package:bnci/utils/about_me_viewer_web.dart'
    as web_view;

String resolveAboutMeUrl(String? pathOrUrl) {
  final value = (pathOrUrl ?? '').trim();
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  final base = ApiRoutes.baseUrl.endsWith('/')
      ? ApiRoutes.baseUrl.substring(0, ApiRoutes.baseUrl.length - 1)
      : ApiRoutes.baseUrl;
  final path = value.startsWith('/') ? value : '/$value';
  return '$base$path';
}

Future<void> viewAboutMeDocument({
  required BuildContext context,
  String? savedPath,
  PlatformFile? pickedFile,
  String? localPath,
}) async {
  try {
    if (pickedFile != null && pickedFile.bytes != null && pickedFile.bytes!.isNotEmpty) {
      if (kIsWeb) {
        await web_view.openBytesInBrowser(
          bytes: pickedFile.bytes!,
          fileName: pickedFile.name,
        );
        return;
      }
      if (pickedFile.path != null && pickedFile.path!.isNotEmpty) {
        final uri = Uri.file(pickedFile.path!);
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok && context.mounted) {
          CustomToast.show(context, title: 'Unable to open document');
        }
        return;
      }
    }

    if (localPath != null && localPath.trim().isNotEmpty) {
      final uri = Uri.file(localPath);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        CustomToast.show(context, title: 'Unable to open document');
      }
      return;
    }

    final url = resolveAboutMeUrl(savedPath);
    if (url.isEmpty) {
      if (context.mounted) {
        CustomToast.show(context, title: 'No document available');
      }
      return;
    }

    final uri = Uri.parse(url);
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: kIsWeb ? '_blank' : null,
    );
    if (!ok && context.mounted) {
      CustomToast.show(context, title: 'Unable to open document');
    }
  } catch (e) {
    debugPrint('viewAboutMeDocument error: $e');
    if (context.mounted) {
      CustomToast.show(context, title: 'Unable to open document');
    }
  }
}

Future<void> openPdfBytesOnWeb({
  required Uint8List bytes,
  required String fileName,
}) =>
    web_view.openBytesInBrowser(bytes: bytes, fileName: fileName);
