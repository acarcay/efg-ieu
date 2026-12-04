import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../../auth/application/auth_controller.dart';
import '../domain/task_item.dart';
import '../domain/tasks_repository.dart';
import 'mock_tasks_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  if (AppConfig.useMockApi) return MockTasksRepository();
  return SupabaseTasksRepository(
    ref.watch(supabaseClientProvider),
    () => ref.read(authControllerProvider).user?.fullName,
  );
});

/// Supabase PostgreSQL implementation for club tasks (`tasks`, `task_subtasks`, `task_attachments`).
class SupabaseTasksRepository implements TasksRepository {
  SupabaseTasksRepository(this._supabase, this._currentUserName);

  final SupabaseClient _supabase;
  final String? Function() _currentUserName;

  @override
  Future<List<TaskItem>> fetchTasks() {
    return runSupabaseCall(() async {
      final rows = await _supabase
          .from('tasks')
          .select('*, task_subtasks(*), task_attachments(*)')
          .order('due_date', ascending: true);

      return (rows as List<dynamic>)
          .map((row) => _mapRowToTask(row as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
    String? assigneeName,
  }) {
    return runSupabaseCall(() async {
      final taskId = 'task-${DateTime.now().millisecondsSinceEpoch}';
      final normalizedDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
      final cleanTitle = title.trim();
      final cleanDesc = description.trim();
      final resolvedAssignee = (assigneeName != null && assigneeName.trim().isNotEmpty)
          ? assigneeName.trim()
          : (_currentUserName()?.trim().isNotEmpty == true
              ? _currentUserName()!.trim()
              : 'Atanmamış');

      await _supabase.from('tasks').insert({
        'id': taskId,
        'title': cleanTitle,
        'team': team.name,
        'priority': priority.name,
        'due_date': normalizedDate.toIso8601String(),
        'status': TaskStatus.inProgress.name,
        'description': cleanDesc,
        'assignee_name': resolvedAssignee,
      });

      return TaskItem(
        id: taskId,
        title: cleanTitle,
        team: team,
        priority: priority,
        dueDate: normalizedDate,
        description: cleanDesc,
        assigneeName: resolvedAssignee,
        attachments: const [],
        subtasks: const [],
      );
    });
  }

  @override
  Future<TaskItem> updateTask({
    required String taskId,
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    required String description,
    required String assigneeName,
  }) {
    return runSupabaseCall(() async {
      final normalizedDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
      final cleanTitle = title.trim();
      final cleanDesc = description.trim();
      final cleanAssignee = assigneeName.trim().isEmpty ? 'Atanmamış' : assigneeName.trim();

      final row = await _supabase
          .from('tasks')
          .update({
            'title': cleanTitle,
            'team': team.name,
            'priority': priority.name,
            'due_date': normalizedDate.toIso8601String(),
            'description': cleanDesc,
            'assignee_name': cleanAssignee,
          })
          .eq('id', taskId)
          .select('*, task_subtasks(*), task_attachments(*)')
          .single();

      return _mapRowToTask(row);
    });
  }

  @override
  Future<void> toggleTaskStatus({
    required String taskId,
    required bool isCompleted,
  }) {
    return runSupabaseCall(
      () => _supabase.from('tasks').update({
        'status': isCompleted ? TaskStatus.completed.name : TaskStatus.inProgress.name,
      }).eq('id', taskId),
    );
  }

  @override
  Future<void> toggleSubTask({
    required String taskId,
    required String subTaskId,
    required bool isCompleted,
  }) {
    return runSupabaseCall(
      () => _supabase
          .from('task_subtasks')
          .update({'is_completed': isCompleted})
          .eq('id', subTaskId),
    );
  }

  @override
  Future<void> deleteTask(String taskId) {
    return runSupabaseCall(
      () => _supabase.from('tasks').delete().eq('id', taskId),
    );
  }

  static TaskItem _mapRowToTask(Map<String, dynamic> row) {
    final subtaskRows = (row['task_subtasks'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
      ..sort(
        (a, b) => ((a['sort_order'] as int?) ?? 0).compareTo(
          (b['sort_order'] as int?) ?? 0,
        ),
      );

    final attachmentRows = (row['task_attachments'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    final subtasks = subtaskRows
        .map(
          (s) => SubTaskItem(
            id: s['id'] as String,
            title: s['title'] as String,
            isCompleted: s['is_completed'] as bool? ?? false,
          ),
        )
        .toList();

    final attachments = attachmentRows
        .map(
          (a) => TaskAttachment(
            id: a['id'] as String,
            fileName: a['file_name'] as String,
            fileSizeLabel: a['file_size_label'] as String,
          ),
        )
        .toList();

    return TaskItem(
      id: row['id'] as String,
      title: row['title'] as String,
      team: TeamCategory.values.firstWhere(
        (e) => e.name == row['team'],
        orElse: () => TeamCategory.socialMedia,
      ),
      priority: Priority.values.firstWhere(
        (e) => e.name == row['priority'],
        orElse: () => Priority.medium,
      ),
      dueDate: DateTime.parse(row['due_date'] as String).toLocal(),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == row['status'],
        orElse: () => TaskStatus.inProgress,
      ),
      description: row['description'] as String? ?? '',
      assigneeName: row['assignee_name'] as String? ?? 'Atanmamış',
      assigneeAvatarUrl: row['assignee_avatar_url'] as String?,
      subtasks: subtasks,
      attachments: attachments,
    );
  }
}
