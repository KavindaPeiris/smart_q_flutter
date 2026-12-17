import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_config.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class ApiClient {
  late final Dio dio;

  ApiClient({String? baseUrl}) {
    final base = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');
    dio = Dio(
      BaseOptions(
        baseUrl: base,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.connectTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );
  }

  void setAuthToken(String? token) {
    if (token == null || token.isEmpty) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  void setSessionCookie(String? cookie) {
    if (cookie == null || cookie.isEmpty) {
      dio.options.headers.remove('Cookie');
    } else {
      dio.options.headers['Cookie'] = 'sq_session=$cookie';
    }
  }
}
