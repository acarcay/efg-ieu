import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../data/tasks_repository_impl.dart';
import '../domain/task_item.dart';
import 'task_filter_provider.dart';

/// Holds the search query entered in the Tasks screen AppBar.
final taskSearchQueryProvider = NotifierProvider<TaskSearchQueryNotifier, String>(
  TaskSearchQueryNotifier.new,
);

class TaskSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

/// A named section of tasks (e.g. "Bugün (3)", "Yarın (2)").
@immutable
class TaskSection {
  const TaskSection({
    required this.title,
    required this.tasks,
    this.isHighlighted = false,
  });

  final String title;
  final List<TaskItem> tasks;

  /// True for "Bugün" and "Yarın" sections (uses warm orange/amber header accent).
  final bool isHighlighted;
}

final tasksControllerProvider =
    AsyncNotifierProvider<TasksController, List<TaskItem>>(TasksController.new);

class TasksController extends AsyncNotifier<List<TaskItem>> {
  @override
  Future<List<TaskItem>> build() {
    return ref.watch(tasksRepositoryProvider).fetchTasks();
  }

  Future<void> refresh() async {
    final repo = ref.read(tasksRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchTasks);
  }

  /// Optimistically toggles a task's completion status.
  Future<void> toggleTask(String taskId) async {
    final current = state.value;
    if (current == null) return;

    final index = current.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final target = current[index];
    final nextCompleted = !target.isCompleted;
    final updated = List<TaskItem>.of(current)
      ..[index] = target.copyWith(
        status: nextCompleted ? TaskStatus.completed : TaskStatus.inProgress,
      );

    state = AsyncData(updated);

    try {
      await ref
          .read(tasksRepositoryProvider)
          .toggleTaskStatus(taskId: taskId, isCompleted: nextCompleted);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  /// Optimistically toggles a subtask's completion state on [taskId].
  Future<void> toggleSubTask({required String taskId, required String subTaskId}) async {
    final current = state.value;
    if (current == null) return;

    final taskIndex = current.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = current[taskIndex];
    final subIndex = task.subtasks.indexWhere((s) => s.id == subTaskId);
    if (subIndex == -1) return;

    final sub = task.subtasks[subIndex];
    final nextCompleted = !sub.isCompleted;
    final updatedSubtasks = List<SubTaskItem>.of(task.subtasks)
      ..[subIndex] = sub.copyWith(isCompleted: nextCompleted);

    final updatedList = List<TaskItem>.of(current)
      ..[taskIndex] = task.copyWith(subtasks: updatedSubtasks);

    state = AsyncData(updatedList);

    try {
      await ref.read(tasksRepositoryProvider).toggleSubTask(
            taskId: taskId,
            subTaskId: subTaskId,
            isCompleted: nextCompleted,
          );
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  /// Deletes [taskId] from the task list.
  Future<void> deleteTask(String taskId) async {
    final current = state.value;
    if (current == null) return;

    state = AsyncData(current.where((t) => t.id != taskId).toList());
    try {
      await ref.read(tasksRepositoryProvider).deleteTask(taskId);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  /// Creates a new task and prepends it to the list.
  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
    String? assigneeName,
  }) async {
    final created = await ref.read(tasksRepositoryProvider).createTask(
          title: title,
          team: team,
          priority: priority,
          dueDate: dueDate,
          description: description,
          assigneeName: assigneeName,
        );
    final current = state.value ?? const <TaskItem>[];
    state = AsyncData([created, ...current]);
    return created;
  }

  /// Updates an existing task and refreshes it in state.
  Future<TaskItem> updateTask({
    required String taskId,
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    required String description,
    required String assigneeName,
  }) async {
    final updated = await ref.read(tasksRepositoryProvider).updateTask(
          taskId: taskId,
          title: title,
          team: team,
          priority: priority,
          dueDate: dueDate,
          description: description,
          assigneeName: assigneeName,
        );
    final current = state.value ?? const <TaskItem>[];
    state = AsyncData([
      for (final t in current)
        if (t.id == taskId) updated else t,
    ]);
    return updated;
  }

  /// Computes how many tasks match [filter].
  static int countForFilter(List<TaskItem> all, TaskFilter filter, {DateTime? now}) {
    return filterTasks(all, filter: filter, now: now).length;
  }

  /// Filters [all] tasks by [filter] and optional [query].
  static List<TaskItem> filterTasks(
    List<TaskItem> all, {
    required TaskFilter filter,
    String query = '',
    DateTime? now,
  }) {
    final today = _dateOnly(now ?? DateTime.now());
    final normalizedQuery = query.trim().toLowerCase();

    return all.where((task) {
      if (normalizedQuery.isNotEmpty) {
        final matchesTitle = task.title.toLowerCase().contains(normalizedQuery);
        final matchesTeam = task.team.label.toLowerCase().contains(normalizedQuery);
        if (!matchesTitle && !matchesTeam) return false;
      }

      final due = _dateOnly(task.dueDate);
      final diffDays = due.difference(today).inDays;

      return switch (filter) {
        TaskFilter.all => true,
        TaskFilter.active => !task.isCompleted,
        TaskFilter.today => !task.isCompleted && diffDays == 0,
        TaskFilter.upcoming => !task.isCompleted && diffDays > 0,
        TaskFilter.overdue => !task.isCompleted && diffDays < 0,
        TaskFilter.completed => task.isCompleted,
      };
    }).toList();
  }

  /// Groups filtered tasks into sections ("Bugün", "Yarın", "Yaklaşan", "Gecikmiş", "Tamamlanan").
  static List<TaskSection> groupTasks(List<TaskItem> tasks, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());

    final todayTasks = <TaskItem>[];
    final tomorrowTasks = <TaskItem>[];
    final upcomingTasks = <TaskItem>[];
    final overdueTasks = <TaskItem>[];
    final completedTasks = <TaskItem>[];

    for (final task in tasks) {
      if (task.isCompleted) {
        completedTasks.add(task);
        continue;
      }
      final diff = _dateOnly(task.dueDate).difference(today).inDays;
      if (diff == 0) {
        todayTasks.add(task);
      } else if (diff == 1) {
        tomorrowTasks.add(task);
      } else if (diff > 1) {
        upcomingTasks.add(task);
      } else {
        overdueTasks.add(task);
      }
    }

    return [
      if (todayTasks.isNotEmpty)
        TaskSection(title: 'Bugün', tasks: todayTasks, isHighlighted: true),
      if (tomorrowTasks.isNotEmpty)
        TaskSection(title: 'Yarın', tasks: tomorrowTasks, isHighlighted: true),
      if (upcomingTasks.isNotEmpty)
        TaskSection(title: 'Bu Hafta', tasks: upcomingTasks),
      if (overdueTasks.isNotEmpty)
        TaskSection(title: 'Gecikmiş', tasks: overdueTasks),
      if (completedTasks.isNotEmpty)
        TaskSection(title: 'Tamamlanan', tasks: completedTasks),
    ];
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// Derived provider returning the grouped sections for the active filter & search query.
final groupedTaskSectionsProvider = Provider<AsyncValue<List<TaskSection>>>((ref) {
  final tasksAsync = ref.watch(tasksControllerProvider);
  final filter = ref.watch(selectedTaskFilterProvider);
  final query = ref.watch(taskSearchQueryProvider);

  return tasksAsync.whenData((all) {
    final filtered = TasksController.filterTasks(all, filter: filter, query: query);
    return TasksController.groupTasks(filtered);
  });
});

/// Derived provider returning a single [TaskItem] by ID (or the Screen 4 default task if not found).
final taskByIdProvider = Provider.family<AsyncValue<TaskItem>, String>((ref, taskId) {
  final tasksAsync = ref.watch(tasksControllerProvider);
  return tasksAsync.whenData((tasks) {
    return tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => TaskItem(
        id: taskId,
        title: 'Etkinlik web sayfasını tamamla',
        team: TeamCategory.software,
        priority: Priority.high,
        dueDate: DateTime(2024, 10, 3),
      ),
    );
  });
});


