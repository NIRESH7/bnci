class TestimonialData {
  int? id;
  int? memberId;
  int? referingMember;
  int? referedTo;
  String? referingPersonContact;
  String? connectionDate;
  String? referalStatus;
  String? address;
  String? requirements;
  String? connectionStatus;
  String? thanksNote;
  String? thanksNoteStatus;
  String? status;
  String? createdAt;
  String? updatedAt;
  TestimonialReferringMemberDetails? referingMemberDetails;
  TestimonialReferringMemberDetails? referedToMemberDetails;

  TestimonialData(
      {this.id,
      this.memberId,
      this.referingMember,
      this.referedTo,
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
      this.referingMemberDetails,
      this.referedToMemberDetails});

  TestimonialData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    referingMember = json['referingMember'];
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
    referingMemberDetails = json['ReferingMemberDetails'] != null
        ? TestimonialReferringMemberDetails.fromJson(
            json['ReferingMemberDetails'])
        : null;
    referedToMemberDetails = json['ReferedToMemberDetails'] != null
        ? TestimonialReferringMemberDetails.fromJson(
            json['ReferedToMemberDetails'])
        : null;
  }
}

class TestimonialReferringMemberDetails {
  int? id;
  String? name;
  String? designation;
  String? image;

  TestimonialReferringMemberDetails(
      {this.id, this.name, this.designation, this.image});

  TestimonialReferringMemberDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    designation = json['designation'];
    image = json['image'];
  }
}

class TestimonialsData {
  int? id;
  int? memberId;
  int? testimonialWith;
  int? rating;
  String? review;
  String? status;
  String? approvalStatus;
  String? createdAt;
  dynamic updatedAt;
  int? giverId;
  String? giverName;
  String? receiverCompanyName;
  String? giverCompanyName;
  String? giverImage;
  String? giverDesignation;
  int? receiverId;
  String? receiverName;
  String? receiverImage;
  String? receiverDesignation;
  String? type;
  String? insideOutside;

  TestimonialsData(
      {this.id,
      this.memberId,
      this.testimonialWith,
      this.rating,
      this.review,
      this.status,
      this.approvalStatus,
      this.receiverCompanyName,
      this.giverCompanyName,
      this.createdAt,
      this.updatedAt,
      this.giverId,
      this.giverName,
      this.giverImage,
      this.giverDesignation,
      this.receiverId,
      this.receiverName,
      this.receiverImage,
      this.type,
      this.insideOutside,
      this.receiverDesignation});

  TestimonialsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    memberId = json['memberId'];
    testimonialWith = json['testimonialWith'];
    rating = json['rating'];
    review = json['review'];
    status = json['status'];
    receiverCompanyName = json['receiverCompanyName'];
    giverCompanyName = json['giverCompanyName'];
    approvalStatus = json['approvalStatus'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    giverId = json['giverId'];
    giverName = json['giverName'];
    giverImage = json['giverImage'];
    giverDesignation = json['giverDesignation'];
    receiverId = json['receiverId'];
    receiverName = json['receiverName'];
    receiverImage = json['receiverImage'];
    type = json['type'];
    insideOutside = json['insideOutside'];
    receiverDesignation = json['receiverDesignation'];
  }
}
