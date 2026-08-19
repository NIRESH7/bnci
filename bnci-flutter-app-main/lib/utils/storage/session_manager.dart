import 'package:shared_preferences/shared_preferences.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/strings.dart';

class SessionManager {
  static SharedPreferences? _sessionStorage;

  static Future<SharedPreferences> initialize() async {
    _sessionStorage = await SharedPreferences.getInstance();
    return _sessionStorage!;
  }

  static Future<bool> setDeviceId({required String fcmToken}) async {
    assert(_sessionStorage != null, Strings.sessionManagerInitializeError);
    return _sessionStorage!.setString(Keys.fcmToken, fcmToken);
  }

  static Future<bool> setString({required String key, required String value}) {
    return _sessionStorage!.setString(key, value);
  }

  static String? getString({required String key}) {
    return _sessionStorage?.getString(key);
  }

  static bool containsKey({required String key}) {
    return _sessionStorage!.containsKey(key);
  }

  static String? getDeviceId() {
    return _sessionStorage!.getString(Keys.fcmToken);
  }

  static Future<bool> setToken({required String token}) async {
    return _sessionStorage!.setString(Keys.token, token);
  }

  static String? getToken() {
    return _sessionStorage!.getString(Keys.token);
  }

  static Future<bool> clearSession() async {
    final keys = _sessionStorage!.getKeys();
    const List<String> protectedKeys = [Keys.fcmToken, Keys.isFirstTime];
    for (var key in keys) {
      if (!protectedKeys.contains(key)) {
        _sessionStorage!.remove(key);
      }
    }
    return true;
  }
}
