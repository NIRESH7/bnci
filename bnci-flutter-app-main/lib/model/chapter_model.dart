class ChapterData {
  int? id;
  String? chapterName;
  String? chapterImage;
  String? district;
  String? state;

  ChapterData({this.id, this.chapterName, this.chapterImage, this.district, this.state});

  ChapterData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    chapterName = json['chapterName'];
    chapterImage = json['chapterImage'];
    district = json['district'];
    state = json['state'];
  }
}

class ChapterDetailData {
  int? id;
  int? chapterId;
  int? nodeId;
  String? chapterName;
  String? chapterImage;
  String? country;
  String? state;
  String? district;
  String? regional;
  String? area;
  String? chapterDay;
  String? chapterDayLabel;
  String? approvalStatus;
  String? chapterStatus;
  String? status;
  String? createdBy;
  String? phoneNumber;
  String? email;
  String? username;

  ChapterDetailData({
    this.id,
    this.chapterId,
    this.nodeId,
    this.chapterName,
    this.chapterImage,
    this.country,
    this.state,
    this.district,
    this.regional,
    this.area,
    this.chapterDay,
    this.chapterDayLabel,
    this.approvalStatus,
    this.chapterStatus,
    this.status,
    this.createdBy,
    this.phoneNumber,
    this.email,
    this.username,
  });

  factory ChapterDetailData.fromJson(Map<String, dynamic> json) {
    return ChapterDetailData(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id'] ?? ''}'),
      chapterId: json['chapterId'] is int
          ? json['chapterId']
          : int.tryParse('${json['chapterId'] ?? ''}'),
      nodeId: json['nodeId'] is int
          ? json['nodeId']
          : int.tryParse('${json['nodeId'] ?? ''}'),
      chapterName: json['chapterName']?.toString(),
      chapterImage: json['chapterImage']?.toString(),
      country: json['country']?.toString(),
      state: json['state']?.toString(),
      district: json['district']?.toString(),
      regional: json['regional']?.toString(),
      area: json['area']?.toString(),
      chapterDay: json['chapterDay']?.toString(),
      chapterDayLabel: json['chapterDayLabel']?.toString(),
      approvalStatus: json['approvalStatus']?.toString(),
      chapterStatus: json['chapterStatus']?.toString(),
      status: json['status']?.toString(),
      createdBy: json['createdBy']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      email: json['email']?.toString(),
      username: json['username']?.toString(),
    );
  }

  String get locationLine {
    final parts = <String>[
      if ((area ?? '').isNotEmpty) area!,
      if ((district ?? '').isNotEmpty) district!,
      if ((state ?? '').isNotEmpty) state!,
      if ((country ?? '').isNotEmpty) country!,
    ];
    return parts.join(', ');
  }
}

class ChapterMemberData {
  int? id;
  String? name;
  String? image;
  String? phoneNumber;
  String? designation;
  List<String>? businessTags;
  String? assignmentMode;
  int? categoryId;
  String? categoryName;
  int? subCategoryId;
  String? subCategoryName;
  int? roleId;
  String? roleName;
  String? roleType;

  ChapterMemberData({
    this.id,
    this.name,
    this.image,
    this.phoneNumber,
    this.designation,
    this.businessTags,
    this.assignmentMode,
    this.categoryId,
    this.categoryName,
    this.subCategoryId,
    this.subCategoryName,
    this.roleId,
    this.roleName,
    this.roleType,
  });

  ChapterMemberData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] ?? json['username'];
    image = json['image'];
    phoneNumber = json['phoneNumber'];
    designation = json['designation'];
    if (json['businessTags'] != null) {
      if (json['businessTags'] is List) {
        businessTags = List<String>.from(json['businessTags']);
      } else {
        businessTags = [json['businessTags'].toString()];
      }
    }
    assignmentMode = json['assignmentMode'];
    categoryId = json['categoryId'];
    categoryName = json['categoryName'];
    subCategoryId = json['subCategoryId'];
    subCategoryName = json['subCategoryName'];
    roleId = json['roleId'];
    roleName = json['roleName'];
    roleType = json['roleType'];
  }
}
