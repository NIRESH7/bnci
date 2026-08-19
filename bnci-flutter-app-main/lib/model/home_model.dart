import 'dart:convert';

class HomeData {
  String? memberName;
  String? memberImage;
  String? paymentMessage;
  Score? score;
  List<Banner>? banner;
  WeeklyOverview? weeklyOverview;
  List<UpcomingEvent>? upcomingEvents;
  List<UpcomingEvent>? completedEvents;

  HomeData({
    this.memberName,
    this.memberImage,
    this.paymentMessage,
    this.score,
    this.banner,
    this.weeklyOverview,
    this.upcomingEvents,
    this.completedEvents,
  });

  HomeData.fromJson(Map<String, dynamic> json) {
    memberName = json['memberName'];
    memberImage = json['memberImage'];
    paymentMessage = json['paymentMessage'];
    score = json['score'] != null ? Score.fromJson(json['score']) : null;
    if (json['banner'] != null) {
      banner = <Banner>[];
      json['banner'].forEach((v) {
        banner!.add(Banner.fromJson(v));
      });
    }
    weeklyOverview = json['weeklyOverview'] != null
        ? WeeklyOverview.fromJson(json['weeklyOverview'])
        : null;
    if (json['upcomingEvents'] != null) {
      upcomingEvents = <UpcomingEvent>[];
      json['upcomingEvents'].forEach((v) {
        upcomingEvents!.add(UpcomingEvent.fromJson(v));
      });
    }
    if (json['completedEvents'] != null) {
      completedEvents = <UpcomingEvent>[];
      json['completedEvents'].forEach((v) {
        completedEvents!.add(UpcomingEvent.fromJson(v));
      });
    }
  }
}

class Score {
  String? startDate;
  String? endDate;
  bool? allTime;
  int? chapterId;
  int? memberId;
  int? meetUp;
  int? connection;
  int? connects;
  int? connections;
  int? businessReceived;
  int? appreciation;
  int? training;
  int? testimonial;
  int? teamCall;
  int? guest;
  int? presentation;
  int? attendance;
  int? totalScore;
  int? maxScore;
  Breakdown? breakdown;

  Score(
      {this.startDate,
      this.endDate,
      this.allTime,
      this.chapterId,
      this.memberId,
      this.meetUp,
      this.connection,
      this.connects,
      this.connections,
      this.businessReceived,
      this.appreciation,
      this.training,
      this.testimonial,
      this.teamCall,
      this.guest,
      this.presentation,
      this.attendance,
      this.totalScore,
      this.maxScore,
      this.breakdown});

  Score.fromJson(Map<String, dynamic> json) {
    startDate = json['startDate'];
    endDate = json['endDate'];
    allTime = json['allTime'];
    chapterId = json['chapterId'];
    memberId = json['memberId'];
    meetUp = json['meetUp'];
    connection = json['connection'] is int
        ? json['connection']
        : int.tryParse('${json['connection'] ?? ''}');
    connects = json['connects'] is int
        ? json['connects']
        : int.tryParse('${json['connects'] ?? ''}');
    connections = json['connections'] is int
        ? json['connections']
        : int.tryParse('${json['connections'] ?? ''}');
    connections ??= connection ?? connects;
    businessReceived = json['businessReceived'];
    appreciation = json['appreciation'];
    training = json['training'];
    testimonial = json['testimonial'];
    teamCall = json['teamCall'];
    guest = json['guest'];
    presentation = json['presentation'];
    attendance = json['attendance'];
    totalScore = json['total_score'];
    maxScore = json['max_score'];
    breakdown = json['breakdown'] != null
        ? new Breakdown.fromJson(json['breakdown'])
        : null;
  }
}

class Breakdown {
  int? connection;
  int? attendance;
  int? teamCall;
  int? onTime;
  int? guestVisitors;
  int? presentation;
  int? appreciation;
  int? training;
  int? testimonial;
  int? meetup;

  Breakdown(
      {this.connection,
      this.attendance,
      this.teamCall,
      this.onTime,
      this.guestVisitors,
      this.presentation,
      this.appreciation,
      this.training,
      this.testimonial,
      this.meetup});

