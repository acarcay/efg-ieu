import '../domain/app_notification.dart';
import '../domain/notifications_repository.dart';

/// In-memory notifications repository seeded with the exact items from Screen 8.
class MockNotificationsRepository implements NotificationsRepository {
  MockNotificationsRepository({this.latency = const Duration(milliseconds: 180)});

  final Duration latency;

  List<AppNotification>? _cache;

  List<AppNotification> _seed() => const [
        // Bugün
        AppNotification(
          id: 'notif-1',
          title: 'Sana bir görev atandı',
          description: 'Etkinlik web sayfasını tamamla',
          timestampLabel: '1 saat önce',
          type: NotificationType.taskAssigned,
          timeGroup: NotificationTimeGroup.today,
          isUnread: true,
          targetTaskId: 'task-1',
        ),
        AppNotification(
          id: 'notif-2',
          title: 'Görevinin teslim tarihine 1 gün kaldı',
          description: 'Afiş tasarımları',
          timestampLabel: '3 saat önce',
          type: NotificationType.taskReminder,
          timeGroup: NotificationTimeGroup.today,
          isUnread: true,
          targetTaskId: 'task-6',
        ),
        AppNotification(
          id: 'notif-3',
          title: 'Yeni bir duyuru paylaşıldı',
          description: 'Genel Kurul Toplantısı',
          timestampLabel: '5 saat önce',
          type: NotificationType.announcement,
          timeGroup: NotificationTimeGroup.today,
          isUnread: true,
          opensAnnouncements: true,
        ),

        // Dün
        AppNotification(
          id: 'notif-4',
          title: 'Görevin tamamlandı olarak işaretlendi',
          description: 'Logo revizyonu',
          timestampLabel: '1 gün önce',
          type: NotificationType.taskCompleted,
          timeGroup: NotificationTimeGroup.yesterday,
          isUnread: false,
          targetTaskId: 'task-10',
        ),
        AppNotification(
          id: 'notif-5',
          title: 'Ali Demir senin görevine yorum yaptı',
          description: 'API entegrasyonunu tamamladım.',
          timestampLabel: '1 gün önce',
          type: NotificationType.comment,
          timeGroup: NotificationTimeGroup.yesterday,
          isUnread: false,
          targetTaskId: 'task-1',
        ),

        // Geçmiş
        AppNotification(
          id: 'notif-6',
          title: 'Kulüp üyeliğin onaylandı',
          description: '2024-2025 dönemi aktif üyeliğin tanımlandı.',
          timestampLabel: '3 gün önce',
          type: NotificationType.system,
          timeGroup: NotificationTimeGroup.older,
          isUnread: false,
        ),
      ];

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<AppNotification>.unmodifiable(_cache ??= _seed());
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
    final list = _cache ?? _seed();
    _cache = [
      for (final n in list)
        if (n.id == notificationId) n.copyWith(isUnread: false) else n,
    ];
  }

  @override
  Future<void> markAllAsRead() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    final list = _cache ?? _seed();
    _cache = [
      for (final n in list) n.copyWith(isUnread: false),
    ];
  }
}

