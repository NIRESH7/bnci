import 'package:dio/dio.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/handlers/api_exception.dart';

class AttendanceMonitorService extends ApiRoutes {
  Future<Map<String, dynamic>> getChapters({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.attendanceMonitorChapters,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getRoster({
    required String token,
    required int chapterId,
    String? date,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.attendanceMonitorRoster(chapterId),
        queryParameters: date != null ? {'date': date} : null,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> markAttendance({
    required String token,
    required int chapterId,
    required String date,
    required List<Map<String, dynamic>> records,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.attendanceMonitorMarkAttendance,
        options: headerWithToken(token),
        data: {
          'chapterId': chapterId,
          'date': date,
          'records': records,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
