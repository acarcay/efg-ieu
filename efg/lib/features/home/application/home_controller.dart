import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tasks/domain/task_item.dart';
import '../data/home_repository_impl.dart';
import '../domain/home_dashboard_data.dart';

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeDashboardData>(HomeController.new);

class HomeController extends AsyncNotifier<HomeDashboardData> {
  @override
  Future<HomeDashboardData> build() {
    return ref.watch(homeRepositoryProvider).fetchDashboard();
  }

  /// Pull-to-refresh handler.
  Future<void> refresh() async {
    final repo = ref.read(homeRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchDashboard);
  }

  /// Optimistically toggles a task's completion status and updates counters.
  Future<void> toggleTask(String taskId) async {
    final current = state.value;
    if (current == null) return;

    final index = current.upcomingTasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = current.upcomingTasks[index];
    final nextCompleted = !task.isCompleted;
    final delta = nextCompleted ? 1 : -1;

    final updatedTasks = List<TaskItem>.of(current.upcomingTasks)
      ..[index] = task.copyWith(
        status: nextCompleted ? TaskStatus.completed : TaskStatus.inProgress,
      );

    state = AsyncData(
      current.copyWith(
        activeTasksCount: (current.activeTasksCount - delta).clamp(0, 999),
        completedTasksCount: (current.completedTasksCount + delta).clamp(0, 999),
        upcomingTasks: updatedTasks,
      ),
    );

    try {
      await ref
          .read(homeRepositoryProvider)
          .toggleTaskCompletion(taskId: taskId, isCompleted: nextCompleted);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }
}

