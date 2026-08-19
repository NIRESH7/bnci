import 'package:bnci/utils/member_search_filter.dart';

class MembersData {
  List<Member>? data;

  MembersData({this.data});

  MembersData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Member>[];
      json['data'].forEach((v) {
        data!.add(Member.fromJson(v));
      });
    }
  }
}

class Member {
  int? id;
  String? image;
  String? name;
  String? designation;
  String? phoneNumber;
  int? chapterId;
  String? chapterName;
  String? companyName;
  List<String>? businessTags;
  String? address;
  String? city;
  String? country;
  String? state;
  String? district;
  String? role;
  String? roleName;
  String? roleType;
  String? status;

  Member(
      {this.id,
      this.image,
      this.name,
      this.designation,
      this.phoneNumber,
      this.companyName,
      this.businessTags,
      this.chapterId,
      this.chapterName,
      this.address,
      this.city,
      this.country,
      this.state,
      this.district,
      this.role,
      this.roleName,
      this.roleType,
      this.status});

  Member.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId is num) {
      id = rawId.toInt();
    } else if (rawId != null) {
      id = int.tryParse(rawId.toString());
    } else {
      id = null;
    }
    image = json['image'];
    name = json['name'];
    designation = json['designation'];
    businessTags = List<String>.from(json['businessTags'] ?? []);
    phoneNumber = json['phoneNumber'];
    companyName = json['companyName'];
    chapterId = json['chapterId'] is int
        ? json['chapterId']
        : (json['chapterId'] != null
            ? int.tryParse(json['chapterId'].toString())
            : null);
    chapterName = json['chapterName'];
    address = json['address'];
    city = json['city'];
    country = json['country']?.toString();
    state = json['state']?.toString();
    district = json['district'];
    role = json['role']?.toString();
    roleName = json['roleName']?.toString();
    roleType = json['roleType']?.toString();
    status = json['status']?.toString();
  }

  bool get hasAssignedChapter {
    final name = chapterName?.trim().toLowerCase() ?? '';
    if (name.isEmpty ||
        name == '-' ||
        name == 'no chapter assigned' ||
        name == 'n/a') {
      return false;
    }
    return true;
  }

  String get locationLabel {
    final districtName = (district ?? '').trim();
    if (hasAssignedChapter) {
      final chapter = chapterName!.trim();
      if (districtName.isNotEmpty &&
          districtName.toLowerCase() != chapter.toLowerCase()) {
        return '$chapter • $districtName';
      }
      return chapter;
    }
    return districtName;
  }

  bool get isActiveForConnection {
    final s = status?.trim().toLowerCase() ?? '';
    // Older API responses may omit status — treat as active.
    if (s.isEmpty) return true;
    return s == 'active';
  }

  bool get isExcludedFromMemberSearch => MemberSearchFilter.isExcludedRole(
        role: role,
        roleName: roleName,
        roleType: roleType,
        name: name,
      );
}
