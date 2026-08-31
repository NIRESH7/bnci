import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:bnci/utils/constants/keys.dart';

abstract class ApiRoutes {
  static final BaseOptions options = BaseOptions(
    baseUrl: baseUrl,
    contentType: 'application/json',
    headers: {
      'X-Tunnel-Skip-Anti-Phishing-Threshold': 'true',
    },
  );

  final Dio dio;

  ApiRoutes()
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            contentType: 'application/json',
            headers: {
              'X-Tunnel-Skip-Anti-Phishing-Threshold': 'true',
            },
          ),
        ) {
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
        ),
      );
    }
  }

  Options headerWithToken(String token) {
    return Options(headers: {Keys.memberToken: token});
  }

  /// Live production API + live DB (api_login) — default for all builds.
  static const String prodHost = 'https://api.login.bnciconnect.com';

  /// Flutter web / desktop / iOS simulator on the same Mac as the local backend.
  static const String localDevHost = 'http://localhost:3025';

  /// Mac LAN IP — physical phone on same Wi‑Fi. Run `ipconfig getifaddr en0` if this changes.
  static const String devHost = 'http://192.168.1.22:3025';

  /// Android emulator only (maps host machine localhost).
  static const String androidEmulatorHost = 'http://10.0.2.2:3025';

  /// Override at build/run time (optional):
  /// flutter run --dart-define=API_BASE_URL=https://api.login.bnciconnect.com
  /// flutter run --dart-define=API_BASE_URL=http://localhost:3025
  /// flutter run --dart-define=USE_LOCAL_API=true   (local backend)
  static const String apiBaseUrlOverride =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  /// Debug builds use LIVE API + LIVE DB by default.
  /// For local backend: flutter run --dart-define=USE_LOCAL_API=true
  static const bool useLocalApiInDebug =
      bool.fromEnvironment('USE_LOCAL_API', defaultValue: false);

  static String get baseUrl {
    if (apiBaseUrlOverride.isNotEmpty) {
      return apiBaseUrlOverride;
    }
    if (kDebugMode && useLocalApiInDebug) {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        return androidEmulatorHost;
      }
      return localDevHost;
    }
    return prodHost;
  }

  static const String googleSignIn = '/user/auth/googlelogin';
  static const String login = '/member/auth/login';
  static const String resetPassword = '/member/auth/resetPassword';
  static const String logout = '/member/auth/logout';
  static const String changePassword = '/member/changePassword';
  static const String addFcmToken = '/member/addFcmToken';
  static const String getProfile = '/member/profile';
  static const String accessControl = '/member/access-control';
  static const String editProfile = '/member/editMember';
  static const String home = '/member/home';
  static const String slipStats = '/member/slipStats';
  static const String addConnection = '/member/addConnection';
  static const String getAllConnection = '/member/viewAllConnection';
  static const String getAllMembers = '/member/getAllMembers';
  static const String getStatusConnection = '/member/viewOnConnectionStatus';
  static const String addMeetups = '/member/addMeetups';
  static const String getAllMeetups = '/member/viewMeetups';
  static const String addVisitor = '/member/addVisitor';
  static const String subscription = '/member/subscription';
  static const String getVisitors = '/member/getVisitors';
  static const String editVisitor = '/member/editVisitor';
  static const String deleteVisitor = '/member/deleteVisitor';
  static const String addSubstitute = '/member/addSubstitute';
  static const String getSubstitute = '/member/viewSubstitute';
  static const String testimonials = '/member/testimonials';
  static const String getAllEvents = '/member/viewAllEvents';
  static const String viewSingleEvent = '/member/viewSingleEvent';
  static const String addThankYouNote = '/member/addThankyouNote';
  static const String acceptedBusiness = '/member/acceptedBusiness';
  static const String receivedBusiness = '/member/whoGiveBusinessToMe';
  static const String businessStatusUpdate = '/member/businessStatusUpdate';
  static const String fetchAllNotifications = '/member/fetchAllNotifications';
  static const String deleteNotification = '/member/deleteNotification';
  static const String updateNotificationRead = '/member/updateNotificationRead';
  static const String chapters = '/member/chapters';
  static const String hierarchyNodes = '/member/hierarchy/nodes';
  static const String chapterDetails = '/member/chapterDetails';
  static const String chapterMembers = '/member/chapterMembers';
  static const String getSingleMemberProfile = '/member/getSingleMemberProfile';
  static const String businessTags = '/member/viewTags';
  static const String addTeamCall = '/member/addTeamCall';
  static const String getTeamCall = '/member/getTeamCall';
  static const String addActivity = '/member/addActivity';
  static const String getActivity = '/member/getActivity';
  static const String checkIn = '/member/checkIn';
  static const String score = '/member/score';
  static const String attendanceLog = '/member/attendanceLog';
  static const String addTestimonial = '/member/addTestimonial';
  static const String appreciations = '/member/appreciations';
  static const String addAppreciation = '/member/addAppreciation';
  static const String markAttendance = '/member/markAttendance';
  static const String attendanceMonitorChapters = '/member/attendanceMonitor/chapters';
  static String attendanceMonitorRoster(int chapterId) =>
      '/member/attendanceMonitor/chapter/$chapterId/roster';
  static const String attendanceMonitorMarkAttendance =
      '/member/attendanceMonitor/markAttendance';
  static const String activityFeed = '/member/activityFeed';
  static const String assignRole = '/superAdmin/assignRole';
}
