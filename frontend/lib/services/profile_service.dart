import 'package:dio/dio.dart';
import 'api_client.dart';

class ProfileService {
  final Dio _dio = ApiClient.instance.dio;

  Future<Map<String, dynamic>> getProfile() async {
    final r = await _dio.get('/profile');
    return Map<String, dynamic>.from(r.data);
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String location,
    String? profession,
    int? experience,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'location': location.trim(),
    };
    if (profession != null) body['profession'] = profession.trim();
    if (experience != null) body['experience'] = experience;
    final r = await _dio.patch('/profile', data: body);
    return Map<String, dynamic>.from(r.data);
  }
}
