import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bnci/model/attendnance_model.dart';
import 'package:bnci/model/business_received_model.dart';
import 'package:bnci/model/chapter_model.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/hierarchy_node_model.dart';
import 'package:bnci/model/slip_stats_model.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/model/home_model.dart' as hm;
import 'package:bnci/model/meetups_model.dart';
import 'package:bnci/model/member_profile_model.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/model/notification_model.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/model/testimonial_model.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/service/home_service.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/strings.dart';
import 'package:bnci/utils/handlers/api_response.dart';
import 'package:bnci/utils/storage/session_manager.dart';

class HomeController extends ChangeNotifier {
  final HomeService homeService = HomeService();

  int _pageCurrentIndex = 0;

  int get pageCurrentIndex => _pageCurrentIndex;

  void setIndex(int index) {
    _pageCurrentIndex = index;
    notifyListeners();
  }

  int _carousalCurrentIndex = 0;

  int get carousalCurrentIndex => _carousalCurrentIndex;

  void setCarousalIndex(int index) {
    _carousalCurrentIndex = index;
    notifyListeners();
  }

  Member? _testimonialMember;

  Member? get testimonialMember => _testimonialMember;

  void setTestimonialMember(Member? member) {
    _testimonialMember = member;
    notifyListeners();
  }

  /// ------------------------ Home values ------------------------

  bool _isShowAddButton = true;

  bool get isShowAddButton => _isShowAddButton;

  set setShowAddButton(bool value) {
    _isShowAddButton = value;
    notifyListeners();
  }

  final List<String> _categoryIcons = [
    AppIcons.eventCalender,
    AppIcons.note,
    AppIcons.members,
  ];

  List<String> get categoryIcons => _categoryIcons;

  final List<String> _categoryNames = [
    'Events',
    'Reports',
    'Members',
  ];

  List<String> get categoryNames => _categoryNames;

  final List<String> _weeklyCategoryIcons = [
    AppIcons.connections,
    AppIcons.meetup,
    AppIcons.businessReceived,
    AppIcons.message,
  ];

  List<String> get weeklyCategoryIcons => _weeklyCategoryIcons;

  final List<String> _weeklyCategoryNames = [
    'Connections',
    'PERSONAL MEET',
    'Business Received',
    'Testimonials',
  ];

  List<String> get weeklyCategoryNames => _weeklyCategoryNames;

  List<UpcomingEvent> _allUpcomingEvents = [];
  List<UpcomingEvent> _allCompletedEvents = [];

  List<UpcomingEvent> _filteredUpcomingEvents = [];

  int _selectDayIndex = 0;

  int get selectDayIndex => _selectDayIndex;

  final List<String> _upcomingDays = [
    "All",
    "Upcoming",
    "Past",
    "4 Weeks",
    "8 Weeks",
  ];

  List<String> get upcomingDays => _upcomingDays;

  List<UpcomingEvent> get filteredUpcomingEvents => _filteredUpcomingEvents;
  List<UpcomingEvent> get completedEvents => _allCompletedEvents;

  List<UpcomingEvent> get homeEventsPreview {
    final list = applyEventFilter([
      ..._allUpcomingEvents,
      ..._allCompletedEvents,
    ]);
    if (list.isEmpty) return [];
    return [list.first];
  }

  List<UpcomingEvent> get filteredEventPageEvents {
    return applyEventFilter(_eventData.data ?? []);
  }

  /// Set all events initially
  void setAllUpcomingEvents(List<UpcomingEvent> events) {
    _allUpcomingEvents = events;
    filterEventsByDays();
    notifyListeners();
  }

  void setCompletedEvents(List<UpcomingEvent> events) {
    _allCompletedEvents = events;
    filterEventsByDays();
    notifyListeners();
  }

  /// Update selected index and filter
  set setSelectDayIndex(int value) {
    _selectDayIndex = value;
    filterEventsByDays();
    notifyListeners();
  }

