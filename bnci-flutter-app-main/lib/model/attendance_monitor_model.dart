class AttendanceMonitorChapter {
  final int chapterId;
  final int nodeId;
  final String chapterName;
  final String? district;
  final String? area;

  AttendanceMonitorChapter({
    required this.chapterId,
    required this.nodeId,
    required this.chapterName,
    this.district,
    this.area,
  });

  factory AttendanceMonitorChapter.fromJson(Map<String, dynamic> json) {
    return AttendanceMonitorChapter(
      chapterId: json['chapterId'] is int
          ? json['chapterId']
          : int.tryParse(json['chapterId']?.toString() ?? '') ?? 0,
      nodeId: json['nodeId'] is int
          ? json['nodeId']
          : int.tryParse(json['nodeId']?.toString() ?? '') ?? 0,
      chapterName: json['chapterName']?.toString() ?? '',
      district: json['district']?.toString(),
      area: json['area']?.toString(),
    );
  }
}

class SubstituteDetails {
  final String name;
  final String email;
  final String? phoneNumber;

  SubstituteDetails({
    required this.name,
    required this.email,
    this.phoneNumber,
  });

  factory SubstituteDetails.fromJson(Map<String, dynamic> json) {
    return SubstituteDetails(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
    );
  }
}

class AttendanceMonitorRosterMember {
  final int? memberId;
  final String name;
  final String email;
  final String phoneNumber;
  final String image;
  final String designation;
  final String personType;
  final bool canMarkAttendance;
  final String? attendingStatus;
  final String? attendingStatusLabel;
  final String? checkIn;
  final SubstituteDetails? substituteDetails;

  AttendanceMonitorRosterMember({
    this.memberId,
    required this.name,
    this.email = '',
    this.phoneNumber = '',
    required this.image,
    required this.designation,
    required this.personType,
    this.canMarkAttendance = true,
    this.attendingStatus,
    this.attendingStatusLabel,
    this.checkIn,
    this.substituteDetails,
  });

  factory AttendanceMonitorRosterMember.fromJson(Map<String, dynamic> json) {
    SubstituteDetails? sub;
    if (json['substituteDetails'] is Map) {
      sub = SubstituteDetails.fromJson(
        Map<String, dynamic>.from(json['substituteDetails'] as Map),
      );
    }

    return AttendanceMonitorRosterMember(
      memberId: json['memberId'] is int
          ? json['memberId']
          : (json['memberId'] != null
              ? int.tryParse(json['memberId'].toString())
              : null),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      designation: json['designation']?.toString() ?? '',
      personType: json['personType']?.toString() ?? 'member',
      canMarkAttendance: json['canMarkAttendance'] != false,
      attendingStatus: json['attendingStatus']?.toString(),
      attendingStatusLabel: json['attendingStatusLabel']?.toString(),
      checkIn: json['checkIn']?.toString(),
      substituteDetails: sub,
    );
  }
}

class AttendanceRosterSummary {
  final int total;
  final int present;
  final int absent;
  final int medical;
  final int substitute;
  final int notMarked;

  AttendanceRosterSummary({
    required this.total,
    required this.present,
    required this.absent,
    required this.medical,
    required this.substitute,
    required this.notMarked,
  });

  factory AttendanceRosterSummary.fromJson(Map<String, dynamic> json) {
    int readCount(dynamic value) =>
        value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

    return AttendanceRosterSummary(
      total: readCount(json['total']),
      present: readCount(json['present']),
      absent: readCount(json['absent']),
      medical: readCount(json['medical']),
      substitute: readCount(json['substitute']),
      notMarked: readCount(json['notMarked']),
    );
  }
}

class AttendanceMonitorRoster {
  final String message;
  final String date;
  final int chapterId;
  final String chapterName;
  final AttendanceRosterSummary? summary;
  final List<AttendanceMonitorRosterMember> roster;

  AttendanceMonitorRoster({
    this.message = '',
    required this.date,
    required this.chapterId,
    required this.chapterName,
    this.summary,
    required this.roster,
  });

  factory AttendanceMonitorRoster.fromJson(Map<String, dynamic> json) {
    final chapter = json['chapter'] is Map
        ? Map<String, dynamic>.from(json['chapter'] as Map)
        : <String, dynamic>{};
    final rows = json['roster'];

    return AttendanceMonitorRoster(
      message: json['message']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      chapterId: json['chapterId'] is int
          ? json['chapterId']
          : int.tryParse(
                chapter['chapterId']?.toString() ??
                    json['chapterId']?.toString() ??
                    '',
              ) ??
              0,
      chapterName: json['chapterName']?.toString() ??
          chapter['chapterName']?.toString() ??
          '',
      summary: json['summary'] is Map
          ? AttendanceRosterSummary.fromJson(
              Map<String, dynamic>.from(json['summary'] as Map),
            )
          : null,
      roster: rows is List
          ? rows
              .map((e) => AttendanceMonitorRosterMember.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
    );
  }
}
