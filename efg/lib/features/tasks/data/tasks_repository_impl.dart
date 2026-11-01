import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/task_item.dart';
import '../domain/tasks_repository.dart';
import 'mock_tasks_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  if (AppConfig.useMockApi) return MockTasksRepository();
  return RemoteTasksRepository(ref.watch(apiClientProvider));
});

/// REST implementation for club tasks.
///
/// Expected endpoints:
/// - `GET   /tasks`                  → `List<TaskItem>`
/// - `POST  /tasks`                  → `TaskItem`
/// - `PATCH /tasks/:taskId/complete` → `{isCompleted: bool}`
class RemoteTasksRepository implements TasksRepository {
  RemoteTasksRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<TaskItem>> fetchTasks() async {
    final list = await _api.get<List<dynamic>>('/tasks');
    return list.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/tasks',
      data: {
        'title': title.trim(),
        'team': team.name,
        'priority': priority.name,
        'dueDate': dueDate.toIso8601String(),
        'description': description.trim(),
      },
    );
    return TaskItem.fromJson(json);
  }

  @override
  Future<void> toggleTaskStatus({required String taskId, required bool isCompleted}) =>
      _api.patch<void>('/tasks/$taskId/complete', data: {'isCompleted': isCompleted});

  @override
  Future<void> toggleSubTask({
    required String taskId,
    required String subTaskId,
    required bool isCompleted,
  }) =>
      _api.patch<void>(
        '/tasks/$taskId/subtasks/$subTaskId',
        data: {'isCompleted': isCompleted},
      );

  @override
  Future<void> deleteTask(String taskId) => _api.delete<void>('/tasks/$taskId');
}

