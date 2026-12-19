import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_config.dart';

class ApiClient {
  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ))..interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          const storage = FlutterSecureStorage();
          final token = await storage.read(key: 'getfly_auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),);
  }

  late final Dio _dio;
  Dio get dio => _dio;

  String getErrorMessage(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (data is Map && data['errors'] is List) {
        return (data['errors'] as List).map((item) => item.toString()).join('\n');
      }

      if (error.response?.statusCode == 401) {
        return 'Your session has expired. Please sign in again.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'Cannot reach the server. Check your network and API URL.';
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'The server took too long to respond. Please try again.';
      }
      if (error.response?.statusCode != null) {
        return 'Request failed (HTTP ${error.response!.statusCode}). Please try again.';
      }
    }
    if (error is FormatException || error is TypeError) {
      return 'The server returned an unexpected response. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