  DateTime? parseEventDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    final iso = DateTime.tryParse(value);
    if (iso != null) return DateTime(iso.year, iso.month, iso.day);
    final match = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(value);
    if (match != null) {
      return DateTime(
        int.parse(match.group(3)!),
        int.parse(match.group(2)!),
        int.parse(match.group(1)!),
      );
    }
    return null;
  }

  List<UpcomingEvent> applyEventFilter(List<UpcomingEvent> events) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final label = (_selectDayIndex >= 0 && _selectDayIndex < _upcomingDays.length)
        ? _upcomingDays[_selectDayIndex]
        : "All";

    bool isPast(UpcomingEvent event) {
      final date = parseEventDate(event.eventDate);
      if (date == null) return false;
      return date.isBefore(today);
    }

    bool isUpcoming(UpcomingEvent event) {
      final date = parseEventDate(event.eventDate);
      if (date == null) return true;
      return !date.isBefore(today);
    }

    List<UpcomingEvent> result;
    switch (label) {
      case "Upcoming":
        result = events.where(isUpcoming).toList();
        break;
      case "Past":
        result = events.where(isPast).toList();
        break;
      case "4 Weeks":
        final cutoff = today.add(const Duration(days: 28));
        result = events.where((event) {
          final date = parseEventDate(event.eventDate);
          if (date == null) return false;
          return !date.isBefore(today) && !date.isAfter(cutoff);
        }).toList();
        break;
      case "8 Weeks":
        final cutoff = today.add(const Duration(days: 56));
        result = events.where((event) {
          final date = parseEventDate(event.eventDate);
          if (date == null) return false;
          return !date.isBefore(today) && !date.isAfter(cutoff);
        }).toList();
        break;
      default:
        result = List.from(events);
    }

    result.sort((a, b) {
      final da = parseEventDate(a.eventDate) ?? DateTime(1970);
      final db = parseEventDate(b.eventDate) ?? DateTime(1970);
      if (label == "Past") return db.compareTo(da);
      return da.compareTo(db);
    });
    return result;
  }

  void filterEventsByDays() {
    _filteredUpcomingEvents = applyEventFilter(_allUpcomingEvents);
  }

  /// Connection view

  final List<String> _connectionIcons = [
    AppIcons.question,
    AppIcons.flower,
    AppIcons.rejected,
  ];

  List<String> get connectionIcons => _connectionIcons;

  final List<String> _connectionNames = [
    'Not yet reacted',
    'Business Success',
    'Rejected',
  ];

  List<String> get connectionNames => _connectionNames;

  int _connectionIndex = 0;

  int get connectionIndex => _connectionIndex;

  set setConnectionIndex(int value) {
    _connectionIndex = value;
    notifyListeners();
  }

  // String _referralStatus = '';
  //
  // String get referralStatus => _referralStatus;
  //
  // List<String> _statusList() {
  //   if (_referralStatus.isEmpty) return [];
  //   return _referralStatus.split(',');
  // }
  //
  // void _updateStatus(List<String> list) {
  //   _referralStatus = list.join(',');
  //   notifyListeners();
  // }
  //
  // bool get isCallChecked => _statusList().contains('call');
  //
  // void toggleIsCallChecked() {
  //   final list = _statusList();
  //
  //   if (list.contains('call')) {
  //     list.remove('call');
  //   } else {
  //     list.add('call');
  //   }
  //
  //   _updateStatus(list);
  // }
  //
  // bool get isCardChecked => _statusList().contains('givenYourCard');
  //
  // void toggleIsCardChecked() {
  //   final list = _statusList();
  //
  //   if (list.contains('givenYourCard')) {
  //     list.remove('givenYourCard');
  //   } else {
  //     list.add('givenYourCard');
  //   }
  //
  //   _updateStatus(list);
  // }
  //
  // bool _isReferralStatus = false;
  //
  // bool get isReferralStatus => _isReferralStatus;
  //
  // set setIsReferralStatus(bool value) {
  //   _isReferralStatus = value;
  //   notifyListeners();
  // }

  void clearReferralStatus() {
    notifyListeners();
  }

  /// Business received

  final List<String> _businessReceivedNames = [
    'Received',
    'Accepted Business',
  ];

  List<String> get businessReceivedNames => _businessReceivedNames;

  int _businessReceivedIndex = 0;

  int get businessReceivedIndex => _businessReceivedIndex;

  set setBusinessReceivedIndex(int value) {
    _businessReceivedIndex = value;
    notifyListeners();
  }

  // add meetup values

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
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  List<String> get months => _months;

  String? _month;

  String? get month => _month;

  set setMonthValue(String? value) {
    _month = value;
    notifyListeners();
  }

  final List<String> _years =
      List.generate(51, (index) => (2000 + index).toString());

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

  // my attendance
  final List<String> _attendanceHeadings = [
    'Attendance Logs',
  ];

  List<String> get attendanceHeadings => _attendanceHeadings;

  int __attendanceHeadingIndex = 0;

  int get attendanceHeadingIndex => __attendanceHeadingIndex;

  set setAttendanceHeadingIndex(int value) {
    __attendanceHeadingIndex = value;
    notifyListeners();
  }

  /// Add visitors

  String _selectedVisitorDate = '';

  String get selectedVisitorDate => _selectedVisitorDate;

  set setSelectedVisitorDate(String value) {
    _selectedVisitorDate = value;
    notifyListeners();
  }

  /// Add Connections

  int? _referringMember = 0;

  int? get referringMember => _referringMember;

  set setReferringMember(int? value) {
    _referringMember = value;
    notifyListeners();
  }

  int? _referredTo = 0;

  int? get referredTo => _referredTo;

  set setReferredTo(int? value) {
    _referredTo = value;
    notifyListeners();
  }

  int? _meetupWith = 0;

  int? get meetupWith => _meetupWith;

  set setMeetupWith(int? value) {
    _meetupWith = value;
    notifyListeners();
  }

  /// SELECTED FILTER VALUES

  String _selectedFilterValue = '/${Keys.thisMonth}';

  String get selectedFilterValue => _selectedFilterValue;

  void setFilterValue(String value) {
    _selectedFilterValue = '/$value';

    final now = DateTime.now();
    DateTime start;
    DateTime end = now;

    if (value == Keys.thisWeek) {
      start = now.subtract(Duration(days: now.weekday - 1));
      _selectedBusinessDateRange = DateTimeRange(start: start, end: end);
    } else if (value == Keys.thisMonth) {
      start = DateTime(now.year, now.month, 1);
      _selectedBusinessDateRange = DateTimeRange(start: start, end: end);
    } else if (value == Keys.lastSixMonth) {
      start = DateTime(now.year, now.month - 6, now.day);
      _selectedBusinessDateRange = DateTimeRange(start: start, end: end);
    } else if (value == Keys.allTime) {
      _selectedBusinessDateRange = null;
    }

    _applyAllConnectionFilters();
    notifyListeners();
  }

  /// ----------------------- API Response -----------------------

  List<Meetups> _meetupData = [];
  List<Meetups> _filteredMeetupData = [];

  List<Meetups> get filteredMeetupData => _filteredMeetupData;

  List<ChapterData> _allChapters = [];
  List<ChapterData> _filteredChapters = [];

  List<ChapterData> get filteredChapters => _filteredChapters;

  /// ----------------------- API Requests -----------------------

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get apiResponse => _apiResponse;

  ApiResponse _appreciationResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get appreciationResponse => _appreciationResponse;

  ApiResponse _rejectBusinessResponse =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse get rejectBusinessResponse => _rejectBusinessResponse;

  ApiResponse<List<Connections>> _connectionsData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<Connections>> get connectionsData => _connectionsData;

  ApiResponse<List<Member>> _membersData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<Member>> get membersData => _membersData;

  ApiResponse<List<Meetups>> _meetupsData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<Meetups>> get meetupsData => _meetupsData;

  ApiResponse<HomeData> _homeData = ApiResponse.initial(Strings.noDataFound);

  ApiResponse<HomeData> get homeData => _homeData;

  ApiResponse<SlipStatsData> _slipStatsData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<SlipStatsData> get slipStatsData => _slipStatsData;

  SlipStatsPeriod _slipStatsPeriod = SlipStatsPeriod.thisMonth;

  SlipStatsPeriod get slipStatsPeriod => _slipStatsPeriod;

  void setSlipStatsPeriod(SlipStatsPeriod period) {
    _slipStatsPeriod = period;
    notifyListeners();
  }

  ApiResponse<List<VisitorsData>> _visitorsData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<VisitorsData>> get visitorsData => _visitorsData;
  final List<VisitorsData> _filteredVisitorsData = [];

  List<VisitorsData> get filteredVisitorsData => _filteredVisitorsData;

  ApiResponse<List<SubstituteData>> _substituteData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<SubstituteData>> get substituteData => _substituteData;

  ApiResponse<List<TestimonialsData>> _testimonialData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<TestimonialsData>> get testimonialData => _testimonialData;
  List<TestimonialsData> _filteredTestimonialData = [];

  List<TestimonialsData> get filteredTestimonialData =>
      _filteredTestimonialData;

  ApiResponse<List<UpcomingEvent>> _eventData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<UpcomingEvent>> get eventData => _eventData;

  ApiResponse<UpcomingEvent> _singleEventData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<UpcomingEvent> get singleEventData => _singleEventData;

  ApiResponse<List<BusinessReceivedData>> _acceptedBusinessData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<BusinessReceivedData>> get acceptedBusinessData =>
      _acceptedBusinessData;
  List<BusinessReceivedData> _filteredAcceptedBusinessData = [];

  List<BusinessReceivedData> get filteredAcceptedBusinessData =>
      _filteredAcceptedBusinessData;

  ApiResponse<List<BusinessReceivedData>> _receivedBusinessData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<BusinessReceivedData>> get receivedBusinessData =>
      _receivedBusinessData;
  List<BusinessReceivedData> _filteredReceivedBusinessData = [];

  List<BusinessReceivedData> get filteredReceivedBusinessData =>
      _filteredReceivedBusinessData;

  ApiResponse<List<NotificationData>> _notificationData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<NotificationData>> get notificationData => _notificationData;

  bool get hasUnreadNotifications {
    final list = _notificationData.data ?? [];
    return list.any(
      (item) => (item.readStatus ?? '').toLowerCase() != 'read',
    );
  }

  ApiResponse<List<ChapterData>> _chaptersData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<ChapterData>> get chaptersData => _chaptersData;

  ApiResponse<List<ChapterMemberData>> _chapterMemberData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<bool> _subscriptionData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<bool> get subscriptionData => _subscriptionData;

  ApiResponse<List<ChapterMemberData>> get chapterMemberData =>
      _chapterMemberData;

  ApiResponse<ChapterDetailData> _chapterDetailData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<ChapterDetailData> get chapterDetailData => _chapterDetailData;

  ApiResponse<List<TeamCallData>> _teamCallData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<TeamCallData>> get teamCallData => _teamCallData;
  List<TeamCallData> _filteredTeamCallData = [];

  List<TeamCallData> get filteredTeamCallData => _filteredTeamCallData;

  ApiResponse<List<TrainingPresentationData>> _trainingPresentationData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<TrainingPresentationData>> get trainingPresentationData =>
      _trainingPresentationData;
  List<TrainingPresentationData> _filteredTrainingPresentationData = [];

  List<TrainingPresentationData> get filteredTrainingPresentationData =>
      _filteredTrainingPresentationData;

  ApiResponse<MemberProfileData> _memberProfileData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<MemberProfileData> get memberProfileData => _memberProfileData;

  ApiResponse<List<AppreciationData>> _appreciationData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<AppreciationData>> get appreciationData => _appreciationData;

  ApiResponse<List<Map<String, dynamic>>> _activityFeedData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<Map<String, dynamic>>> get activityFeedData =>
      _activityFeedData;

  Future<ApiResponse<List<Map<String, dynamic>>>> getActivityFeed() async {
    _activityFeedData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getActivityFeed(token: token);
      final payload = response[Keys.data];
      final items = (payload is Map ? payload['items'] : null) as List? ?? [];
      final responseData = items
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _activityFeedData = ApiResponse.completed(responseData);
    } catch (e) {
      _activityFeedData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _activityFeedData;
  }

  Future<ApiResponse> addConnection({required Connections connections}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addConnection(
        token: token,
        connections: connections,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<Connections>>> getConnections() async {
    _connectionsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getConnections(token: token);
      final raw = response[Keys.data];
      final list = raw is List
          ? raw
          : raw is Map
              ? <dynamic>[
                  ...((raw['given'] as List?) ?? const []),
                  ...((raw['received'] as List?) ?? const []),
                  ...((raw['data'] as List?) ?? const []),
                ]
              : <dynamic>[];
      final responseData = list
          .whereType<Map>()
          .map((value) => Connections.fromJson(
                Map<String, dynamic>.from(value),
              ))
          .toList();
      _connectionsData = ApiResponse.completed(responseData);
      _applyAllConnectionFilters();
    } catch (e) {
      _connectionsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _connectionsData;
  }

  Future<ApiResponse<List<Connections>>> getStatusConnections(
      {required String status}) async {
    _connectionsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getStatusConnections(
        token: token,
        status: status,
      );
      final responseData = (response[Keys.data] as List)
          .map((value) => Connections.fromJson(value))
          .toList();
      _connectionsData = ApiResponse.completed(responseData);
      _applyAllConnectionFilters();
    } catch (e) {
      _connectionsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _connectionsData;
  }

  Future<ApiResponse<List<Member>>> getAllMembers() async {
    _membersData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getAllMembers(
        token: token,
      );
      final responseData = (response[Keys.data] as List)
          .map((value) => Member.fromJson(value))
          .where((member) => !member.isExcludedFromMemberSearch)
          .toList();
      _membersData = ApiResponse.completed(responseData);
    } catch (e) {
      _membersData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _membersData;
  }

  Future<ApiResponse<bool>> getSubscriptionData() async {
    try {
      _subscriptionData = ApiResponse.loading(Strings.loading);
      notifyListeners();

      final token = SessionManager.getToken() ?? '';

      final response = await homeService.getSubscriptionData(
        token: token,
      );

      final responseData = SubscriptionData.fromJson(response[Keys.data]);

      bool isSubscription = (responseData.configMonth - 1 > 0) &&
          (responseData.paymentStatus != "paid");

      _subscriptionData = ApiResponse.completed(isSubscription);
    } catch (e) {
      _subscriptionData = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _subscriptionData;
  }

  Future<ApiResponse> addMeetup({
    required int meetupWith,
    required String meetupLocation,
    required String discussion,
    required String meetupDate,
    required String invitedBy,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addMeetup(
        token: token,
        meetupWith: meetupWith,
        meetupLocation: meetupLocation,
        discussion: discussion,
        meetupDate: meetupDate,
        invitedBy: invitedBy,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<Meetups>>> getAllMeetups() async {
    _meetupsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getAllMeetups(
        token: token,
      );
      final responseData = (response[Keys.data] as List)
          .map((value) => Meetups.fromJson(value))
          .toList();
      _meetupData = responseData;
      _filteredMeetupData = responseData;
      _meetupsData = ApiResponse.completed(responseData);
    } catch (e) {
      _meetupsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _meetupsData;
  }

  DateTimeRange? _selectedBusinessDateRange;

  DateTimeRange? get selectedBusinessDateRange => _selectedBusinessDateRange;

  String _meetupSearchQuery = '';
  String _connectionSearchQuery = '';

  void setBusinessDateRange(DateTimeRange? range) {
    _selectedBusinessDateRange = range;

    /// Re-filter all lists
    filterMeetups(_meetupSearchQuery);
    filterConnections(_connectionSearchQuery);
    filterReceivedBusiness();
    filterAcceptedBusiness();
    filterTestimonials();
    filterTrainingPresentation();
    filterTeamCall();
    notifyListeners();
  }

  void clearBusinessDateRange() {
    _selectedBusinessDateRange = null;

    /// Re-filter all lists
    filterMeetups(_meetupSearchQuery);
    filterConnections(_connectionSearchQuery);
    filterReceivedBusiness();
    filterAcceptedBusiness();
    filterTestimonials();
    filterTrainingPresentation();
    filterTeamCall();
    notifyListeners();
  }

  String get businessFilterTitle {
    if (_selectedBusinessDateRange == null) {
      return 'All';
    }
    final start =
        DateFormat('MMM dd').format(_selectedBusinessDateRange!.start);
    final end = DateFormat('MMM dd').format(_selectedBusinessDateRange!.end);
    return '$start - $end';
  }

  // --- Filtering Helpers ---

  bool _isDateInRange(String? dateStr) {
    if (_selectedBusinessDateRange == null) return true;
    if (dateStr == null) return false;
    try {
      final date = DateTime.parse(dateStr);
      final start = _selectedBusinessDateRange!.start;
      final end = _selectedBusinessDateRange!.end.add(const Duration(days: 1));
      return date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          date.isBefore(end);
    } catch (e) {
      return false;
    }
  }

  // --- Meetups Filter ---

  void filterMeetups(String query) {
    _meetupSearchQuery = query;
    final lowerQuery = query.toLowerCase();
    if (_meetupData.isEmpty) {
      _filteredMeetupData = [];
      notifyListeners();
      return;
    }

    _filteredMeetupData = _meetupData.where((meetup) {
      final referringName = meetup.meetupMember?.name?.toLowerCase() ?? '';
      final matchesName = referringName.contains(lowerQuery);
      if (!matchesName) return false;
      return _isDateInRange(meetup.meetupDate);
    }).toList();
    notifyListeners();
  }

  // --- Connections Filter ---

  String _connectionStatus = 'pending';

  String get connectionStatus => _connectionStatus;

  setConnectionStatus(String value) {
    _connectionStatus = value;
    notifyListeners();
  }

// Given / Connected tab
  int _connectionTabIndex = 0;

  int get connectionTabIndex => _connectionTabIndex;

  setConnectionTabIndex(int index) {
    _connectionTabIndex = index;
    _applyAllConnectionFilters();
    notifyListeners();
  }

  List<Connections> _filteredConnections = [];

  List<Connections> get filteredConnections => _filteredConnections;

  void _applyAllConnectionFilters() {
    final data = _connectionsData.data ?? [];
    if (data.isEmpty) {
      _filteredConnections = [];
      return;
    }

    final lowerQuery = _connectionSearchQuery.toLowerCase();

    _filteredConnections = data.where((connection) {
      // 1. Connection Type (Given/Connected)
      final tabMatches = (_connectionTabIndex == 0)
          ? connection.connection == "given"
          : connection.connection == "received";
      if (!tabMatches) return false;

      // 2. Search Query
      final referringName =
          connection.referingMemberDetails?.referingMember?.toLowerCase() ?? '';
      final referredName =
          connection.referedToMemberDetails?.name?.toLowerCase() ?? '';
      final matchesSearch = referringName.contains(lowerQuery) ||
          referredName.contains(lowerQuery);
      if (!matchesSearch) return false;

      // 3. Date Range
      return _isDateInRange(connection.createdAt);
    }).toList();
  }

  void filterConnections(String query) {
    _connectionSearchQuery = query;
    _applyAllConnectionFilters();
    notifyListeners();
  }

  // --- Business Received Filter ---

  void filterReceivedBusiness() {
    final data = _receivedBusinessData.data ?? [];
    if (data.isEmpty) {
      _filteredReceivedBusinessData = [];
      return;
    }
    _filteredReceivedBusinessData = data.where((item) {
      return _isDateInRange(item.createdAt);
    }).toList();
  }

  void filterAcceptedBusiness() {
    final data = _acceptedBusinessData.data ?? [];
    if (data.isEmpty) {
      _filteredAcceptedBusinessData = [];
      return;
    }
    _filteredAcceptedBusinessData = data.where((item) {
      return _isDateInRange(item.createdAt);
    }).toList();
  }

  // --- Testimonials Filter ---

  void filterTestimonials() {
    final data = _testimonialData.data ?? [];
    if (data.isEmpty) {
      _filteredTestimonialData = [];
      return;
    }
    _filteredTestimonialData = data.where((item) {
      return _isDateInRange(item.createdAt);
    }).toList();
  }

  // --- Training & Presentation Filter ---

  void filterTrainingPresentation() {
    final data = _trainingPresentationData.data ?? [];
    if (data.isEmpty) {
      _filteredTrainingPresentationData = [];
      return;
    }
    _filteredTrainingPresentationData = data.where((item) {
      return _isDateInRange(item.date);
    }).toList();
  }

  // --- Team Call Filter ---

  void filterTeamCall() {
    final data = _teamCallData.data ?? [];
    if (data.isEmpty) {
      _filteredTeamCallData = [];
      return;
    }
    _filteredTeamCallData = data.where((item) {
      return _isDateInRange(item.date);
    }).toList();
  }

  Future<ApiResponse<HomeData>> getHome() async {
    _homeData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getHome(token: token);
      final responseData = HomeData.fromJson(response[Keys.data]);
      _homeData = ApiResponse.completed(responseData);
      setAllUpcomingEvents(_homeData.data?.upcomingEvents ?? []);
      setCompletedEvents(_homeData.data?.completedEvents ?? []);
    } catch (e) {
      debugPrint("getHome failed: $e");
      _homeData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _homeData;
  }

  Future<ApiResponse<SlipStatsData>> getSlipStats() async {
    _slipStatsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getSlipStats(token: token);
      final responseData = SlipStatsData.fromJson(response[Keys.data]);
      _slipStatsData = ApiResponse.completed(responseData);
    } catch (e) {
      debugPrint("getSlipStats failed: $e");
      _slipStatsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _slipStatsData;
  }

  Future<void> refreshHomeAndSlipStats() async {
    await Future.wait([getHome(), getSlipStats()]);
  }

  Future<ApiResponse> addVisitor({
    required VisitorsData visitor,
    dynamic frontImage,
    dynamic backImage,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addVisitor(
        token: token,
        visitor: visitor,
        frontImage: frontImage,
        backImage: backImage,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> editVisitor({
    required VisitorsData visitor,
    dynamic frontImage,
    dynamic backImage,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.editVisitor(
        token: token,
        visitor: visitor,
        frontImage: frontImage,
        backImage: backImage,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> deleteVisitor({
    required int visitorId,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.deleteVisitor(
        token: token,
        visitorId: visitorId,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<VisitorsData>>> getVisitors() async {
    _visitorsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getVisitors(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => VisitorsData.fromJson(value))
          .toList();
      _visitorsData = ApiResponse.completed(responseData);
    } catch (e) {
      _visitorsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _visitorsData;
  }

  Future<ApiResponse> addSubstitute(
      {required SubstituteData substitute}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addSubstitute(
        token: token,
        substitute: substitute,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<SubstituteData>>> getSubstitute() async {
    _substituteData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getSubstitute(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => SubstituteData.fromJson(value))
          .toList();
      _substituteData = ApiResponse.completed(responseData);
    } catch (e) {
      _substituteData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _substituteData;
  }

  Future<ApiResponse<List<TestimonialsData>>> getTestimonials() async {
    _testimonialData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getTestimonials(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => TestimonialsData.fromJson(value))
          .toList();
      _testimonialData = ApiResponse.completed(responseData);
      _filteredTestimonialData = responseData;
      filterTestimonials();
    } catch (e) {
      _testimonialData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _testimonialData;
  }

  Future<ApiResponse<List<UpcomingEvent>>> getAllEvents() async {
    _eventData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getAllEvents(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => UpcomingEvent.fromJson(value))
          .toList();
      _eventData = ApiResponse.completed(responseData);
    } catch (e) {
      _eventData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _eventData;
  }

  Future<ApiResponse<UpcomingEvent>> viewSingleEvent(
      {required int eventId}) async {
    _singleEventData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.viewSingleEvent(
        token: token,
        eventId: eventId,
      );
      final responseData = UpcomingEvent.fromJson(response[Keys.data]);
      _singleEventData = ApiResponse.completed(responseData);
    } catch (e) {
      _singleEventData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _singleEventData;
  }

  Future<ApiResponse<List<BusinessReceivedData>>> getAcceptedBusiness() async {
    _acceptedBusinessData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getAcceptedBusiness(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => BusinessReceivedData.fromJson(value))
          .toList();
      _acceptedBusinessData = ApiResponse.completed(responseData);
      _filteredAcceptedBusinessData = responseData;
      filterAcceptedBusiness();
    } catch (e) {
      _acceptedBusinessData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _acceptedBusinessData;
  }

  Future<ApiResponse<List<BusinessReceivedData>>> getReceivedBusiness() async {
    _receivedBusinessData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getReceivedBusiness(token: token);
      final raw = response[Keys.data];
      final list = raw is List ? raw : <dynamic>[];
      final responseData = list
          .whereType<Map>()
          .map((value) => BusinessReceivedData.fromJson(
                Map<String, dynamic>.from(value),
              ))
          .toList();
      _receivedBusinessData = ApiResponse.completed(responseData);
      _filteredReceivedBusinessData = responseData;
      filterReceivedBusiness();
    } catch (e) {
      _receivedBusinessData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _receivedBusinessData;
  }

  Future<ApiResponse> addThanksNotes({
    required int referringMember,
    required int referredTo,
    required String thankNote,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addThanksNotes(
        token: token,
        referringMember: referringMember,
        referredTo: referredTo,
        thankNote: thankNote,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> businessStatusUpdate({
    required int id,
    required String status,
    bool isReject = false,
  }) async {
    ValueSetter<ApiResponse> updateResponse;
    if (isReject) {
      updateResponse = (value) => _rejectBusinessResponse = value;
    } else {
      updateResponse = (value) => _apiResponse = value;
    }
    updateResponse(ApiResponse.loading(Strings.loading));
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';

      final response = await homeService.businessStatusUpdate(
        token: token,
        id: id,
        status: status,
      );
      updateResponse(ApiResponse.completed(response[Keys.data]));
    } catch (e) {
      updateResponse(ApiResponse.error(e.toString()));
    }

    notifyListeners();
    return isReject ? _rejectBusinessResponse : _apiResponse;
  }

  Future<dynamic> getNotifications() async {
    _notificationData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getNotifications(token: token);
      final raw = response[Keys.data];
      final list = raw is List ? raw : <dynamic>[];
      final responseData = list
          .whereType<Map>()
          .map((value) => NotificationData.fromJson(
                Map<String, dynamic>.from(value),
              ))
          .toList();
      _notificationData = ApiResponse.completed(responseData);
    } catch (e) {
      _notificationData = ApiResponse.error(e.toString());
    }
    notifyListeners();
  }

  Future<bool> deleteNotification(int notificationId) async {
    try {
      final token = SessionManager.getToken() ?? '';
      await homeService.deleteNotification(
        token: token,
        notificationId: notificationId,
      );
      final current = _notificationData.data ?? [];
      _notificationData = ApiResponse.completed(
        current.where((item) => item.id != notificationId).toList(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateNotificationRead({
    int? notificationId,
    required String readStatus,
  }) async {
    try {
      final token = SessionManager.getToken() ?? '';
      await homeService.updateNotificationRead(
        token: token,
        notificationId: notificationId,
        readStatus: readStatus,
      );
      final current = _notificationData.data ?? [];
      _notificationData = ApiResponse.completed(
        current
            .map((item) {
              if (notificationId == null || item.id == notificationId) {
                item.readStatus = readStatus;
              }
              return item;
            })
            .toList(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> getChapters() async {
    _chaptersData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getChapters(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => ChapterData.fromJson(value))
          .toList();
      _allChapters = responseData;
      _filteredChapters = List.from(_allChapters);
      _chaptersData = ApiResponse.completed(_filteredChapters);
    } catch (e) {
      _chaptersData = ApiResponse.error(e.toString());
    }
    notifyListeners();
  }

  Future<ApiResponse<List<HierarchyNodeData>>> getHierarchyNodes({
    required String type,
    int? parentId,
    String? parentName,
  }) async {
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getHierarchyNodes(
        token: token,
        type: type,
        parentId: parentId,
        parentName: parentName,
      );
      final raw = response[Keys.data];
      final list = raw is List ? raw : <dynamic>[];
      final nodes = list
          .map((value) => HierarchyNodeData.fromJson(
                Map<String, dynamic>.from(value as Map),
              ))
          .toList();
      return ApiResponse.completed(nodes);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  void filterMembersChapter(String value) {
    final query = value.toLowerCase();
    _filteredChapters = _allChapters.where((chapter) {
      final name = chapter.chapterName?.toLowerCase() ?? '';
      return name.contains(query);
    }).toList();

    notifyListeners();
  }

  Future<ApiResponse<List<ChapterMemberData>>> getChapterMembers(
      {required int chapterId}) async {
    _chapterMemberData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getChapterMembers(
        token: token,
        chapterId: chapterId,
      );
      final responseData = (response[Keys.data] as List)
          .map((value) => ChapterMemberData.fromJson(value))
          .toList();
      _chapterMemberData = ApiResponse.completed(responseData);
    } catch (e) {
      _chapterMemberData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _chapterMemberData;
  }

  Future<ApiResponse<ChapterDetailData>> getChapterDetails({
    int? chapterId,
  }) async {
    _chapterDetailData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getChapterDetails(
        token: token,
        chapterId: chapterId,
      );
      final data = response[Keys.data];
      if (data is! Map) {
        throw Exception(data?.toString() ?? 'Chapter not found');
      }
      final responseData =
          ChapterDetailData.fromJson(Map<String, dynamic>.from(data));
      _chapterDetailData = ApiResponse.completed(responseData);
    } catch (e) {
      _chapterDetailData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _chapterDetailData;
  }

  Future<ApiResponse<MemberProfileData>> getSingleMemberProfile(
      {required int memberId}) async {
    _memberProfileData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getSingleMemberProfile(
        token: token,
        memberId: memberId,
      );
      _memberProfileData = ApiResponse.completed(
        MemberProfileData.fromJson(response[Keys.data]),
      );
    } catch (e) {
      _memberProfileData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _memberProfileData;
  }

  Future<ApiResponse> addTeamCall({
    required TeamCallData teamCallData,
    required List<int> teamMemberIds,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addTeamCall(
        token: token,
        teamCallData: teamCallData,
        teamMemberIds: teamMemberIds,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<TeamCallData>>> getTeamCall() async {
    _teamCallData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getTeamCall(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => TeamCallData.fromJson(value))
          .toList();
      _teamCallData = ApiResponse.completed(responseData);
      _filteredTeamCallData = responseData;
      filterTeamCall();
    } catch (e) {
      _teamCallData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _teamCallData;
  }

  Future<ApiResponse> addTraining({
    required TrainingPresentationData trainingData,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addTraining(
        token: token,
        trainingData: trainingData,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> addPresentation({
    required TrainingPresentationData trainingData,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addPresentation(
        token: token,
        trainingData: trainingData,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> addTestimonial({
    required int testimonialWith,
    required int rating,
    required String review,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addTestimonial(
        token: token,
        testimonialWith: testimonialWith,
        rating: rating,
        review: review,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<TrainingPresentationData>>> getTrainingPresentation({
    required String type,
  }) async {
    _trainingPresentationData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getTrainingPresentation(
        token: token,
        type: type,
      );
      final responseData = (response[Keys.data] as List)
          .map((value) => TrainingPresentationData.fromJson(value))
          .toList();
      _trainingPresentationData = ApiResponse.completed(responseData);
      _filteredTrainingPresentationData = responseData;
      filterTrainingPresentation();
    } catch (e) {
      _trainingPresentationData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _trainingPresentationData;
  }

  Future<ApiResponse<List<TrainingPresentationData>>> getScore({
    required String type,
  }) async {
    _trainingPresentationData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getScore(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => TrainingPresentationData.fromJson(value))
          .toList();
      _trainingPresentationData = ApiResponse.completed(responseData);
      _filteredTrainingPresentationData = responseData;
      filterTrainingPresentation();
    } catch (e) {
      _trainingPresentationData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _trainingPresentationData;
  }

  Future<ApiResponse> addAppreciations({
    required int connectionMemberId,
    required String amount,
    required String remarks,
    String? businessType,
    String? referralType,
    String? comments,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addAppreciations(
        token: token,
        connectionMemberId: connectionMemberId,
        amount: amount,
        remarks: remarks,
        businessType: businessType,
        referralType: referralType,
        comments: comments,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> addAppreciationConnection({
    required int connectionId,
    required String amount,
    required String remarks,
  }) async {
    _appreciationResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addAppreciationConnection(
        token: token,
        connectionId: connectionId,
        amount: amount,
        remarks: remarks,
      );
      _appreciationResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _appreciationResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _appreciationResponse;
  }

  Future<ApiResponse<List<AppreciationData>>> getAppreciations() async {
    _appreciationData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getAppreciations(token: token);
      final responseData = (response[Keys.data] as List)
          .map((value) => AppreciationData.fromJson(value))
          .toList();
      _appreciationData = ApiResponse.completed(responseData);
    } catch (e) {
      _appreciationData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _appreciationData;
  }
}
