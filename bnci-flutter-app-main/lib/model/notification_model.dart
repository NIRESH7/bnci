class NotificationData {
  int? id;
  int? userId;
  String? msgTitle;
  String? msgImage;
  dynamic msgLink;
  String? msgDesc;
  String? msgType;
  String? msgStatus;
  String? readStatus;
  String? createdAt;
  String? updatedAt;

  NotificationData(
      {this.id,
      this.userId,
      this.msgTitle,
      this.msgImage,
      this.msgLink,
      this.msgDesc,
      this.msgType,
      this.msgStatus,
      this.readStatus,
      this.createdAt,
      this.updatedAt});

  NotificationData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    msgTitle = json['msgTitle'];
    msgImage = json['msgImage'];
    msgLink = json['msgLink'];
    msgDesc = json['msgDesc'];
    msgType = json['msgType'];
    msgStatus = json['msgStatus'];
    readStatus = json['readStatus'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}
