import 'package:dio/dio.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/handlers/api_exception.dart';

class AuthService extends ApiRoutes {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.login,
        data: {
          "email": email,
          "password": password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.resetPassword,
        data: {
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final response = await dio.post(
        ApiRoutes.logout,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.changePassword,
        options: headerWithToken(token),
        data: {
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addFcmToken(
      {required String token, required String fcmToken}) async {
    try {
      final response = await dio.post(
        ApiRoutes.addFcmToken,
        options: headerWithToken(token),
        data: {
          "fcmToken": fcmToken,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> googleSignIn({
    required String idToken,
    required String token,
  }) async {
    final Map<String, dynamic> data = {
      'token': idToken,
    };
    try {
      final response = await dio.post(
        ApiRoutes.googleSignIn,
        data: data,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      print("DEBUG: DioException response: ${e.response?.data}");
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> checkIn({
    required String encKey,
    required String token,
  }) async {
    final Map<String, dynamic> data = {
      "encKey": encKey,
      "type": "checkIn",
      'token': token,
    };
    try {
      final response = await dio.post(
        ApiRoutes.checkIn,
        data: data,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      print("DEBUG: DioException response: ${e.response?.data}");
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAttendanceLog({
    required String token,
  }) async {
    final Map<String, dynamic> data = {
      'token': token,
    };
    try {
      final response = await dio.get(
        ApiRoutes.attendanceLog,
        data: data,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      print("DEBUG: DioException response: ${e.response?.data}");
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> markAttendance({
    required String token,
    required String date,
    required List<Map<String, dynamic>> records,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.markAttendance,
        options: headerWithToken(token),
        data: {
          "date": date,
          "records": records,
        },
      );
      return response.data;
    } on DioException catch (e) {
      print("DEBUG: DioException response: ${e.response?.data}");
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
