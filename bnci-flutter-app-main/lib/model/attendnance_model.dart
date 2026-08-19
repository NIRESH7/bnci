class SubstituteData {
  int? id;
  int? memberId;
  String? attendeeName;
  String? mobileNumber;
  String? attendingDate;
  String? attendingStatus;
  String? createdAt;
  String? updatedAt;

  SubstituteData(
      {this.id,
      this.memberId,
      this.attendeeName,
      this.mobileNumber,
      this.attendingDate,
      this.attendingStatus,
      this.createdAt,
      this.updatedAt});

  SubstituteData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    attendeeName = json['attendeeName'];
    mobileNumber = json['mobileNumber'];
    attendingDate = json['attendingDate'];
    attendingStatus = json['attendingStatus'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}

class AttendanceSubstituteDetails {
  String? name;
  String? phoneNumber;

  AttendanceSubstituteDetails({this.name, this.phoneNumber});

  AttendanceSubstituteDetails.fromJson(Map<String, dynamic> json) {
    name = json['name']?.toString();
    phoneNumber = json['phoneNumber']?.toString();
  }
}

class AttendanceData {
  int? id;
  int? memberId;
  int? chapterId;
  int? qrId;
  String? checkIn;
  String? checkOut;
  String? date;
  String? attendingStatus;
  String? createdAt;
  String? updatedAt;
  AttendanceSubstituteDetails? substituteDetails;

  AttendanceData(
      {this.id,
      this.memberId,
      this.chapterId,
      this.qrId,
      this.checkIn,
      this.checkOut,
      this.date,
      this.attendingStatus,
      this.createdAt,
      this.updatedAt,
      this.substituteDetails});

  AttendanceData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    chapterId = json['chapterId'];
    qrId = json['qrId'];
    checkIn = json['checkIn'];
    checkOut = json['checkOut'];
    date = json['date'];
    attendingStatus = json['attendingStatus'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    if (json['substituteDetails'] is Map) {
      substituteDetails = AttendanceSubstituteDetails.fromJson(
        Map<String, dynamic>.from(json['substituteDetails'] as Map),
      );
    }
  }
}
