import 'package:dio/dio.dart';

typedef OnUnauthorized = void Function();

class ApiClient {
  static final ApiClient instance = ApiClient._internal();
  late Dio dio;
  String? _token;

  // (optional) đăng ký callback để báo 401 cho app (Bloc/Router xử lý)
  OnUnauthorized? onUnauthorized;

  factory ApiClient() => instance;
  ApiClient._internal();

  Future<void> init() async {
    dio = Dio(BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8080',
      ),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        // debug log
        // print('➡️ ${options.method} ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        // print('✅ ${response.statusCode} ${response.data}');
        return handler.next(response);
      },
      onError: (e, handler) {
        // print('❌ [API ERROR] ${e.message}');
        final status = e.response?.statusCode;
        if (status == 401) {
          // Hết hạn / không hợp lệ → clear token và báo cho app biết
          _token = null;
          onUnauthorized?.call();
        }
        return handler.next(e);
      },
    ));
  }

  void setToken(String? token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
}
