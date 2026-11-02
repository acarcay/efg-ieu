import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/app_notification.dart';
import '../domain/notifications_repository.dart';
import 'mock_notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  if (AppConfig.useMockApi) return MockNotificationsRepository();
  return RemoteNotificationsRepository(ref.watch(apiClientProvider));
});

/// REST implementation for user notifications.
class RemoteNotificationsRepository implements NotificationsRepository {
  RemoteNotificationsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    final list = await _api.get<List<dynamic>>('/notifications');
    return list.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) =>
      _api.patch<void>('/notifications/$notificationId/read');

  @override
  Future<void> markAllAsRead() => _api.post<void>('/notifications/read-all');
}

