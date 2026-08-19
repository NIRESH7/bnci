import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:bnci/model/attendnance_model.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/handlers/api_exception.dart';

class HomeService extends ApiRoutes {
  Future<Map<String, dynamic>> addConnection({
    required String token,
    required Connections connections,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addConnection,
        options: headerWithToken(token),
        data: {
          "referingMember": connections.referingMember,
          "referedTo": connections.referedTo,
          "referingPersonContact": connections.referingPersonContact,
          "note": connections.note,
          "address": connections.address,
          "requirements": connections.requirements,
          "location": connections.location,
          "referralType": connections.referralType,
          "referralRating": connections.referralRating,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getConnections({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getAllConnection,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getStatusConnections(
      {required String token, required String status}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getStatusConnection,
        options: headerWithToken(token),
        queryParameters: {
          "status": status,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAllMembers({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getAllMembers,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> assignRole({
    required String token,
    required String memberId,
    required String role,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.assignRole,
        options: headerWithToken(token),
        data: {
          'id': memberId,
          'role': role,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addMeetup({
    required String token,
    required int meetupWith,
    required String meetupLocation,
    required String discussion,
    required String meetupDate,
    required String invitedBy,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addMeetups,
        options: headerWithToken(token),
        data: {
          "meetupWith": meetupWith,
          "meetupLocation": meetupLocation,
          "discussion": discussion,
          "meetupDate": meetupDate,
          "invitedBy": invitedBy,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAllMeetups({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getAllMeetups,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSubscriptionData(
      {required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.subscription,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getHome({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.home,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSlipStats({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.slipStats,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addVisitor({
    required String token,
    required VisitorsData visitor,
    dynamic frontImage,
    dynamic backImage,
  }) async {
    try {
      final formDataMap = <String, dynamic>{
        "visitorName": visitor.visitorName,
        "visitedPlace": visitor.visitedPlace,
        "mobileNumber": visitor.mobileNumber,
        "email": visitor.email ?? '',
        "visitDate": visitor.visitDate,
        "businessCategory": visitor.businessCategory ?? visitor.profession,
        "companyName": visitor.companyName,
        "designation": visitor.visitorDesignation ?? visitor.profession,
        if (visitor.firstName != null) "firstName": visitor.firstName,
        if (visitor.lastName != null) "lastName": visitor.lastName,
        if (visitor.profession != null) "profession": visitor.profession,
        if (visitor.visitType != null) "visitType": visitor.visitType,
        if (visitor.address1 != null) "address1": visitor.address1,
        if (visitor.address2 != null) "address2": visitor.address2,
        if (visitor.addressCountry != null)
          "addressCountry": visitor.addressCountry,
        if (visitor.addressState != null) "addressState": visitor.addressState,
        if (visitor.addressCity != null) "addressCity": visitor.addressCity,
        if (visitor.postCode != null) "postCode": visitor.postCode,
        if (visitor.stateId != null) "stateId": visitor.stateId,
        if (visitor.stateName != null) "stateName": visitor.stateName,
        if (visitor.chapterId != null) "chapterId": visitor.chapterId,
        if (visitor.chapterName != null) "chapterName": visitor.chapterName,
      };

      if (frontImage != null) {
        formDataMap["frontImage"] =
            (frontImage is String && frontImage.startsWith('/images'))
                ? frontImage
                : kIsWeb
                    ? MultipartFile.fromBytes(
                        await frontImage.readAsBytes(),
                        filename: frontImage.name,
                      )
                    : await MultipartFile.fromFile(
                        frontImage.path,
                        filename: frontImage.path.split('/').last,
                      );
      }

      if (backImage != null) {
        formDataMap["backImage"] =
            (backImage is String && backImage.startsWith('/images'))
                ? backImage
                : kIsWeb
                    ? MultipartFile.fromBytes(
                        await backImage.readAsBytes(),
                        filename: backImage.name,
                      )
                    : await MultipartFile.fromFile(
                        backImage.path,
                        filename: backImage.path.split('/').last,
                      );
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await dio.post(
        ApiRoutes.addVisitor,
        data: formData,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getVisitors({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getVisitors,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> editVisitor({
    required String token,
    required VisitorsData visitor,
    required dynamic frontImage,
    required dynamic backImage,
  }) async {
    try {
      final Map<String, dynamic> formDataMap = {
        "id": visitor.id,
        "visitorName": visitor.visitorName,
        "visitedPlace": visitor.visitedPlace,
        "mobileNumber": visitor.mobileNumber,
        "email": visitor.email ?? '',
        "visitDate": visitor.visitDate,
        "businessCategory": visitor.businessCategory ?? visitor.profession,
        "companyName": visitor.companyName,
        "designation": visitor.visitorDesignation ?? visitor.profession,
        if (visitor.firstName != null) "firstName": visitor.firstName,
        if (visitor.lastName != null) "lastName": visitor.lastName,
        if (visitor.profession != null) "profession": visitor.profession,
        if (visitor.visitType != null) "visitType": visitor.visitType,
        if (visitor.address1 != null) "address1": visitor.address1,
        if (visitor.address2 != null) "address2": visitor.address2,
        if (visitor.addressCountry != null)
          "addressCountry": visitor.addressCountry,
        if (visitor.addressState != null) "addressState": visitor.addressState,
        if (visitor.addressCity != null) "addressCity": visitor.addressCity,
        if (visitor.postCode != null) "postCode": visitor.postCode,
        if (visitor.stateId != null) "stateId": visitor.stateId,
        if (visitor.stateName != null) "stateName": visitor.stateName,
        if (visitor.chapterId != null) "chapterId": visitor.chapterId,
        if (visitor.chapterName != null) "chapterName": visitor.chapterName,
      };

      if (frontImage != null) {
        formDataMap["frontImage"] = (frontImage is String && frontImage.startsWith('/images'))
            ? frontImage
            : kIsWeb
                ? MultipartFile.fromBytes(
                    await frontImage.readAsBytes(),
                    filename: frontImage.name,
                  )
                : await MultipartFile.fromFile(
                    frontImage.path,
                    filename: frontImage.path.split('/').last,
                  );
      }

      if (backImage != null) {
        formDataMap["backImage"] = (backImage is String && backImage.startsWith('/images'))
            ? backImage
            : kIsWeb
                ? MultipartFile.fromBytes(
                    await backImage.readAsBytes(),
                    filename: backImage.name,
                  )
                : await MultipartFile.fromFile(
                    backImage.path,
                    filename: backImage.path.split('/').last,
                  );
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await dio.post(
        ApiRoutes.editVisitor,
        data: formData,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteVisitor({
    required String token,
    required int visitorId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.deleteVisitor,
        options: headerWithToken(token),
        data: {
          "id": visitorId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addSubstitute(
      {required String token, required SubstituteData substitute}) async {
    try {
      final response = await dio.post(
        ApiRoutes.addSubstitute,
        options: headerWithToken(token),
        data: {
          "attendeeName": substitute.attendeeName,
          "mobileNumber": substitute.mobileNumber,
          "attendingDate": substitute.attendingDate
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSubstitute({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getSubstitute,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getTestimonials({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.testimonials,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAllEvents({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getAllEvents,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> viewSingleEvent(
      {required String token, required int eventId}) async {
    try {
      final response = await dio.get(
        ApiRoutes.viewSingleEvent,
        options: headerWithToken(token),
        queryParameters: {
          "eventId": eventId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAcceptedBusiness(
      {required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.acceptedBusiness,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getReceivedBusiness(
      {required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.receivedBusiness,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addThanksNotes({
    required String token,
    required int referringMember,
    required int referredTo,
    required String thankNote,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addThankYouNote,
        options: headerWithToken(token),
        data: {
          "referingMember": referringMember,
          "referedTo": referredTo,
          "thanksNote": thankNote,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> businessStatusUpdate({
    required String token,
    required int id,
    required String status,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.businessStatusUpdate,
        options: headerWithToken(token),
        data: {
          "id": id,
          "status": status,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getNotifications({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchAllNotifications,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteNotification({
    required String token,
    required int notificationId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.deleteNotification,
        options: headerWithToken(token),
        data: {
          'id': notificationId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateNotificationRead({
    required String token,
    int? notificationId,
    required String readStatus,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.updateNotificationRead,
        options: headerWithToken(token),
        data: {
          'readStatus': readStatus,
          if (notificationId != null) 'id': notificationId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getChapters({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.chapters,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getHierarchyNodes({
    required String token,
    required String type,
    int? parentId,
    String? parentName,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.hierarchyNodes,
        options: headerWithToken(token),
        queryParameters: {
          'type': type,
          if (parentId != null) 'parentId': parentId,
          if (parentName != null && parentName.trim().isNotEmpty)
            'parentName': parentName.trim(),
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getChapterMembers(
      {required String token, required int chapterId}) async {
    try {
      final response = await dio.post(ApiRoutes.chapterMembers,
          options: headerWithToken(token), data: {"chapterId": chapterId});
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getChapterDetails({
    required String token,
    int? chapterId,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.chapterDetails,
        options: headerWithToken(token),
        queryParameters: {
          if (chapterId != null) 'chapterId': chapterId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSingleMemberProfile(
      {required String token, required int memberId}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getSingleMemberProfile,
        options: headerWithToken(token),
        queryParameters: {
          "memberId": memberId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addTeamCall({
    required String token,
    required TeamCallData teamCallData,
    required List<int> teamMemberIds,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addTeamCall,
        options: headerWithToken(token),
        data: {
          "teamMemberIds": teamMemberIds,
          "clientName": teamCallData.clientName,
          "location": teamCallData.location,
          "date": teamCallData.date,
          "time": teamCallData.time,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getTeamCall({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getTeamCall,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addTraining({
    required String token,
    required TrainingPresentationData trainingData,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addActivity,
        options: headerWithToken(token),
        data: {
          "eventId": trainingData.eventId,
          "location": trainingData.location,
          "type": "training",
          "date": trainingData.date,
          "time": trainingData.time,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addPresentation({
    required String token,
    required TrainingPresentationData trainingData,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addActivity,
        options: headerWithToken(token),
        data: {
          "title": trainingData.title,
          "location": trainingData.location,
          "type": "presentation",
          "date": trainingData.date,
          "time": trainingData.time,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addTestimonial({
    required String token,
    required int testimonialWith,
    required int rating,
    required String review,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addTestimonial,
        options: headerWithToken(token),
        data: {
          "testimonialWith": testimonialWith,
          "rating": rating,
          "review": review
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getTrainingPresentation({
    required String token,
    required String type,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.getActivity,
        options: headerWithToken(token),
        queryParameters: {'type': type},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getScore({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.score,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addAppreciations({
    required String token,
    required int connectionMemberId,
    required String amount,
    required String remarks,
    String? businessType,
    String? referralType,
    String? comments,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addAppreciation,
        options: headerWithToken(token),
        data: {
          "connectionMemberId": connectionMemberId,
          "businessAmount": amount,
          "remarks": remarks,
          if (businessType != null && businessType.trim().isNotEmpty)
            "businessType": businessType.trim(),
          if (referralType != null && referralType.trim().isNotEmpty)
            "referralType": referralType.trim(),
          if (comments != null && comments.trim().isNotEmpty)
            "comments": comments.trim(),
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addAppreciationConnection({
    required String token,
    required int connectionId,
    required String amount,
    required String remarks,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addAppreciation,
        options: headerWithToken(token),
        data: {
          "connectionId": connectionId,
          "businessAmount": amount,
          "remarks": remarks
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAppreciations({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.appreciations,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getActivityFeed({
    required String token,
    int? memberId,
    String? type,
    String? direction,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (memberId != null) query['memberId'] = memberId;
      if (type != null && type.isNotEmpty) query['type'] = type;
      if (direction != null && direction.isNotEmpty) {
        query['direction'] = direction;
      }
      final response = await dio.get(
        ApiRoutes.activityFeed,
        options: headerWithToken(token),
        queryParameters: query.isEmpty ? null : query,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
