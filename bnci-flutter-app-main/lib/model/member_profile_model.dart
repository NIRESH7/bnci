class MemberProfileData {
  Details? details;
  Score? score;

  MemberProfileData({this.details, this.score});

  MemberProfileData.fromJson(Map<String, dynamic> json) {
    details =
        json['details'] != null ? Details.fromJson(json['details']) : null;
    score = json['score'] != null ? Score.fromJson(json['score']) : null;
  }
}

class Details {
  int? id;
  String? name;
  String? image;
  String? phoneNumber;
  String? secondaryPhoneNumber;
  String? address;
  String? dob;
  String? bloodGroup;
  String? emailId;
  String? designation;
  String? businessAddress;
  String? businessDistrict;
  String? businessState;
  String? businessTags;
  String? fcmToken;
  String? status;
  String? assignmentMode;
  int? categoryId;
  String? categoryName;
  int? subCategoryId;
  String? subCategoryName;
  int? roleId;
  String? roleName;
  String? roleType;
  String? chapterName;
  int? chapterId;
  String? country;
  String? state;
  String? district;
  String? regional;
  String? instagramLink;
  String? youtubeLink;
  String? facebookLink;
  String? aboutMeDoc;
  String? countryCode;
  String? stateCode;
  String? districtCode;
  int? countryId;
  int? stateId;
  int? districtId;
  int? cityId;
  Map<String, dynamic>? activityStats;
  String? role;
  String? createdAt;
  String? updatedAt;

  Details({
    this.id,
    this.name,
    this.image,
    this.phoneNumber,
    this.secondaryPhoneNumber,
    this.address,
    this.dob,
    this.bloodGroup,
    this.emailId,
    this.designation,
    this.businessAddress,
    this.businessDistrict,
    this.businessState,
    this.businessTags,
    this.fcmToken,
    this.status,
    this.role,
    this.createdAt,
    this.updatedAt,
    this.assignmentMode,
    this.categoryId,
    this.categoryName,
    this.subCategoryId,
    this.subCategoryName,
    this.roleId,
    this.roleName,
    this.roleType,
    this.chapterName,
    this.chapterId,
    this.country,
    this.state,
    this.district,
    this.regional,
    this.instagramLink,
    this.youtubeLink,
    this.facebookLink,
    this.aboutMeDoc,
    this.countryCode,
    this.stateCode,
    this.districtCode,
    this.countryId,
    this.stateId,
    this.districtId,
    this.cityId,
    this.activityStats,
  });

  Details.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] ?? json['username'];
    image = json['image'];
    phoneNumber = json['phoneNumber'];
    secondaryPhoneNumber = json['secondaryPhoneNumber']?.toString();
    address = json['address'];
    dob = json['dob'];
    bloodGroup = json['bloodGroup'];
    emailId = json['emailId'] ?? json['email'];
    designation = json['designation'];
    businessAddress = json['businessAddress'];
    businessDistrict = json['businessDistrict'];
    businessState = json['businessState'];
    businessTags = json['businessTags'];
    fcmToken = json['fcmToken'];
    status = json['status'];
    role = json['role'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    assignmentMode = json['assignmentMode'];
    categoryId = json['categoryId'];
    categoryName = json['categoryName'];
    subCategoryId = json['subCategoryId'];
    subCategoryName = json['subCategoryName'];
    roleId = json['roleId'];
    roleName = json['roleName'];
    roleType = json['roleType'];
    chapterName = json['chapterName'];
    chapterId = json['chapterId'];
    country = json['country'];
    state = json['state'];
    district = json['district'];
    regional = json['regional'];
    instagramLink = json['instagramLink']?.toString();
    youtubeLink = json['youtubeLink']?.toString();
    facebookLink = json['facebookLink']?.toString();
    aboutMeDoc = json['aboutMeDoc']?.toString();
    countryCode = json['countryCode'];
    stateCode = json['stateCode'];
    districtCode = json['districtCode'];
    countryId = json['countryId'];
    stateId = json['stateId'];
    districtId = json['districtId'];
    cityId = json['cityId'];
    activityStats = json['activityStats'];
  }
}

class Score {
  int? score;
  int? connectionS;
  int? meetups;
  int? businessReceived;
  int? testimonials;

  Score({
    this.score,
    this.connectionS,
    this.meetups,
    this.businessReceived,
    this.testimonials,
  });

  Score.fromJson(Map<String, dynamic> json) {
    score = json['score'];
    connectionS = json['connectionS'];
    meetups = json['meetups'];
    businessReceived = json['businessReceived'];
    testimonials = json['testimonials'];
  }
}
