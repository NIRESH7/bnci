import 'package:dio/dio.dart';
import 'package:bnci/routes/api_routes.dart';

void main() async {
  final dio = Dio(BaseOptions(
    baseUrl: ApiRoutes.baseUrl,
    contentType: 'application/json',
    headers: {
      'X-Tunnel-Skip-Anti-Phishing-Threshold': 'true',
    },
  ));

  print('Logging in...');
  final loginRes = await dio.post('/member/auth/login', data: {
    "email": "member@1gmail.com",
    "password": "member@1gmail.com"
  });
  
  if (loginRes.data['status'] != 'success' && loginRes.data['data'] == null) {
    print('Login failed: \${loginRes.data}');
    return;
  }
  
  final token = loginRes.data['data']['token'];
  final headers = Options(headers: {'membertoken': token});
  print('Token received. Fetching members...');

  final membersRes = await dio.get('/member/getAllMembers', options: headers);
  final members = membersRes.data['data'];
  if (members.isEmpty) {
    print('No members found in system at all.');
    return;
  }
  final member1 = members[0]['id'];
  final member2 = members.length > 1 ? members[1]['id'] : member1;
  
  print('Adding connections...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addConnection', options: headers, data: {
        "referingMember": member1,
        "referedTo": member2,
        "referingPersonContact": "9876543210",
        "note": "Sample Connection $i",
        "address": "Sample Address $i",
        "requirements": "Sample Req $i",
      });
      print('Connection $i added');
    } catch(e) {
      if (e is DioException) {
        print('Error adding connection $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding connection $i: $e');
      }
    }
  }

  print('Adding meetups...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addMeetups', options: headers, data: {
        "meetupWith": member1,
        "meetupLocation": "Location $i",
        "discussion": "Discussion $i",
        "meetupDate": "2026-05-30",
      });
      print('Meetup $i added');
    } catch(e) {
      if (e is DioException) {
        print('Error adding meetup $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding meetup $i: $e');
      }
    }
  }
  
  print('Adding testimonials...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addTestimonial', options: headers, data: {
        "testimonialWith": member2,
        "rating": 5,
        "review": "Great service $i"
      });
      print('Testimonial $i added');
    } catch(e) {
      if (e is DioException) {
        print('Error adding testimonial $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding testimonial $i: $e');
      }
    }
  }

  print('Adding visitors...');
  for (int i=0; i<10; i++) {
    try {
      var formData = FormData.fromMap({
        "visitorName": "Visitor $i",
        "visitedPlace": "Place $i",
        "mobileNumber": "9876543210",
        "email": "visitor$i@test.com",
        "visitDate": "2026-05-30",
        "businessCategory": "Category $i",
        "companyName": "Company $i",
        "designation": "Manager",
      });
      await dio.post('/member/addVisitor', options: headers, data: formData);
      print('Visitor $i added');
    } catch(e) {
      if (e is DioException) {
        print('Error adding visitor $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding visitor $i: $e');
      }
    }
  }
  
  print('Adding appreciations...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addAppreciation', options: headers, data: {
        "connectionMemberId": member2,
        "businessAmount": "10$i",
        "remarks": "Great work $i"
      });
      print('Appreciation $i added');
    } catch (e) {
      if (e is DioException) {
        print('Error adding appreciation $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding appreciation $i: $e');
      }
    }
  }

  print('Adding Team Calls...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addTeamCall', options: headers, data: {
        "teamMemberIds": [member1],
        "clientName": "Client $i",
        "location": "Location $i",
        "date": "2026-05-30",
        "time": "10:00 AM",
      });
      print('Team Call $i added');
    } catch (e) {
      if (e is DioException) {
        print('Error adding team call $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding team call $i: $e');
      }
    }
  }

  print('Adding Trainings...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addActivity', options: headers, data: {
        "eventId": 1,
        "location": "Training Room $i",
        "type": "training",
        "date": "2026-05-30",
        "time": "11:00 AM",
      });
      print('Training $i added');
    } catch (e) {
      if (e is DioException) {
        print('Error adding training $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding training $i: $e');
      }
    }
  }

  print('Adding Presentations...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addActivity', options: headers, data: {
        "title": "Presentation Topic $i",
        "location": "Boardroom $i",
        "type": "presentation",
        "date": "2026-05-30",
        "time": "02:00 PM",
      });
      print('Presentation $i added');
    } catch (e) {
      if (e is DioException) {
        print('Error adding presentation $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding presentation $i: $e');
      }
    }
  }

  print('Adding Substitutes...');
  for (int i=0; i<10; i++) {
    try {
      await dio.post('/member/addSubstitute', options: headers, data: {
        "attendeeName": "Substitute Name $i",
        "mobileNumber": "9876543210",
        "attendingDate": "2026-05-30"
      });
      print('Substitute $i added');
    } catch (e) {
      if (e is DioException) {
        print('Error adding substitute $i: ${e.response?.data ?? e.message}');
      } else {
        print('Error adding substitute $i: $e');
      }
    }
  }

  print('Done adding additional sample data!');
}
