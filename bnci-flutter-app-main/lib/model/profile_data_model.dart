class ProfileData {
  int? id;
  int? chapterId;
  String? name;
  dynamic image;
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
  String? companyName;
  String? companyLogo;
  String? companyRegistrationDate;
  int? companyAgeYears;
  String? status;
  String? role;
  String? createdAt;
  String? updatedAt;
  String? assignmentMode;
  int? categoryId;
  String? categoryName;
  int? subCategoryId;
  String? subCategoryName;
  int? roleId;
  String? roleName;
  String? roleType;
  String? chapterName;
  String? chapterDistrict;
  String? country;
  String? state;
  String? instagramLink;
  String? youtubeLink;
  String? facebookLink;
  String? aboutMeDoc;
  bool isAttendanceMonitor = false;
  List<AssignedChapter> assignedChapters = [];

  ProfileData(
      {this.id,
      this.chapterId,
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
      this.companyName,
      this.companyLogo,
      this.companyRegistrationDate,
      this.companyAgeYears,
      this.status,
      this.role,
      this.createdAt,
      this.updatedAt,
      this.chapterName,
      this.chapterDistrict,
      this.country,
      this.state,
      this.instagramLink,
      this.youtubeLink,
      this.facebookLink,
      this.aboutMeDoc,
      this.assignmentMode,
      this.categoryId,
      this.categoryName,
      this.subCategoryId,
      this.subCategoryName,
      this.roleId,
      this.roleName,
      this.roleType,
      this.isAttendanceMonitor = false,
      this.assignedChapters = const []});

  ProfileData.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : (json['id'] != null ? int.tryParse(json['id'].toString()) : null);
    chapterId = json['chapterId'] is int ? json['chapterId'] : (json['chapterId'] != null ? int.tryParse(json['chapterId'].toString()) : null);
    if (chapterId == null && json['chapterNodeId'] != null) {
      chapterId = json['chapterNodeId'] is int
          ? json['chapterNodeId']
          : int.tryParse(json['chapterNodeId'].toString());
    }
    if (chapterId == null && json['chapterUserId'] != null) {
      chapterId = json['chapterUserId'] is int
          ? json['chapterUserId']
          : int.tryParse(json['chapterUserId'].toString());
    }
    name = json['name'] ?? json['username'];
    image = json['image'];
    phoneNumber = json['phoneNumber'];
    secondaryPhoneNumber = json['secondaryPhoneNumber'];
    address = json['address'];
    dob = json['dob'];
    bloodGroup = json['bloodGroup'];
    emailId = json['emailId'] ?? json['email'];
    designation = json['designation'];
    businessAddress = json['businessAddress'];
    businessDistrict = json['businessDistrict'];
    businessState = json['businessState'];
    businessTags = json['businessTags'];
    companyName = json['companyName'];
    companyLogo = json['companyLogo'];
    companyRegistrationDate = json['companyRegistrationDate'];
    companyAgeYears = json['companyAgeYears'] is int ? json['companyAgeYears'] : (json['companyAgeYears'] != null ? int.tryParse(json['companyAgeYears'].toString()) : null);
    status = json['status'];
    role = json['role'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    chapterName = json['chapterName'];
    if (role == 'attendanceMonitor') {
      chapterId = null;
      chapterName = null;
    } else if ((chapterName == null || chapterName!.isEmpty) &&
        json['assignedChapters'] is List &&
        (json['assignedChapters'] as List).isNotEmpty) {
      final first = (json['assignedChapters'] as List).first;
      if (first is Map) {
        chapterName = first['chapterName']?.toString();
        if (chapterId == null && first['chapterNodeId'] != null) {
          chapterId = first['chapterNodeId'] is int
              ? first['chapterNodeId']
              : int.tryParse(first['chapterNodeId'].toString());
        }
      }
    }
    chapterDistrict = json['chapterDistrict']?.toString() ??
        json['district']?.toString() ??
        json['region']?.toString() ??
        json['regional']?.toString() ??
        json['businessDistrict']?.toString();
    country = json['country']?.toString();
    state = json['state']?.toString();
    instagramLink = json['instagramLink']?.toString();
    youtubeLink = json['youtubeLink']?.toString();
    facebookLink = json['facebookLink']?.toString();
    aboutMeDoc = json['aboutMeDoc']?.toString();
    assignmentMode = json['assignmentMode'];
    categoryId = json['categoryId'] is int ? json['categoryId'] : (json['categoryId'] != null ? int.tryParse(json['categoryId'].toString()) : null);
    categoryName = json['categoryName'];
    subCategoryId = json['subCategoryId'] is int ? json['subCategoryId'] : (json['subCategoryId'] != null ? int.tryParse(json['subCategoryId'].toString()) : null);
    subCategoryName = json['subCategoryName'];
    roleId = json['roleId'] is int ? json['roleId'] : (json['roleId'] != null ? int.tryParse(json['roleId'].toString()) : null);
    roleName = json['roleName'];
    roleType = json['roleType'];
    isAttendanceMonitor = json['isAttendanceMonitor'] == true;
    final chaptersJson = json['assignedChapters'];
    assignedChapters = chaptersJson is List
        ? chaptersJson
            .map((e) => AssignedChapter.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList()
        : [];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    data['phoneNumber'] = phoneNumber;
    data['secondaryPhoneNumber'] = secondaryPhoneNumber;
    data['address'] = address;
    data['dob'] = dob;
    data['bloodGroup'] = bloodGroup;
    data['emailId'] = emailId;
    data['designation'] = designation;
    data['businessAddress'] = businessAddress;
    data['businessDistrict'] = businessDistrict;
    data['businessState'] = businessState;
    data['businessTags'] = businessTags;
    data['status'] = status;
    data['role'] = role;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['chapterName'] = chapterName;
    data['chapterDistrict'] = chapterDistrict;
    data['country'] = country;
    data['state'] = state;
    data['instagramLink'] = instagramLink;
    data['youtubeLink'] = youtubeLink;
    data['facebookLink'] = facebookLink;
    data['aboutMeDoc'] = aboutMeDoc;
    return data;
  }
}

class AssignedChapter {
  final int chapterId;
  final int nodeId;
  final String chapterName;
  final String? district;
  final String? area;

  AssignedChapter({
    required this.chapterId,
    required this.nodeId,
    required this.chapterName,
    this.district,
    this.area,
  });

  factory AssignedChapter.fromJson(Map<String, dynamic> json) {
    return AssignedChapter(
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

class BusinessTagsData {
  String? tagName;

  BusinessTagsData({this.tagName});

  BusinessTagsData.fromJson(Map<String, dynamic> json) {
    tagName = json['tagName'];
  }
}
