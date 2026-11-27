import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'vyaadh_access_token';
  static const _userKey = 'vyaadh_user';

  Map<String, dynamic>? _currentUser;
  Map<String, dynamic>? get currentUser => _currentUser;

  String? get userId => _currentUser?['id'] as String?;
  String? get role => _currentUser?['role'] as String?;
  bool get isWorker => role == 'WORKER';

  String _normalizePhone(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '+91$digits';
    if (input.trim().startsWith('+') && digits.length >= 8 && digits.length <= 15) {
      return '+$digits';
    }
    throw const FormatException('Enter a valid phone number, including country code.');
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    final user = Map<String, dynamic>.from(data['user'] as Map);
    _currentUser = user;
    ApiClient.instance.setToken(token);
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: jsonEncode(user));
  }

  Future<void> login({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await ApiClient.instance.dio.post(
      '/auth/login',
      data: {
        'phoneNumber': _normalizePhone(phoneNumber),
        'password': password,
      },
    );
    await _saveSession(Map<String, dynamic>.from(response.data));
  }

  Future<void> register({
    required String name,
    required String phoneNumber,
    required String password,
    required bool isWorker,
    String? profession,
    int? experience,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'phoneNumber': _normalizePhone(phoneNumber),
      'password': password,
      'role': isWorker ? 'WORKER' : 'CLIENT',
    };
    if (isWorker) {
      body['profession'] = profession?.trim();
      body['experience'] = experience ?? 0;
    }

    final response = await ApiClient.instance.dio.post('/auth/register', data: body);
    await _saveSession(Map<String, dynamic>.from(response.data));
  }

  Future<bool> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return false;

    ApiClient.instance.setToken(token);

    try {
      final response = await ApiClient.instance.dio.get('/auth/me');
      final user = Map<String, dynamic>.from(response.data['user']);

      _currentUser = user;
      await _storage.write(key: _userKey, value: jsonEncode(user));

      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;

      if (status == 401 || status == 403) {
        await signOut();
        return false;
      }

      // Preserve the token and cached user during temporary failures.
      final cached = await _storage.read(key: _userKey);
      if (cached != null) {
        _currentUser = Map<String, dynamic>.from(jsonDecode(cached));
      }

      rethrow;
    }
  }

  Future<void> updateCachedUser(Map<String, dynamic> user) async {
    _currentUser = user;
    await _storage.write(key: _userKey, value: jsonEncode(user));
  }


  Future<void> signOut() async {
    _currentUser = null;
    ApiClient.instance.setToken(null);
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
