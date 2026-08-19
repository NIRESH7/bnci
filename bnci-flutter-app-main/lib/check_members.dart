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
    print('Login failed: ${loginRes.data}');
    return;
  }
  
  final token = loginRes.data['data']['token'];
  final headers = Options(headers: {'membertoken': token});

  final membersRes = await dio.get('/member/getAllMembers', options: headers);
  final members = membersRes.data['data'];
  print('Total members: ${members.length}');
  for (var m in members) {
    print("Member ID: ${m['id']}, Name: ${m['name']}, Email: ${m['emailId']}");
  }
}
