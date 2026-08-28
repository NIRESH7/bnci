import 'package:flutter/cupertino.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/model/access_control_model.dart';
import 'package:bnci/service/profile_service.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/strings.dart';
import 'package:bnci/utils/handlers/api_response.dart';
import 'package:bnci/utils/storage/session_manager.dart';

class ProfileController extends ChangeNotifier {
  final ProfileService profileService = ProfileService();

  int _selectProfileIndex = 0;

  int get selectProfileIndex => _selectProfileIndex;

  set setSelectProfileIndex(int value) {
    _selectProfileIndex = value;
    notifyListeners();
  }

  bool _isHomeClick = false;

  bool get isHomeClick => _isHomeClick;

  set setHomeClickIndex(bool value) {
    _isHomeClick = value;
    notifyListeners();
  }

  String? _bloodGroup;

  String? get bloodGroup => _bloodGroup;

  set setBloodGroup(String? value) {
    _bloodGroup = value;
    notifyListeners();
  }

  String? _countryCode;

  String? get countryCode => _countryCode;

  set setCountryCode(String? value) {
    _countryCode = value;
    notifyListeners();
  }

  final List<String> _days =
      List.generate(31, (index) => (index + 1).toString().padLeft(2, '0'))
          .toList();

  List<String> get days => _days;

  String? _day;

  String? get day => _day;

  set setDayValue(String? value) {
    _day = value;
    notifyListeners();
  }

  final List<String> _months = [
    '01',
    '02',
    '03',
    '04',
    '05',
    '06',
    '07',
    '08',
    '09',
    '10',
    '11',
    '12'
  ];

  List<String> get months => _months;

  String? _month;

  String? get month => _month;

  set setMonthValue(String? value) {
    _month = value;
    notifyListeners();
  }

  final List<String> _years =
      List.generate(51, (index) => (1950 + index).toString());

  List<String> get years => _years;

  String? _year;

  String? get year => _year;

  set setYearValue(String? value) {
    _year = value;
    notifyListeners();
  }

  void clearAddMeetUpValues() {
    _day = null;
    _month = null;
    _year = null;
    notifyListeners();
  }

  String? _businessDistrict;

  String? get businessDistrict => _businessDistrict;

  set setBusinessDistrict(String? value) {
    _businessDistrict = value;
    notifyListeners();
  }

  String? _businessState;

  String? get businessState => _businessState;

  set setBusinessState(String? value) {
    _businessState = value;
    notifyListeners();
  }

  final List<String> _businessTags = [];

  List<String> get businessTags => _businessTags;

  void toggleBusinessTags(String value) {
    if (!_businessTags.contains(value)) {
      _businessTags.add(value);
    } else {
      _businessTags.remove(value);
    }
    notifyListeners();
  }

  void clearBusinessTags() {
    _businessTags.clear();
    notifyListeners();
  }

  // List<TextEditingController> businessKeywords = [TextEditingController()];
  //
  // void addKeyword() {
  //   businessKeywords.add(TextEditingController());
  //   notifyListeners();
  // }
  //
  // void removeKeyword(int index) {
  //   if (index != 0 && index < businessKeywords.length) {
  //     businessKeywords.removeAt(index);
  //     notifyListeners();
  //   }
  // }
  //
  // void clearControllers() {
  //   businessKeywords.clear();
  // }
  //
  // void disposeControllers() {
  //   for (var controller in businessKeywords) {
  //     controller.dispose();
  //   }
  // }

  /// --------------------- API functions ---------------------

  final List<String> _bloodGroups = [
    "A+ve",
    "A−ve",
    "B+ve",
    "B−ve",
    "AB+ve",
    "AB−ve",
    "O+ve",
    "O−ve",
  ];

  List<String> get bloodGroups => _bloodGroups;

  String? matchBloodGroup(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (_bloodGroups.contains(trimmed)) return trimmed;

    final compact = trimmed
        .toUpperCase()
        .replaceAll('VE', '')
        .replaceAll(' ', '')
        .replaceAll('−', '-');
    for (final option in _bloodGroups) {
      final optionCompact = option
          .toUpperCase()
          .replaceAll('VE', '')
          .replaceAll(' ', '')
          .replaceAll('−', '-');
      if (optionCompact == compact) return option;
    }
    return null;
  }

