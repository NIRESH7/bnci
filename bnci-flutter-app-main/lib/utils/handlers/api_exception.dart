import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/strings.dart';
import 'package:bnci/utils/handlers/app_exceptions.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class ExceptionHandler {
  static String? _readApiMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final direct = data['message'];
      if (direct is String && direct.trim().isNotEmpty) return direct;

      final error = data['error'];
      if (error is Map<String, dynamic>) {
        final errMsg = error['message'];
        if (errMsg is String && errMsg.trim().isNotEmpty) return errMsg;
      }

      final payload = data['data'];
      if (payload is String && payload.trim().isNotEmpty) return payload;
    }
    return null;
  }

  static AppException handleApiException(
    DioException e,
  ) {
    if (e.error.runtimeType == SocketException) {
      throw DataFetchException('No Internet');
    } else if (e.response?.statusCode == 400) {
      String? type;
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final error = data['error'];
        if (error is Map<String, dynamic>) {
          final t = error['type'];
          if (t is String) type = t;
        }
      }
      String? message = _readApiMessage(e.response?.data);
      if (type == Strings.unauthorizedException ||
          message == Strings.unauthorized) {
        // SessionManager.clearSession();
        message = Strings.tokenExpired;
      }

      throw BadRequestException(message ?? 'Bad Request');
    } else if (e.response?.statusCode == 403) {
      final message = _readApiMessage(e.response?.data);
      throw BadRequestException(message ?? 'Access denied');
    } else if (e.response?.statusCode == 401) {
      throw UnauthorizedException();
    } else if (e.response?.statusCode == 429) {
      throw TooManyRequestsException();
    } else if (e.response?.statusCode == 500) {
      throw InternalErrorException();
    } else {
      throw UnknownErrorException();
    }
  }

  static void handleUiException({
    required BuildContext context,
    required Status status,
    required String? message,
    bool? showDataNotFound,
    void Function()? onServerError,
  }) {
    if (status == Status.ERROR) {
      if (onServerError != null) {
        onServerError();
      }
      if ((message?.contains(Strings.unauthorizedException) ?? false) ||
          (message?.contains(Strings.tokenExpired) ?? false)) {
        CustomToast.show(
          context,
          title: message ?? 'Token Expired',
          isError: true,
        );
        context.goNamed(AppRoutes.login);
      } else if (message == Strings.noInternet) {
        //TODO: Design No internet page
        // context.goNamed(noInternetRoute);
        CustomToast.show(
          context,
          title: message ?? 'No Internet',
          isError: true,
        );
      } else if (showDataNotFound ?? true) {
        CustomToast.show(
          context,
          title: message ?? 'Unknown Error',
          isError: true,
        );
      }
    }
  }
}
