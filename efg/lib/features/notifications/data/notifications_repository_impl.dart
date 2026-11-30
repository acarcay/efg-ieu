import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../domain/app_notification.dart';
import '../domain/notifications_repository.dart';
import 'mock_notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  if (AppConfig.useMockApi) return MockNotificationsRepository();
  return SupabaseNotificationsRepository(
    ref.watch(supabaseClientProvider),
    MockNotificationsRepository(latency: Duration.zero),
  );
});

/// Supabase PostgreSQL implementation for user notifications (`notifications`).
class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository(this._supabase, this._fallback);

  final SupabaseClient _supabase;
  final MockNotificationsRepository _fallback;

  @override
  Future<List<AppNotification>> fetchNotifications() {
    return withSupabaseFallback(
      () async {
        final rows = await _supabase
            .from('notifications')
            .select()
            .order('created_at', ascending: true);

        return (rows as List<dynamic>)
            .map((row) => _mapRow(row as Map<String, dynamic>))
            .toList();
      },
      _fallback.fetchNotifications,
    );
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return withSupabaseFallback(
      () => _supabase
          .from('notifications')
          .update({'is_unread': false})
          .eq('id', notificationId),
      () => _fallback.markAsRead(notificationId),
    );
  }

  @override
  Future<void> markAllAsRead() {
    return withSupabaseFallback(
      () => _supabase
          .from('notifications')
          .update({'is_unread': false})
          .eq('is_unread', true),
      _fallback.markAllAsRead,
    );
  }

  static AppNotification _mapRow(Map<String, dynamic> row) {
    return AppNotification(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String? ?? '',
      timestampLabel: row['timestamp_label'] as String? ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == row['type'],
        orElse: () => NotificationType.system,
      ),
      timeGroup: NotificationTimeGroup.values.firstWhere(
        (e) => e.name == row['time_group'],
        orElse: () => NotificationTimeGroup.today,
      ),
      isUnread: row['is_unread'] as bool? ?? false,
      targetTaskId: row['target_task_id'] as String?,
      opensAnnouncements: row['opens_announcements'] as bool? ?? false,
    );
  }
}
