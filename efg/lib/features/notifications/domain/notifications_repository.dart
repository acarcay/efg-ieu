import 'app_notification.dart';

/// Contract for loading & updating user notifications.
abstract interface class NotificationsRepository {
  Future<List<AppNotification>> fetchNotifications();

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}

