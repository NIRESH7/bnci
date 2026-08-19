class MeetupsData {
  List<Meetups>? data;

  MeetupsData({this.data});

  MeetupsData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Meetups>[];
      json['data'].forEach((v) {
        data!.add(Meetups.fromJson(v));
      });
    }
  }
}

class Meetups {
  int? id;
  int? memberId;
  int? meetupWith;
  String? meetupLocation;
  String? discussion;
  String? meetupDate;
  String? status;
  String? createdAt;
  String? updatedAt;
  MeetupMember? meetupMember;
  MeetupMember? member;
  String? invitedBy;
  String? connection;
  String? insideOutside;

  Meetups(
      {this.id,
      this.memberId,
      this.meetupWith,
      this.meetupLocation,
      this.discussion,
      this.meetupDate,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.meetupMember,
      this.member,
      this.invitedBy,
      this.connection,
      this.insideOutside});

  Meetups.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    meetupWith = json['meetupWith'];
    meetupLocation = json['meetupLocation'];
    discussion = json['discussion'];
    meetupDate = json['meetupDate'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    meetupMember = json['MeetupMember'] != null
        ? MeetupMember.fromJson(json['MeetupMember'])
        : null;
    member = json['Member'] != null ? MeetupMember.fromJson(json['Member']) : null;
    invitedBy = json['invitedBy']?.toString();
    connection = json['connection'];
    insideOutside = json['insideOutside'];
  }
}

class MeetupMember {
  int? id;
  String? name;
  String? image;
  String? designation;
  String? phoneNumber;

  MeetupMember(
      {this.id, this.name, this.designation, this.phoneNumber, this.image});

  MeetupMember.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    designation = json['designation'];
    image = json['image'];
    phoneNumber = json['phoneNumber'];
  }
}