  final List<String> _districts = [
    "Ariyalur",
    "Chengalpattu",
    "Chennai",
    "Coimbatore",
    "Cuddalore",
    "Dharmapuri",
    "Dindigul",
    "Erode",
    "Kallakurichi",
    "Kanchipuram",
    "Kanyakumari",
    "Karur",
    "Krishnagiri",
    "Madurai",
    "Mayiladuthurai",
    "Nagapattinam",
    "Namakkal",
    "Nilgiris",
    "Perambalur",
    "Pudukkottai",
    "Ramanathapuram",
    "Ranipet",
    "Salem",
    "Sivagangai",
    "Tenkasi",
    "Thanjavur",
    "Theni",
    "Thoothukudi",
    "Tiruchirappalli",
    "Tirunelveli",
    "Tirupattur",
    "Tiruppur",
    "Tiruvallur",
    "Tiruvannamalai",
    "Tiruvarur",
    "Vellore",
    "Viluppuram",
    "Virudhunagar",
  ];

  List<String> get districts => _districts;

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get apiResponse => _apiResponse;

  ApiResponse<ProfileData> _profileData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<ProfileData> get profileData => _profileData;

  ApiResponse<List<BusinessTagsData>> _businessTagsData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<BusinessTagsData>> get businessTagsData => _businessTagsData;

  ApiResponse<AccessControlData> _accessControlData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<AccessControlData> get accessControlData => _accessControlData;

  ApiResponse<SubscriptionData> _subscriptionData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<SubscriptionData> get subscriptionData => _subscriptionData;

  void clearProfile() {
    _profileData = ApiResponse.initial(Strings.noDataFound);
    _accessControlData = ApiResponse.initial(Strings.noDataFound);
    _subscriptionData = ApiResponse.initial(Strings.noDataFound);
    notifyListeners();
  }

  Future<ApiResponse<ProfileData>> getProfile() async {
    _profileData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';

      final response = await profileService.getProfile(
        token: token,
      );
      final data = response[Keys.data];
      if (data == null || data is! Map<String, dynamic>) {}
      final profileData = ProfileData.fromJson(data);
      _profileData = ApiResponse.completed(profileData);
    } catch (e) {
      debugPrint("getProfile failed: $e");
      _profileData = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _profileData;
  }

  Future<ApiResponse<AccessControlData>> getAccessControl() async {
    _accessControlData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getAccessControl(
        token: token,
      );
      final data = response[Keys.data];
      if (data == null || data is! Map<String, dynamic>) {}
      final accessControlData = AccessControlData.fromJson(data);
      _accessControlData = ApiResponse.completed(accessControlData);
    } catch (e) {
      debugPrint("getAccessControl failed, using empty state: $e");
      _accessControlData = ApiResponse.completed(AccessControlData());
    }

    notifyListeners();
    return _accessControlData;
  }

  Future<ApiResponse<SubscriptionData>> getSubscription() async {
    _subscriptionData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getSubscription(token: token);
      final data = response[Keys.data];
      if (data == null || data is! Map<String, dynamic>) {
        throw Exception('Subscription data missing');
      }
      _subscriptionData =
          ApiResponse.completed(SubscriptionData.fromJson(data));
    } catch (e) {
      debugPrint('getSubscription failed: $e');
      _subscriptionData = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _subscriptionData;
  }

  Future<ApiResponse> editProfile({
    required dynamic image,
    dynamic aboutMeDoc,
    required ProfileData profileData,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken()!;

      final response = await profileService.editProfile(
        token: token,
        image: image,
        aboutMeDoc: aboutMeDoc,
        profileData: profileData,
      );
      final data = response[Keys.data];
      if (data == null) {
        _apiResponse = ApiResponse.error(
          response['message']?.toString() ?? 'Failed to update profile',
        );
      } else {
        _apiResponse = ApiResponse.completed(data);
      }
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<BusinessTagsData>>> getBusinessTags() async {
    _businessTagsData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getBusinessTags(
        token: token,
      );
      final profileData = (response[Keys.data] as List)
          .map((data) => BusinessTagsData.fromJson(data))
          .toList();
      _businessTagsData = ApiResponse.completed(profileData);
    } catch (e) {
      _businessTagsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _businessTagsData;
  }
}
