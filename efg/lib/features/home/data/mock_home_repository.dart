import '../../../core/constants/app_colors.dart';
import '../../tasks/domain/task_item.dart';
import '../domain/home_dashboard_data.dart';
import '../domain/home_repository.dart';

/// In-memory implementation matching Screen 2 of the IUE Tech Club mockups.
class MockHomeRepository implements HomeRepository {
  MockHomeRepository({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;

  HomeDashboardData? _cache;

  HomeDashboardData _initialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final oct3 = DateTime(2024, 10, 3);

    return HomeDashboardData(
      activeTasksCount: 12,
      todayTasksCount: 3,
      overdueTasksCount: 1,
      completedTasksCount: 8,
      unreadNotificationsCount: 3,
      upcomingTasks: [
        TaskItem(
          id: 'task-1',
          title: 'Etkinlik web sayfasını tamamla',
          team: TeamCategory.software,
          priority: Priority.high,
          dueDate: tomorrow,
          description:
              'Kulübümüzün etkinlik sayfası için yeni tasarımın frontend geliştirmesi yapılacak. Responsive olmalı ve mobil uyumlu olmalı.',
        ),
        TaskItem(
          id: 'task-2',
          title: 'Instagram post tasarımı',
          team: TeamCategory.socialMedia,
          priority: Priority.medium,
          dueDate: oct3,
          description: 'Tanıtım haftası için sosyal medya duyuru görsellerinin hazırlanması.',
        ),
        TaskItem(
          id: 'task-3',
          title: 'Sponsor listesi güncelleme',
          team: TeamCategory.sponsorship,
          priority: Priority.high,
          dueDate: today,
          description: 'Yeni dönem potansiyel sponsor firmaların iletişim bilgilerinin güncellenmesi.',
        ),
      ],
    );
  }

  @override
  Future<HomeDashboardData> fetchDashboard() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return _cache ??= _initialData();
  }

  @override
  Future<void> toggleTaskCompletion({required String taskId, required bool isCompleted}) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    final current = _cache ?? _initialData();
    final updatedTasks = [
      for (final t in current.upcomingTasks)
        if (t.id == taskId)
          t.copyWith(status: isCompleted ? TaskStatus.completed : TaskStatus.inProgress)
        else
          t,
    ];
    final delta = isCompleted ? 1 : -1;
    _cache = current.copyWith(
      activeTasksCount: (current.activeTasksCount - delta).clamp(0, 999),
      completedTasksCount: (current.completedTasksCount + delta).clamp(0, 999),
      upcomingTasks: updatedTasks,
    );
  }
}

