import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_token_store.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository(this.api, this.tokenStore);

  final ApiClient api;
  final SecureTokenStore tokenStore;

  Future<AppUser> register({required String name, required String email, required String password}) async {
    final response = await api.dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'confirmPassword': password,
    });
    final data = response.data['data'] as Map<String, dynamic>;
    await tokenStore.saveToken(data['token'].toString());
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AppUser> login({required String email, required String password}) async {
    final response = await api.dio.post('/auth/login', data: {'email': email, 'password': password});
    final data = response.data['data'] as Map<String, dynamic>;
    await tokenStore.saveToken(data['token'].toString());
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AppUser?> currentUser() async {
    final token = await tokenStore.readToken();
    if (token == null) return null;
    try {
      final response = await api.dio.get('/auth/me');
      final data = response.data['data']['user'] as Map<String, dynamic>;
      return AppUser.fromJson(data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await tokenStore.clearToken();
        return null;
      }
      rethrow;
    }
  }

  Future<void> logout() => tokenStore.clearToken();
}
