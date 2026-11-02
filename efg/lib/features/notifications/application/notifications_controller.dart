import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/notifications_repository_impl.dart';
import '../domain/app_notification.dart';

/// Holds the active category filter tab on the Notifications screen.
final selectedNotificationFilterProvider =
    NotifierProvider<SelectedNotificationFilterNotifier, NotificationFilter>(
  SelectedNotificationFilterNotifier.new,
);

class SelectedNotificationFilterNotifier extends Notifier<NotificationFilter> {
  @override
  NotificationFilter build() => NotificationFilter.all;

  void select(NotificationFilter filter) => state = filter;
}

/// A timeline section of notifications ("Bugün", "Dün", "Geçmiş").
@immutable
class NotificationSection {
  const NotificationSection({
    required this.group,
    required this.items,
  });

  final NotificationTimeGroup group;
  final List<AppNotification> items;
}

final notificationsControllerProvider =
    AsyncNotifierProvider<NotificationsController, List<AppNotification>>(
  NotificationsController.new,
);

class NotificationsController extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() {
    return ref.watch(notificationsRepositoryProvider).fetchNotifications();
  }

  Future<void> refresh() async {
    final repo = ref.read(notificationsRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchNotifications);
  }

  Future<void> markAsRead(String notificationId) async {
    final current = state.value;
    if (current == null) return;

    state = AsyncData([
      for (final n in current)
        if (n.id == notificationId) n.copyWith(isUnread: false) else n,
    ]);

    try {
      await ref.read(notificationsRepositoryProvider).markAsRead(notificationId);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  Future<void> markAllAsRead() async {
    final current = state.value;
    if (current == null) return;

    state = AsyncData([
      for (final n in current) n.copyWith(isUnread: false),
    ]);

    try {
      await ref.read(notificationsRepositoryProvider).markAllAsRead();
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  static List<NotificationSection> groupAndFilter(
    List<AppNotification> all,
    NotificationFilter filter,
  ) {
    final filtered = filter == NotificationFilter.all
        ? all
        : all.where((n) => n.category == filter).toList();

    return [
      for (final group in NotificationTimeGroup.values)
        if (filtered.any((n) => n.timeGroup == group))
          NotificationSection(
            group: group,
            items: filtered.where((n) => n.timeGroup == group).toList(),
          ),
    ];
  }
}

/// Derived provider returning grouped notification sections for the active filter.
final groupedNotificationsProvider = Provider<AsyncValue<List<NotificationSection>>>((ref) {
  final allAsync = ref.watch(notificationsControllerProvider);
  final filter = ref.watch(selectedNotificationFilterProvider);
  return allAsync.whenData(
    (all) => NotificationsController.groupAndFilter(all, filter),
  );
});

