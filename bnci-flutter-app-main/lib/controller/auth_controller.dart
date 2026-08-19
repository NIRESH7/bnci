import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/model/attendnance_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/service/auth_service.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/strings.dart';
import 'package:bnci/utils/handlers/api_response.dart';
import 'package:bnci/utils/storage/session_manager.dart';
import 'package:bnci/utils/mobile_app_access.dart';

class AuthController extends ChangeNotifier {
  final AuthService authService = AuthService();

  String? _memberRole = SessionManager.getString(key: Keys.memberRole);

  final PageController pageController = PageController();
  int currentIndex = 0;

  void nextPage({required BuildContext context, required int totalPages}) {
    if (currentIndex < totalPages - 1) {
      currentIndex++;
      pageController.animateToPage(
        currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    } else {
      context.goNamed(AppRoutes.login);
    }
  }

  void onPageChanged(int index) {
    currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  // login screen
  bool _obscureText = false;

  bool get obscureText => _obscureText;

  void toggleObscureText() {
    _obscureText = !_obscureText;
    notifyListeners();
  }

  //new password screen
  bool _newPasswordObscureText = true;

  bool get newPasswordObscureText => _newPasswordObscureText;

  void toggleNewPasswordObscureText() {
    _newPasswordObscureText = !_newPasswordObscureText;
    notifyListeners();
  }

  bool _confirmPasswordObscureText = true;

  bool get confirmPasswordObscureText => _confirmPasswordObscureText;

  void toggleConfirmPasswordObscureText() {
    _confirmPasswordObscureText = !_confirmPasswordObscureText;
    notifyListeners();
  }

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get response => _apiResponse;

  ApiResponse _googleApiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get googleApiResponse => _googleApiResponse;

  ApiResponse<List<AttendanceData>> _attendanceData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<AttendanceData>> get attendanceData => _attendanceData;

  String? get memberRole => _memberRole;

  bool get isAttendanceMonitor {
    final role = _memberRole ?? SessionManager.getString(key: Keys.memberRole);
    return role?.toLowerCase() == 'attendancemonitor';
  }

  Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.login(
        email: email,
        password: password,
      );
      final String token = response[Keys.data][Keys.token] ?? '';
      final loginData = response[Keys.data] as Map<String, dynamic>? ?? {};
      _memberRole = loginData['role']?.toString();

      if (!MobileAppAccess.isAllowedRole(_memberRole)) {
        _memberRole = null;
        _apiResponse = ApiResponse.error(MobileAppAccess.deniedMessage);
        notifyListeners();
        return _apiResponse;
      }

      await SessionManager.setToken(token: token);
      if (_memberRole != null && _memberRole!.isNotEmpty) {
        await SessionManager.setString(
          key: Keys.memberRole,
          value: _memberRole!,
        );
      }
      _apiResponse = ApiResponse.completed(loginData);
      try {
        await addFcmToken();
        _apiResponse = ApiResponse.completed(loginData);
      } catch (e) {
        debugPrint("addFcmToken after login failed: $e");
        _apiResponse = ApiResponse.completed(loginData);
      }
    } catch (e) {
      debugPrint("Login failed: $e");
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> addFcmToken() async {
    try {
      final token = SessionManager.getToken() ?? '';
      final fcmToken = SessionManager.getDeviceId() ?? '';
      if (token.isEmpty || fcmToken.isEmpty) {
        return ApiResponse.completed(true);
      }
      final response = await authService.addFcmToken(
        token: token,
        fcmToken: fcmToken,
      );
      return ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      debugPrint("addFcmToken failed: $e");
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse> resetPassword({
    required String email,
    required String password,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.resetPassword(
        email: email.trim(),
        password: password,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      debugPrint("resetPassword failed: $e");
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> changePassword({required String password}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await authService.changePassword(
        token: token,
        password: password,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      debugPrint("changePassword failed: $e");
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> logout() async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.logout();
      _memberRole = null;
      await SessionManager.setString(key: Keys.memberRole, value: '');
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<bool> googleSignIn({required String token}) async {
    _googleApiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.googleSignIn(
        idToken: token,
        token: SessionManager.getToken() ?? '',
      );
      _googleApiResponse = ApiResponse.completed(response[Keys.data]);
      await SessionManager.setToken(token: _apiResponse.data[Keys.token]!);
      await addFcmToken();
    } catch (e) {
      _googleApiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return true;
  }

  Future<ApiResponse> checkIn({required String encKey}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.checkIn(
        token: SessionManager.getToken() ?? '',
        encKey: encKey,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> getAttendanceLog() async {
    _attendanceData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final response = await authService.getAttendanceLog(
        token: SessionManager.getToken() ?? '',
      );
      final attendanceData = (response[Keys.data] as List)
          .map((e) => AttendanceData.fromJson(e))
          .toList();
      _attendanceData = ApiResponse.completed(attendanceData);
    } catch (e) {
      _attendanceData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _attendanceData;
  }

  Future<ApiResponse> markAttendance({
    required String date,
    required List<Map<String, dynamic>> records,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await authService.markAttendance(
        token: token,
        date: date,
        records: records,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }
}
