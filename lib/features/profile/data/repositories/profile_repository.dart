import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user_model.dart';

class ProfileRepository {
  ProfileRepository(this.api);
  final ApiClient api;

  Future<AppUser> getProfile() async {
    final response = await api.dio.get('/users/profile');
    return AppUser.fromJson(response.data['data']['user'] as Map<String, dynamic>);
  }

  Future<AppUser> updateProfile(String name) async {
    final response = await api.dio.put('/users/profile', data: {'name': name});
    return AppUser.fromJson(response.data['data']['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await api.dio.patch('/users/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }
}
