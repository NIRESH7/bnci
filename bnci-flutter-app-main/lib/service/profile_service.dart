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

  Future<Map<String, dynamic>> editProfile({
    required String token,
    required dynamic image,
    required ProfileData profileData,
  }) async {
    final formDataMap = {
      "image": (image == null || image is String)
          ? (image ?? "")
          : kIsWeb
              ? MultipartFile.fromBytes(
                  await image.readAsBytes(),
                  filename: image.name,
                )
              : await MultipartFile.fromFile(
                  image.path,
                  filename: image.path.split('/').last,
                ),
      "name": profileData.name,
      "phoneNumber": profileData.phoneNumber,
      "address": profileData.address,
      "dob": profileData.dob,
      "bloodGroup": profileData.bloodGroup,
      "designation": profileData.designation,
      "businessAddress": profileData.businessAddress,
      "businessDistrict": profileData.businessDistrict,
      "businessState": profileData.businessState,
      "businessTags": profileData.businessTags,
    };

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
