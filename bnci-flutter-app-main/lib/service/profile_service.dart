import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/handlers/api_exception.dart';

class ProfileService extends ApiRoutes {
  Future<Map<String, dynamic>> getProfile({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getProfile,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<dynamic> _buildFilePart(dynamic value, {String fallback = ''}) async {
    if (value == null || value is String) {
      return value ?? fallback;
    }
    if (value is PlatformFile) {
      if (value.bytes != null) {
        return MultipartFile.fromBytes(
          value.bytes!,
          filename: value.name,
        );
      }
      if (value.path != null) {
        return MultipartFile.fromFile(
          value.path!,
          filename: value.name,
        );
      }
    }
    if (value is File) {
      return MultipartFile.fromFile(
        value.path,
        filename: value.path.split('/').last,
      );
    }
    if (kIsWeb) {
      return MultipartFile.fromBytes(
        await value.readAsBytes(),
        filename: value.name,
      );
    }
    return MultipartFile.fromFile(
      value.path,
      filename: value.path.split('/').last,
    );
  }

  Future<Map<String, dynamic>> editProfile({
    required String token,
    required dynamic image,
    dynamic aboutMeDoc,
    required ProfileData profileData,
  }) async {
    final isAboutMeFile = aboutMeDoc != null &&
        aboutMeDoc is! String &&
        (aboutMeDoc is PlatformFile ||
            aboutMeDoc is File ||
            kIsWeb);

    final formDataMap = <String, dynamic>{
      "image": await _buildFilePart(
        image,
        fallback: profileData.image?.toString() ?? '',
      ),
      "name": profileData.name,
      "phoneNumber": profileData.phoneNumber,
      "secondaryPhoneNumber": profileData.secondaryPhoneNumber ?? "",
      "address": profileData.address,
      "dob": profileData.dob,
      "bloodGroup": profileData.bloodGroup,
      "instagramLink": profileData.instagramLink ?? "",
      "youtubeLink": profileData.youtubeLink ?? "",
      "facebookLink": profileData.facebookLink ?? "",
      "designation": profileData.designation,
      "businessAddress": profileData.businessAddress,
      "businessDistrict": profileData.businessDistrict,
      "businessState": profileData.businessState,
      "businessTags": profileData.businessTags,
    };

    if (isAboutMeFile) {
      formDataMap["aboutMeDoc"] = await _buildFilePart(
        aboutMeDoc,
        fallback: profileData.aboutMeDoc ?? '',
      );
    } else {
      formDataMap["aboutMeDoc"] =
          (aboutMeDoc is String ? aboutMeDoc : null) ??
              profileData.aboutMeDoc ??
              '';
    }

    final formData = FormData.fromMap(formDataMap);
    try {
      final response = await dio.post(
        ApiRoutes.editProfile,
        data: formData,
        options: headerWithToken(token),
      );

      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getBusinessTags({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.businessTags,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAccessControl({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.accessControl,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSubscription({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.subscription,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
