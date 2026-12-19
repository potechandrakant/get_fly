import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) => TaskRepository(ref.read(apiClientProvider)));

class TaskNotifier extends AsyncNotifier<List<TaskModel>> {
  @override
  Future<List<TaskModel>> build() async {
    if (ref.watch(authProvider) == null) return [];
    return ref.read(taskRepositoryProvider).getTasks();
  }

  Future<void> refresh({String? search, String? priority, String? status, bool overdue = false, bool upcoming = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(taskRepositoryProvider).getTasks(search: search, priority: priority, status: status, overdue: overdue, upcoming: upcoming));
  }

  Future<void> create(Map<String, dynamic> payload) async {
    await ref.read(taskRepositoryProvider).createTask(payload);
    await refresh();
  }

  Future<void> updateTaskById(String id, Map<String, dynamic> payload) async {
    await ref.read(taskRepositoryProvider).updateTask(id, payload);
    await refresh();
  }

  Future<void> toggle(String id, bool isCompleted) async {
    await ref.read(taskRepositoryProvider).updateStatus(id, isCompleted);
    await refresh();
  }

  Future<void> delete(String id) async {
    await ref.read(taskRepositoryProvider).deleteTask(id);
    await refresh();
  }
}

final taskProvider = AsyncNotifierProvider<TaskNotifier, List<TaskModel>>(TaskNotifier.new);
