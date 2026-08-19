class VisitorsData {
  int? id;
  int? memberId;
  String? visitorPic;
  String? visitorName;
  String? firstName;
  String? lastName;
  String? visitedPlace;
  String? visitorDesignation;
  dynamic frontImage;
  dynamic backImage;
  String? designation;
  String? businessCategory;
  String? companyName;
  String? mobileNumber;
  String? email;
  String? visitDate;
  String? profession;
  String? visitType;
  String? address1;
  String? address2;
  String? addressCountry;
  String? addressState;
  String? addressCity;
  String? postCode;
  int? stateId;
  String? stateName;
  int? chapterId;
  String? chapterName;
  String? memberImage;
  int? invitedBy;
  String? createdAt;
  String? status;
  String? updatedAt;
  WhoInvite? whoInvite;

  VisitorsData(
      {this.id,
      this.memberId,
      this.visitorPic,
      this.visitorName,
      this.firstName,
      this.lastName,
      this.frontImage,
      this.backImage,
      this.visitorDesignation,
      this.status,
      this.designation,
      this.businessCategory,
      this.companyName,
      this.visitedPlace,
      this.mobileNumber,
      this.email,
      this.visitDate,
      this.profession,
      this.visitType,
      this.address1,
      this.address2,
      this.addressCountry,
      this.addressState,
      this.addressCity,
      this.postCode,
      this.stateId,
      this.stateName,
      this.chapterId,
      this.chapterName,
      this.memberImage,
      this.invitedBy,
      this.createdAt,
      this.updatedAt,
      this.whoInvite});

  VisitorsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    visitorPic = json['visitorPic'];
    frontImage = json['frontImage'];
    status = json['status'];
    backImage = json['backImage'];
    visitorName = json['visitorName'];
    firstName = json['firstName']?.toString();
    lastName = json['lastName']?.toString();
    visitorDesignation = json['visitorDesignation'];
    designation = json['designation'];
    businessCategory = json['businessCategory'];
    companyName = json['companyName'];
    visitedPlace = json['visitedPlace'];
    mobileNumber = json['mobileNumber'];
    email = json['email'];
    visitDate = json['visitDate'];
    profession = json['profession']?.toString();
    visitType = json['visitType']?.toString();
    address1 = json['address1']?.toString();
    address2 = json['address2']?.toString();
    addressCountry = json['addressCountry']?.toString();
    addressState = json['addressState']?.toString();
    addressCity = json['addressCity']?.toString();
    postCode = json['postCode']?.toString();
    stateId = json['stateId'] is int
        ? json['stateId']
        : int.tryParse('${json['stateId'] ?? ''}');
    stateName = json['stateName']?.toString();
    chapterId = json['chapterId'] is int
        ? json['chapterId']
        : int.tryParse('${json['chapterId'] ?? ''}');
    chapterName = json['chapterName']?.toString();
    memberImage = json['memberImage'];
    invitedBy = json['invitedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    whoInvite = json['whoInvite'] != null
        ? WhoInvite.fromJson(json['whoInvite'])
        : null;
  }
}

class WhoInvite {
  int? id;
  String? name;
  String? designation;
  String? image;

  WhoInvite({this.id, this.name, this.designation, this.image});

  WhoInvite.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    designation = json['designation'];
    image = json['image'];
  }
}