  Breakdown.fromJson(Map<String, dynamic> json) {
    connection = json['connection'];
    attendance = json['attendance'];
    teamCall = json['team_call'];
    onTime = json['on_time'];
    guestVisitors = json['guest_visitors'];
    presentation = json['presentation'];
    appreciation = json['appreciation'];
    training = json['training'];
    testimonial = json['testimonial'];
    meetup = json['meetup'];
  }
}

class Banner {
  int? id;
  String? image;

  Banner({this.id, this.image});

  Banner.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
  }
}

class WeeklyOverview {
  int? connections;
  int? meetups;
  int? business;
  int? testimonials;
  int? appreciation;
  int? guest;

  WeeklyOverview({
    this.connections,
    this.meetups,
    this.business,
    this.testimonials,
    this.appreciation,
    this.guest,
  });

  WeeklyOverview.fromJson(Map<String, dynamic> json) {
    connections = json['connections'];
    meetups = json['meetups'];
    business = json['business'];
    testimonials = json['testimonials'];
    appreciation = json['appreciation'];
    guest = json['guest'];
  }
}

class UpcomingEvent {
  int? id;
  String? eventName;
  String? eventPlace;
  String? eventPic;
  int? eventAmount;
  String? eventDate;
  String? eventTime;
  String? aboutEvent;
  String? eventSpeaker;
  String? eventLocationLat;
  String? eventLocationLong;
  List<String>? eventPhotos;
  String? status;
  String? addedPerson;
  String? addedBy;
  String? chapterName;
  DateTime? createdAt;
  String? updatedAt;

  UpcomingEvent({
    this.id,
    this.eventName,
    this.eventPlace,
    this.eventPic,
    this.eventAmount,
    this.eventDate,
    this.eventTime,
    this.aboutEvent,
    this.eventSpeaker,
    this.eventLocationLat,
    this.eventLocationLong,
    this.eventPhotos,
    this.status,
    this.addedPerson,
    this.addedBy,
    this.chapterName,
    this.createdAt,
    this.updatedAt,
  });

  factory UpcomingEvent.fromJson(Map<String, dynamic> json) {
    final images = _parseEventImages(json['eventPic'], json['eventPhotos']);
    final eventNameRaw = json['eventName'];
    final aboutEventRaw = json['aboutEvent'];

    return UpcomingEvent(
      id: json['id'],
      eventName: _replaceBranding(_asNullableString(eventNameRaw)),
      eventPlace: _asNullableString(json['eventPlace']),
      eventPic: images.isNotEmpty ? images.first : null,
      eventAmount: json['eventAmount'] is int
          ? json['eventAmount']
          : int.tryParse('${json['eventAmount'] ?? ''}'),
      eventDate: _asNullableString(json['eventDate']),
      eventTime: _asNullableString(json['eventTime']),
      aboutEvent: _replaceBranding(_asNullableString(aboutEventRaw)),
      eventSpeaker: _asNullableString(json['eventSpeaker']),
      eventLocationLat: _asNullableString(json['eventLocationLat']),
      eventLocationLong: _asNullableString(json['eventLocationLong']),
      eventPhotos: images.isEmpty ? null : images,
      status: _asNullableString(json['status']),
      addedPerson: _asNullableString(json['addedPerson']),
      addedBy: _asNullableString(json['addedBy']),
      chapterName: _asNullableString(json['chapterName']),
      createdAt:
          json['createdAt'] != null ? DateTime.tryParse('${json['createdAt']}') : null,
      updatedAt: _asNullableString(json['updatedAt']),
    );
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    if (value is List) return value.isEmpty ? null : value.first.toString();
    return value.toString();
  }

  static String? _replaceBranding(String? value) {
    if (value == null) return null;
    return value
        .replaceAll(RegExp(r'Unicorn Business Summit', caseSensitive: false), 'BNCI SUMMIT')
        .replaceAll(RegExp(r'Bnci summit', caseSensitive: false), 'BNCI SUMMIT')
        .replaceAll(RegExp(r'Unicorn Business Club', caseSensitive: false), 'BNCI');
  }

