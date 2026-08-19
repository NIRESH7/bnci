class BusinessReceivedData {
  int? id;
  int? memberId;
  String? referingMember;
  String? businessRecieved;
  int? referedTo;
  String? referingPersonContact;
  String? connectionDate;
  String? address;
  String? requirements;
  String? note;
  String? referalStatus;
  String? connectionStatus;
  dynamic thanksNote;
  dynamic thanksNoteStatus;
  String? status;
  String? createdAt;
  String? updatedAt;
  WhoGiveBusiness? whoGiveBusiness;
  BusinessReferingMemberDetails? referingMemberDetails;

  BusinessReceivedData({
    this.id,
    this.memberId,
    this.referingMember,
    this.referedTo,
    this.businessRecieved,
    this.referingPersonContact,
    this.connectionDate,
    this.referalStatus,
    this.address,
    this.requirements,
    this.connectionStatus,
    this.thanksNote,
    this.thanksNoteStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.whoGiveBusiness,
    this.referingMemberDetails,
  });

  BusinessReceivedData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    referingMember = json['referingMember'];
    businessRecieved = json['businessRecieved'];
    referedTo = json['referedTo'];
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
    whoGiveBusiness = json['whoGiveBusiness'] != null
        ? WhoGiveBusiness.fromJson(json['whoGiveBusiness'])
        : null;
    referingMemberDetails = json['ReferingMemberDetails'] != null
        ? BusinessReferingMemberDetails.fromJson(json['ReferingMemberDetails'])
        : null;
  }
}

class WhoGiveBusiness {
  int? id;
  String? name;
  String? image;
  String? designation;

  WhoGiveBusiness({this.id, this.name, this.image, this.designation});

  WhoGiveBusiness.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    designation = json['designation'];
  }
}

class BusinessReferingMemberDetails {
  String? referingMember;
  String? referingPersonContact;
  String? connectionDate;
  String? address;
  String? requirements;
  String? note;

  BusinessReferingMemberDetails(
      {this.referingMember,
      this.referingPersonContact,
      this.connectionDate,
      this.address,
      this.requirements,
      this.note});

  BusinessReferingMemberDetails.fromJson(Map<String, dynamic> json) {
    referingMember = json['referingMember'];
    referingPersonContact = json['referingPersonContact'];
    connectionDate = json['connectionDate'];
    address = json['address'];
    requirements = json['requirements'];
    note = json['note'];
  }
}
