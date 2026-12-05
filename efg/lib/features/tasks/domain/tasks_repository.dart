import '../../../core/constants/app_colors.dart';
import 'task_item.dart';

/// Contract for loading, toggling, creating, updating, and deleting club tasks.
abstract interface class TasksRepository {
  Future<List<TaskItem>> fetchTasks();

  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
    String? assigneeName,
  });

  Future<TaskItem> updateTask({
    required String taskId,
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    required String description,
    required String assigneeName,
  });

  Future<void> toggleTaskStatus({
    required String taskId,
    required bool isCompleted,
  });

  Future<void> toggleSubTask({
    required String taskId,
    required String subTaskId,
    required bool isCompleted,
  });

  Future<void> deleteTask(String taskId);
}
