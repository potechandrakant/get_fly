import '../../../../core/network/api_client.dart';
import '../models/task_model.dart';

class TaskRepository {
  TaskRepository(this.api);
  final ApiClient api;

  Future<List<TaskModel>> getTasks({String? search, String? priority, String? status, bool overdue = false, bool upcoming = false}) async {
    final response = await api.dio.get('/tasks', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (overdue) 'overdue': 'true',
      if (upcoming) 'upcoming': 'true',
    });
    final list = response.data['data']['tasks'] as List;
    return list.map((item) => TaskModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<TaskModel> createTask(Map<String, dynamic> payload) async {
    final response = await api.dio.post('/tasks', data: payload);
    return TaskModel.fromJson(response.data['data']['task'] as Map<String, dynamic>);
  }

  Future<TaskModel> updateTask(String id, Map<String, dynamic> payload) async {
    final response = await api.dio.put('/tasks/$id', data: payload);
    return TaskModel.fromJson(response.data['data']['task'] as Map<String, dynamic>);
  }

  Future<TaskModel> updateStatus(String id, bool isCompleted) async {
    final response = await api.dio.patch('/tasks/$id/status', data: {'isCompleted': isCompleted});
    return TaskModel.fromJson(response.data['data']['task'] as Map<String, dynamic>);
  }

  Future<void> deleteTask(String id) => api.dio.delete('/tasks/$id');
}
