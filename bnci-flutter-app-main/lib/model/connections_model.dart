class ConnectionsData {
  List<Connections>? data;

  ConnectionsData({this.data});

  ConnectionsData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Connections>[];
      json['data'].forEach((v) {
        data!.add(Connections.fromJson(v));
      });
    }
  }
}

class Connections {
  int? id;
  int? memberId;
  String? referingMember;
  int? referedTo;
  String? referingPersonContact;
  String? connectionDate;
  String? referalStatus;
  String? address;
  String? requirements;
  String? note;
  String? connection;
  String? connectionStatus;
  dynamic thanksNote;
  dynamic thanksNoteStatus;
  String? status;
  String? createdAt;
  String? updatedAt;
  String? location;
  String? referralType;
  String? referralRating;
  String? insideOutside;
  ReferingMemberDetails? referingMemberDetails;
  ReferedToMemberDetails? referedToMemberDetails;

  Connections(
      {this.id,
      this.memberId,
      this.referingMember,
      this.referedTo,
      this.referingPersonContact,
      this.connectionDate,
      this.referalStatus,
      this.connection,
      this.address,
      this.requirements,
      this.note,
      this.connectionStatus,
      this.thanksNote,
      this.thanksNoteStatus,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.location,
      this.referralType,
      this.referralRating,
      this.insideOutside,
      this.referingMemberDetails,
      this.referedToMemberDetails});

  Connections.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse('${json['id'] ?? ''}');
    memberId = json['memberId'] is int
        ? json['memberId']
        : int.tryParse('${json['memberId'] ?? ''}');
    referingMember = json['referingMember']?.toString();
    referedTo = json['referedTo'] is int
        ? json['referedTo']
        : int.tryParse('${json['referedTo'] ?? ''}');
    connection = json['connection'];
    note = json['note'];
    referingPersonContact = json['referingPersonContact'];
    connectionDate = json['connectionDate'];
    referalStatus = json['referalStatus'];
    address = json['address'];
    requirements = json['requirements'];
    connectionStatus = json['connectionStatus'];
    thanksNote = json['thanksNote'];
    thanksNoteStatus = json['thanksNoteStatus'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    location = json['location'];
    referralType = json['referralType'];
    referralRating = json['referralRating'];
    insideOutside = json['insideOutside'];
    referingMemberDetails = json['ReferingMemberDetails'] != null
        ? ReferingMemberDetails.fromJson(json['ReferingMemberDetails'])
        : null;
    referedToMemberDetails = json['ReferedToMemberDetails'] != null
        ? ReferedToMemberDetails.fromJson(json['ReferedToMemberDetails'])
        : null;
  }
}

class ReferingMemberDetails {
  String? referingMember;
  String? referingPersonContact;
  String? connectionDate;
  String? address;
  String? requirements;
  String? note;

  ReferingMemberDetails({
    this.referingMember,
    this.referingPersonContact,
    this.connectionDate,
    this.address,
    this.requirements,
    this.note,
  });

  ReferingMemberDetails.fromJson(Map<String, dynamic> json) {
    referingMember = json['referingMember'];
    referingPersonContact = json['referingPersonContact'];
    connectionDate = json['connectionDate'];
    address = json['address'];
    requirements = json['requirements'];
    note = json['note'];
  }
}

class ReferedToMemberDetails {
  int? id;
  String? name;
  String? image;
  String? designation;
  String? phoneNumber;

  ReferedToMemberDetails(
      {this.id, this.name, this.image, this.designation, this.phoneNumber});

  ReferedToMemberDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    designation = json['designation'];
    phoneNumber = json['phoneNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    data['designation'] = designation;
    data['phoneNumber'] = phoneNumber;
    return data;
  }
}
