class SlipStatsData {
  int? chapterDay;
  String? chapterDayLabel;
  ChapterWeekSlips? chapterWeek;
  SlipStatsWindows? windows;

  SlipStatsData({
    this.chapterDay,
    this.chapterDayLabel,
    this.chapterWeek,
    this.windows,
  });

  factory SlipStatsData.fromJson(Map<String, dynamic> json) {
    return SlipStatsData(
      chapterDay: _asIntOrNull(json['chapterDay']),
      chapterDayLabel: json['chapterDayLabel']?.toString(),
      chapterWeek: json['chapterWeek'] is Map<String, dynamic>
          ? ChapterWeekSlips.fromJson(
              Map<String, dynamic>.from(json['chapterWeek'] as Map))
          : null,
      windows: json['windows'] is Map<String, dynamic>
          ? SlipStatsWindows.fromJson(
              Map<String, dynamic>.from(json['windows'] as Map))
          : null,
    );
  }
}

class ChapterWeekSlips {
  String? periodStart;
  String? periodEnd;
  String? meetingDate;
  num tcbb;
  int connectionsGiven;
  int referralsGiven;
  int connectionsReceived;
  int referralsReceived;
  int ceus;
  int personalMeet;

  ChapterWeekSlips({
    this.periodStart,
    this.periodEnd,
    this.meetingDate,
    this.tcbb = 0,
    this.connectionsGiven = 0,
    this.referralsGiven = 0,
    this.connectionsReceived = 0,
    this.referralsReceived = 0,
    this.ceus = 0,
    this.personalMeet = 0,
  });

  /// Alias for UI label "Personal Meet".
  int get pm => personalMeet;

  int get totalConnectionsGiven => connectionsGiven + referralsGiven;

  int get totalConnectionsReceived =>
      connectionsReceived + referralsReceived;

  factory ChapterWeekSlips.fromJson(Map<String, dynamic> json) {
    return ChapterWeekSlips(
      periodStart: json['periodStart']?.toString(),
      periodEnd: json['periodEnd']?.toString(),
      meetingDate: json['meetingDate']?.toString(),
      tcbb: _asNum(json['tcbb'] ?? json['tyfcbGiven'] ?? json['tyfcbs']),
      connectionsGiven: _asInt(
        json['connectionsGiven'] ?? json['connections'],
      ),
      referralsGiven: _asInt(
        json['referralsGiven'] ?? json['referrals'],
      ),
      connectionsReceived: _asInt(json['connectionsReceived']),
      referralsReceived: _asInt(json['referralsReceived']),
      ceus: _asInt(json['ceus']),
      personalMeet: _asInt(
        json['pm'] ?? json['personalMeet'] ?? json['oneToOnes'],
      ),
    );
  }

  String get periodLabel {
    if (periodStart == null || periodEnd == null) return '';
    return '${_formatDate(periodStart!)} – ${_formatDate(periodEnd!)}';
  }

  static String _formatDate(String ymd) {
    final parts = ymd.split('-');
    if (parts.length != 3) return ymd;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

class SlipStatsWindows {
  SlipStatsWindow? thisMonth;
  SlipStatsWindow? last6Months;
  SlipStatsWindow? lifetime;

  SlipStatsWindows({
    this.thisMonth,
    this.last6Months,
    this.lifetime,
  });

  factory SlipStatsWindows.fromJson(Map<String, dynamic> json) {
    return SlipStatsWindows(
      thisMonth: _parseWindow(json['thisMonth'] ?? json['last3Months']),
      last6Months: _parseWindow(json['last6Months']),
      lifetime: _parseWindow(json['lifetime']),
    );
  }

  static SlipStatsWindow? _parseWindow(dynamic raw) {
    if (raw is! Map) return null;
    return SlipStatsWindow.fromJson(Map<String, dynamic>.from(raw));
  }

  SlipStatsWindow windowForTab(SlipStatsPeriod period) {
    switch (period) {
      case SlipStatsPeriod.thisMonth:
        return thisMonth ?? SlipStatsWindow.empty();
      case SlipStatsPeriod.last6Months:
        return last6Months ?? SlipStatsWindow.empty();
      case SlipStatsPeriod.lifetime:
        return lifetime ?? SlipStatsWindow.empty();
    }
  }
}

enum SlipStatsPeriod { thisMonth, last6Months, lifetime }

class SlipStatsWindow {
  String? startDate;
  String? endDate;
  int personalMeet;
  int connectionsGiven;
  int referralsGiven;
  int connectionsReceived;
  int referralsReceived;
  num tcbb;

  SlipStatsWindow({
    this.startDate,
    this.endDate,
    this.personalMeet = 0,
    this.connectionsGiven = 0,
    this.referralsGiven = 0,
    this.connectionsReceived = 0,
    this.referralsReceived = 0,
    this.tcbb = 0,
  });

  /// Alias for UI label "PM".
  int get pm => personalMeet;

  int get totalConnectionsGiven => connectionsGiven + referralsGiven;

  int get totalConnectionsReceived =>
      connectionsReceived + referralsReceived;

  factory SlipStatsWindow.empty() => SlipStatsWindow();

  factory SlipStatsWindow.fromJson(Map<String, dynamic> json) {
    return SlipStatsWindow(
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      personalMeet: _asInt(
        json['pm'] ?? json['personalMeet'] ?? json['oneToOnes'],
      ),
      connectionsGiven: _asInt(
        json['connectionsGiven'] ?? json['connections'],
      ),
      referralsGiven: _asInt(
        json['referralsGiven'] ?? json['referrals'],
      ),
      connectionsReceived: _asInt(json['connectionsReceived']),
      referralsReceived: _asInt(json['referralsReceived']),
      tcbb: _asNum(json['tcbb'] ?? json['tyfcbGiven'] ?? json['tyfcbs']),
    );
  }
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  return _asInt(value);
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

num _asNum(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value;
  return num.tryParse(value.toString()) ?? 0;
}
