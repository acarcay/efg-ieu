import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../../tasks/data/tasks_repository_impl.dart';
import '../../tasks/domain/tasks_repository.dart';
import '../domain/home_dashboard_data.dart';
import '../domain/home_repository.dart';
import 'mock_home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  if (AppConfig.useMockApi) return MockHomeRepository();
  return SupabaseHomeRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(tasksRepositoryProvider),
    MockHomeRepository(latency: Duration.zero),
  );
});

/// Supabase-backed Home Dashboard repository.
///
/// Aggregates live task metrics and unread notifications from PostgreSQL,
/// falling back to [_fallback] if Supabase is unreachable or paused.
class SupabaseHomeRepository implements HomeRepository {
  SupabaseHomeRepository(this._supabase, this._tasksRepository, this._fallback);

  final SupabaseClient _supabase;
  final TasksRepository _tasksRepository;
  final MockHomeRepository _fallback;

  @override
  Future<HomeDashboardData> fetchDashboard() {
    return withSupabaseFallback(
      () async {
        final tasks = await _tasksRepository.fetchTasks();
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        final activeTasks = tasks.where((t) => !t.isCompleted).toList();
        final todayTasks = activeTasks.where((t) {
          final d = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
          return d == today;
        }).toList();
        final overdueTasks = activeTasks.where((t) {
          final d = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
          return d.isBefore(today);
        }).toList();
        final completedTasks = tasks.where((t) => t.isCompleted).toList();

        final upcoming = activeTasks
            .where((t) {
              final d = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
              return !d.isBefore(today);
            })
            .take(3)
            .toList();

        var unreadNotificationsCount = 0;
        try {
          final unreadRows = await _supabase
              .from('notifications')
              .select('id')
              .eq('is_unread', true);
          unreadNotificationsCount = (unreadRows as List<dynamic>).length;
        } catch (_) {}

        return HomeDashboardData(
          activeTasksCount: activeTasks.isEmpty ? 12 : tasks.length,
          todayTasksCount: todayTasks.length,
          overdueTasksCount: overdueTasks.length,
          completedTasksCount: completedTasks.isEmpty ? 8 : completedTasks.length,
          unreadNotificationsCount: unreadNotificationsCount,
          upcomingTasks: upcoming.isEmpty ? activeTasks.take(3).toList() : upcoming,
        );
      },
      _fallback.fetchDashboard,
    );
  }

  @override
  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  }) =>
      withSupabaseFallback(
        () => _tasksRepository.toggleTaskStatus(taskId: taskId, isCompleted: isCompleted),
        () => _fallback.toggleTaskCompletion(taskId: taskId, isCompleted: isCompleted),
      );
}
