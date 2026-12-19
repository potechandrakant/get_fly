import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_token_store.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final tokenStoreProvider = Provider<SecureTokenStore>((ref) => SecureTokenStore());
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.read(apiClientProvider), ref.read(tokenStoreProvider)));

class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  Future<void> restoreSession() async {
    state = await ref.read(authRepositoryProvider).currentUser();
  }

  Future<void> register(String name, String email, String password) async {
    state = await ref.read(authRepositoryProvider).register(name: name, email: email, password: password);
  }

  Future<void> login(String email, String password) async {
    state = await ref.read(authRepositoryProvider).login(email: email, password: password);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);
