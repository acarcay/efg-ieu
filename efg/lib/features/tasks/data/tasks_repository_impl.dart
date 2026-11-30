import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../domain/task_item.dart';
import '../domain/tasks_repository.dart';
import 'mock_tasks_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  if (AppConfig.useMockApi) return MockTasksRepository();
  return SupabaseTasksRepository(
    ref.watch(supabaseClientProvider),
    MockTasksRepository(latency: Duration.zero),
  );
});

/// Supabase PostgreSQL implementation for club tasks (`tasks`, `task_subtasks`, `task_attachments`).
class SupabaseTasksRepository implements TasksRepository {
  SupabaseTasksRepository(this._supabase, this._fallback);

  final SupabaseClient _supabase;
  final MockTasksRepository _fallback;

  @override
  Future<List<TaskItem>> fetchTasks() {
    return withSupabaseFallback(
      () async {
        final rows = await _supabase
            .from('tasks')
            .select('*, task_subtasks(*), task_attachments(*)')
            .order('due_date', ascending: true);

        return (rows as List<dynamic>)
            .map((row) => _mapRowToTask(row as Map<String, dynamic>))
            .toList();
      },
      _fallback.fetchTasks,
    );
  }

  @override
  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
  }) {
    return withSupabaseFallback(
      () async {
        final taskId = 'task-${DateTime.now().millisecondsSinceEpoch}';
        final normalizedDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
        final cleanTitle = title.trim();
        final cleanDesc = description.trim().isEmpty
            ? 'Kulübümüzün etkinlik sayfası için yeni tasarımın frontend geliştirmesi yapılacak. Responsive olmalı ve mobil uyumlu olmalı.'
            : description.trim();

        await _supabase.from('tasks').insert({
          'id': taskId,
          'title': cleanTitle,
          'team': team.name,
          'priority': priority.name,
          'due_date': normalizedDate.toIso8601String(),
          'status': TaskStatus.inProgress.name,
          'description': cleanDesc,
          'assignee_name': 'Acar Acay',
        });

        final subtaskRows = [
          for (var i = 0; i < kDefaultSubtasks.length; i++)
            {
              'id': '$taskId-${kDefaultSubtasks[i].id}',
              'task_id': taskId,
              'title': kDefaultSubtasks[i].title,
              'is_completed': kDefaultSubtasks[i].isCompleted,
              'sort_order': i + 1,
            },
        ];
        await _supabase.from('task_subtasks').insert(subtaskRows);

        return TaskItem(
          id: taskId,
          title: cleanTitle,
          team: team,
          priority: priority,
          dueDate: normalizedDate,
          description: cleanDesc,
          subtasks: [
            for (final s in kDefaultSubtasks)
              s.copyWith(id: '$taskId-${s.id}'),
          ],
        );
      },
      () => _fallback.createTask(
        title: title,
        team: team,
        priority: priority,
        dueDate: dueDate,
        description: description,
      ),
    );
  }

  @override
  Future<void> toggleTaskStatus({
    required String taskId,
    required bool isCompleted,
  }) {
    return withSupabaseFallback(
      () => _supabase.from('tasks').update({
        'status': isCompleted ? TaskStatus.completed.name : TaskStatus.inProgress.name,
      }).eq('id', taskId),
      () => _fallback.toggleTaskStatus(taskId: taskId, isCompleted: isCompleted),
    );
  }

  @override
  Future<void> toggleSubTask({
    required String taskId,
    required String subTaskId,
    required bool isCompleted,
  }) {
    return withSupabaseFallback(
      () => _supabase
          .from('task_subtasks')
          .update({'is_completed': isCompleted})
          .eq('id', subTaskId),
      () => _fallback.toggleSubTask(
        taskId: taskId,
        subTaskId: subTaskId,
        isCompleted: isCompleted,
      ),
    );
  }

  @override
  Future<void> deleteTask(String taskId) {
    return withSupabaseFallback(
      () => _supabase.from('tasks').delete().eq('id', taskId),
      () => _fallback.deleteTask(taskId),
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

    final subtasks = subtaskRows.isEmpty
        ? kDefaultSubtasks
        : subtaskRows
            .map(
              (s) => SubTaskItem(
                id: s['id'] as String,
                title: s['title'] as String,
                isCompleted: s['is_completed'] as bool? ?? false,
              ),
            )
            .toList();

    final attachments = attachmentRows.isEmpty
        ? kDefaultAttachments
        : attachmentRows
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
        orElse: () => TeamCategory.software,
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
      assigneeName: row['assignee_name'] as String? ?? 'Acar Acay',
      assigneeAvatarUrl: row['assignee_avatar_url'] as String?,
      subtasks: subtasks,
      attachments: attachments,
    );
  }
}
