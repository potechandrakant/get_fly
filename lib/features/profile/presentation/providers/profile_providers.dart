import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ProfileRepository(ref.read(apiClientProvider)));

class ProfileNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    if (ref.watch(authProvider) == null) return null;
    return ref.read(profileRepositoryProvider).getProfile();
  }

  Future<void> updateName(String name) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(profileRepositoryProvider).updateProfile(name));
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await ref.read(profileRepositoryProvider).changePassword(currentPassword, newPassword);
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, AppUser?>(ProfileNotifier.new);