  static List<String> _parseEventImages(dynamic eventPic, dynamic eventPhotos) {
    final urls = <String>[];

    void addUrl(String? url) {
      if (url == null || url.isEmpty || urls.contains(url)) return;
      urls.add(url);
    }

    if (eventPic is List) {
      for (final item in eventPic) {
        addUrl(item?.toString());
      }
    } else {
      addUrl(_asNullableString(eventPic));
    }

    if (eventPhotos is List) {
      for (final item in eventPhotos) {
        addUrl(item?.toString());
      }
    } else if (eventPhotos is String && eventPhotos.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(eventPhotos);
        if (decoded is List) {
          for (final item in decoded) {
            addUrl(item?.toString());
          }
        } else {
          addUrl(eventPhotos);
        }
      } catch (_) {
        addUrl(eventPhotos);
      }
    }

    return urls;
  }
}

class SubscriptionData {
  bool? isConfigured;
  bool? isValid;
  String? validFrom;
  String? validTo;
  String? renewalDate;
  String? lastPaymentDate;
  String? paymentMode;
  dynamic configMonth;
  int? configDay;
  String? memberStatus;
  String? paymentStatus;
  int? daysUntilExpiry;
  bool? renewalReminderDue;

  SubscriptionData(
      {this.isConfigured,
      this.isValid,
      this.validFrom,
      this.validTo,
      this.renewalDate,
      this.lastPaymentDate,
      this.paymentMode,
      this.configMonth,
      this.configDay,
      this.memberStatus,
      this.paymentStatus,
      this.daysUntilExpiry,
      this.renewalReminderDue});

  SubscriptionData.fromJson(Map<String, dynamic> json) {
    isConfigured = json['isConfigured'];
    isValid = json['isValid'];
    validFrom = json['validFrom'];
    validTo = json['validTo'];
    renewalDate = json['renewalDate'];
    lastPaymentDate = json['lastPaymentDate'];
    paymentMode = json['paymentMode'];
    configMonth = json['configMonth'];
    configDay = json['configDay'];
    memberStatus = json['memberStatus'];
    paymentStatus = json['paymentStatus'];
    daysUntilExpiry = json['daysUntilExpiry'];
    renewalReminderDue = json['renewalReminderDue'];
  }
}

class AppreciationData {
  int? id;
  int? myId;
  int? connectionMemberId;
  dynamic connectionId;
  String? businessAmount;
  String? remarks;
  String? status;
  String? createdAt;
  String? updatedAt;
  int? giverId;
  String? giverName;
  String? giverCompanyName;
  String? receiverCompanyName;
  String? giverImage;
  String? giverDesignation;
  int? receiverId;
  String? receiverName;
  String? receiverImage;
  String? receiverDesignation;
  String? type;
  String? insideOutside;

  AppreciationData(
      {this.id,
      this.myId,
      this.connectionMemberId,
      this.connectionId,
      this.businessAmount,
      this.remarks,
      this.giverCompanyName,
      this.receiverCompanyName,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.giverId,
      this.giverName,
      this.giverImage,
      this.giverDesignation,
      this.receiverId,
      this.receiverName,
      this.receiverImage,
      this.receiverDesignation,
      this.type,
      this.insideOutside});

  AppreciationData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    myId = json['myId'];
    connectionMemberId = json['connectionMemberId'];
    connectionId = json['connectionId'];
    businessAmount = json['businessAmount'];
    giverCompanyName = json['giverCompanyName'];
    receiverCompanyName = json['receiverCompanyName'];
    remarks = json['remarks'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    giverId = json['giverId'];
    giverName = json['giverName'];
    giverImage = json['giverImage'];
    giverDesignation = json['giverDesignation'];
    receiverId = json['receiverId'];
    receiverName = json['receiverName'];
    receiverImage = json['receiverImage'];
    receiverDesignation = json['receiverDesignation'];
    type = json['type'];
    insideOutside = json['insideOutside'];
  }
}

