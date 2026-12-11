import 'package:flutter/cupertino.dart';
import 'package:bnci/model/attendance_monitor_model.dart';
import 'package:bnci/service/attendance_monitor_service.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/strings.dart';
import 'package:bnci/utils/handlers/api_response.dart';
import 'package:bnci/utils/storage/session_manager.dart';

class AttendanceMonitorController extends ChangeNotifier {
  final AttendanceMonitorService _service = AttendanceMonitorService();

  ApiResponse<List<AttendanceMonitorChapter>> _chapters =
      ApiResponse.initial(Strings.noDataFound);
  ApiResponse<List<AttendanceMonitorChapter>> get chapters => _chapters;

  ApiResponse<AttendanceMonitorRoster> _roster =
      ApiResponse.initial(Strings.noDataFound);
  ApiResponse<AttendanceMonitorRoster> get roster => _roster;

  Future<ApiResponse<List<AttendanceMonitorChapter>>> fetchChapters() async {
    _chapters = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await _service.getChapters(token: token);
      final data = response[Keys.data] ?? response;
      final list = (data['chapters'] as List? ?? [])
          .map((e) => AttendanceMonitorChapter.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList();
      _chapters = ApiResponse.completed(list);
    } catch (e) {
      _chapters = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _chapters;
  }

  Future<ApiResponse<AttendanceMonitorRoster>> fetchRoster({
    required int chapterId,
    String? date,
  }) async {
    _roster = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await _service.getRoster(
        token: token,
        chapterId: chapterId,
        date: date,
      );
      final data = response[Keys.data] ?? response;
      _roster = ApiResponse.completed(
        AttendanceMonitorRoster.fromJson(Map<String, dynamic>.from(data as Map)),
      );
    } catch (e) {
      _roster = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _roster;
  }

  Future<ApiResponse> markAttendance({
    required int chapterId,
    required String date,
    required int memberId,
    required String status,
    Map<String, String>? substitute,
  }) async {
    try {
      final token = SessionManager.getToken() ?? '';
      final record = <String, dynamic>{
        'memberId': memberId,
        'attendingStatus': status,
      };
      if (substitute != null) {
        record['substitute'] = substitute;
      }
      final response = await _service.markAttendance(
        token: token,
        chapterId: chapterId,
        date: date,
        records: [record],
      );
      final data = response[Keys.data];
      if (data is Map<String, dynamic>) {
        return ApiResponse.completed(data);
      }
      return ApiResponse.completed(response);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse> markAttendanceRecords({
    required int chapterId,
    required String date,
    required List<Map<String, dynamic>> records,
  }) async {
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await _service.markAttendance(
        token: token,
        chapterId: chapterId,
        date: date,
        records: records,
      );
      final data = response[Keys.data];
      if (data is Map<String, dynamic>) {
        return ApiResponse.completed(data);
      }
      return ApiResponse.completed(response);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }
}
