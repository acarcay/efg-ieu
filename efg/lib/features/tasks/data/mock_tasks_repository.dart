import '../../../core/constants/app_colors.dart';
import '../domain/task_item.dart';
import '../domain/tasks_repository.dart';

/// In-memory tasks repository seeded with the exact tasks & counts from Screen 3:
/// - Tümü (12)
/// - Bugün (3)
/// - Yaklaşan (5) -> Yarın (2) + Bu Hafta (3)
/// - Gecikmiş (1)
/// - Tamamlanan (3)
class MockTasksRepository implements TasksRepository {
  MockTasksRepository({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;

  List<TaskItem>? _cache;

  List<TaskItem> _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    return [
      // Bugün (3)
      TaskItem(
        id: 'task-3',
        title: 'Sponsor listesi güncelleme',
        team: TeamCategory.sponsorship,
        priority: Priority.high,
        dueDate: today,
        description: 'Yeni dönem potansiyel sponsor firmaların iletişim bilgilerinin güncellenmesi.',
      ),
      TaskItem(
        id: 'task-4',
        title: 'Etkinlik duyuru postu',
        team: TeamCategory.socialMedia,
        priority: Priority.medium,
        dueDate: today,
        description: 'Genel kurul toplantısı için Instagram ve LinkedIn duyuru görsellerinin paylaşılması.',
      ),
      TaskItem(
        id: 'task-5',
        title: 'Toplantı notlarını düzenle',
        team: TeamCategory.management,
        priority: Priority.low,
        dueDate: today,
        description: 'Haftalık yönetim kurulu toplantı tutanaklarının kulüp arşivine eklenmesi.',
      ),

      // Yarın (2)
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
        id: 'task-6',
        title: 'Afiş tasarımları',
        team: TeamCategory.design,
        priority: Priority.medium,
        dueDate: tomorrow,
        description: 'Teknoloji ve Gelecek Paneli için kampüs içi baskı afişlerinin hazırlanması.',
      ),

      // Bu Hafta / Yaklaşan (3 more -> total 5 upcoming)
      TaskItem(
        id: 'task-2',
        title: 'Instagram post tasarımı',
        team: TeamCategory.socialMedia,
        priority: Priority.medium,
        dueDate: today.add(const Duration(days: 3)),
        description: 'Tanıtım haftası için sosyal medya duyuru görsellerinin hazırlanması.',
      ),
      TaskItem(
        id: 'task-7',
        title: 'Konuşmacı davet e-postaları',
        team: TeamCategory.humanResources,
        priority: Priority.high,
        dueDate: today.add(const Duration(days: 4)),
        description: 'Panel konuşmacılarına resmi davet ve program akışının iletilmesi.',
      ),
      TaskItem(
        id: 'task-8',
        title: 'Mobil uygulama API entegrasyonu',
        team: TeamCategory.software,
        priority: Priority.high,
        dueDate: today.add(const Duration(days: 5)),
        description: 'Kulüp mobil uygulamasının görev ve duyuru servislerinin bağlanması.',
      ),

      // Gecikmiş (1)
      TaskItem(
        id: 'task-9',
        title: 'Kulüp tüzüğü revizyonu',
        team: TeamCategory.management,
        priority: Priority.medium,
        dueDate: yesterday,
        description: 'Yeni dönem kulüp iç tüzük maddelerinin gözden geçirilmesi.',
      ),

      // Tamamlanan (3)
      TaskItem(
        id: 'task-10',
        title: 'Logo revizyonu',
        team: TeamCategory.design,
        priority: Priority.low,
        dueDate: yesterday,
        status: TaskStatus.completed,
      ),
      TaskItem(
        id: 'task-11',
        title: 'Yeni dönem bütçe planı',
        team: TeamCategory.sponsorship,
        priority: Priority.medium,
        dueDate: yesterday,
        status: TaskStatus.completed,
      ),
      TaskItem(
        id: 'task-12',
        title: 'Oryantasyon sunumu hazırlığı',
        team: TeamCategory.humanResources,
        priority: Priority.low,
        dueDate: yesterday,
        status: TaskStatus.completed,
      ),
    ];
  }

  @override
  Future<List<TaskItem>> fetchTasks() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<TaskItem>.unmodifiable(_cache ??= _seed());
  }

  @override
  Future<TaskItem> createTask({
    required String title,
    required TeamCategory team,
    required Priority priority,
    required DateTime dueDate,
    String description = '',
    String? assigneeName,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    final list = List<TaskItem>.of(_cache ?? _seed());
    final cleanAssignee = (assigneeName ?? '').trim();
    final created = TaskItem(
      id: 'task-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      team: team,
      priority: priority,
      dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
      description: description.trim(),
      assigneeName: cleanAssignee.isEmpty ? 'Acar Acay' : cleanAssignee,
      attachments: const [],
      subtasks: const [],
    );
    list.insert(0, created);
    _cache = list;
    return created;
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
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    final list = List<TaskItem>.of(_cache ?? _seed());
    final index = list.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw StateError('Task $taskId not found');
    }
    final updated = list[index].copyWith(
      title: title.trim(),
      team: team,
      priority: priority,
      dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
      description: description.trim(),
      assigneeName: assigneeName.trim().isEmpty ? list[index].assigneeName : assigneeName.trim(),
    );
    list[index] = updated;
    _cache = list;
    return updated;
  }

  @override
  Future<void> toggleTaskStatus({required String taskId, required bool isCompleted}) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final list = _cache ?? _seed();
    _cache = [
      for (final t in list)
        if (t.id == taskId)
          t.copyWith(status: isCompleted ? TaskStatus.completed : TaskStatus.inProgress)
        else
          t,
    ];
  }

  @override
  Future<void> toggleSubTask({
    required String taskId,
    required String subTaskId,
    required bool isCompleted,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    final list = _cache ?? _seed();
    _cache = [
      for (final t in list)
        if (t.id == taskId)
          t.copyWith(
            subtasks: [
              for (final s in t.subtasks)
                if (s.id == subTaskId) s.copyWith(isCompleted: isCompleted) else s,
            ],
          )
        else
          t,
    ];
  }

  @override
  Future<void> deleteTask(String taskId) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final list = _cache ?? _seed();
    _cache = list.where((t) => t.id != taskId).toList();
  }
}

