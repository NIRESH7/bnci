class TeamCallData {
  int? teamCallId;
  String? clientName;
  String? location;
  String? date;
  String? time;
  List<TeamMembers>? teamMembers;

  TeamCallData(
      {this.teamCallId,
      this.clientName,
      this.location,
      this.date,
      this.time,
      this.teamMembers});

  TeamCallData.fromJson(Map<String, dynamic> json) {
    teamCallId = json['teamCallId'];
    clientName = json['clientName'];
    location = json['location'];
    date = json['date'];
    time = json['time'];
    if (json['teamMembers'] != null) {
      teamMembers = <TeamMembers>[];
      json['teamMembers'].forEach((v) {
        teamMembers!.add(TeamMembers.fromJson(v));
      });
    }
  }
}

class TeamMembers {
  String? teamMemberId;
  String? teamMemberName;
  String? teamMemberImage;
  String? teamMemberDesignation;

  TeamMembers(
      {this.teamMemberId,
      this.teamMemberName,
      this.teamMemberImage,
      this.teamMemberDesignation});

  TeamMembers.fromJson(Map<String, dynamic> json) {
    teamMemberId = json['teamMemberId'];
    teamMemberName = json['teamMemberName'];
    teamMemberImage = json['teamMemberImage'];
    teamMemberDesignation = json['teamMemberDesignation'];
  }
}

class TrainingPresentationData {
  int? id;
  int? eventId;
  int? memberId;
  String? location;
  String? title;
  String? date;
  String? time;
  dynamic updatedBy;
  String? type;
  String? status;
  String? createdAt;
  String? updatedAt;
  int? linkedEventId;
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
  String? eventPhotos;
  String? eventStatus;
  String? addedPerson;
  String? addedBy;

  TrainingPresentationData(
      {this.id,
      this.eventId,
      this.memberId,
      this.title,
      this.location,
      this.date,
      this.time,
      this.updatedBy,
      this.type,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.linkedEventId,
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
      this.eventStatus,
      this.addedPerson,
      this.addedBy});

  TrainingPresentationData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    eventId = json['eventId'];
    memberId = json['memberId'];
    title = json['title'];
    location = json['location'];
    date = json['date'];
    time = json['time'];
    updatedBy = json['updatedBy'];
    type = json['type'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    title = json['title'];
    linkedEventId = json['linkedEventId'];
    eventName = json['eventName'];
    eventPlace = json['eventPlace'];
    eventPic = json['eventPic'];
    eventAmount = json['eventAmount'];
    eventDate = json['eventDate'];
    eventTime = json['eventTime'];
    aboutEvent = json['aboutEvent'];
    eventSpeaker = json['eventSpeaker'];
    eventLocationLat = json['eventLocationLat'];
    eventLocationLong = json['eventLocationLong'];
    eventPhotos = json['eventPhotos'];
    eventStatus = json['eventStatus'];
    addedPerson = json['addedPerson'];
    addedBy = json['addedBy'];
  }
}
