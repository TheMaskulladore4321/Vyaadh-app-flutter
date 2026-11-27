import 'package:dio/dio.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String baseUrl = 'http://127.0.0.1:3000/api';

  String? _token;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  void setToken(String? token) {
    _token = token;
  }

  bool _initialized = false;

  void initialize() {
    if (_initialized) return;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _token;

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            options.headers.remove('Authorization');
          }

          handler.next(options);
        },
      ),
    );

    _initialized = true;
  }

  // void _ensureInterceptor() {
  //   if (dio.interceptors.any((i) => i is InterceptorsWrapper)) return;
  //   dio.interceptors.add(
  //     InterceptorsWrapper(
  //       onRequest: (options, handler) {
  //         final token = _token;
  //         if (token != null && token.isNotEmpty) {
  //           options.headers['Authorization'] = 'Bearer $token';
  //         } else {
  //           options.headers.remove('Authorization');
  //         }
  //         handler.next(options);
  //       },
  //     ),
  //   );
  // }

  // void initialize() => _ensureInterceptor();
}
