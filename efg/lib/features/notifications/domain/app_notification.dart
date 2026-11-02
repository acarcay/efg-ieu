import 'package:flutter/foundation.dart';

/// Filter tabs on the Notifications screen (Screen 8).
enum NotificationFilter {
  all('Tümü'),
  tasks('Görevler'),
  announcements('Duyurular'),
  system('Sistem');

  const NotificationFilter(this.label);

  final String label;
}

/// Visual/semantic type of notification item.
enum NotificationType {
  taskAssigned,
  taskReminder,
  announcement,
  taskCompleted,
  comment,
  system,
}

/// Timeline section bucket ("Bugün", "Dün", "Geçmiş").
enum NotificationTimeGroup {
  today('Bugün'),
  yesterday('Dün'),
  older('Geçmiş');

  const NotificationTimeGroup(this.label);

  final String label;
}

/// Represents a single notification item in the Notifications Center (Screen 8).
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.timestampLabel,
    required this.type,
    required this.timeGroup,
    this.isUnread = false,
    this.targetTaskId,
    this.opensAnnouncements = false,
  });

  final String id;
  final String title;
  final String description;
  final String timestampLabel;
  final NotificationType type;
  final NotificationTimeGroup timeGroup;
  final bool isUnread;

  /// Deep-link target task ID (opens `/tasks/:taskId` when non-null).
  final String? targetTaskId;

  /// True when tapping should deep-link to `/announcements`.
  final bool opensAnnouncements;

  NotificationFilter get category => switch (type) {
        NotificationType.taskAssigned ||
        NotificationType.taskReminder ||
        NotificationType.taskCompleted ||
        NotificationType.comment =>
          NotificationFilter.tasks,
        NotificationType.announcement => NotificationFilter.announcements,
        NotificationType.system => NotificationFilter.system,
      };

  AppNotification copyWith({
    String? id,
    String? title,
    String? description,
    String? timestampLabel,
    NotificationType? type,
    NotificationTimeGroup? timeGroup,
    bool? isUnread,
    String? targetTaskId,
    bool? opensAnnouncements,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      timestampLabel: timestampLabel ?? this.timestampLabel,
      type: type ?? this.type,
      timeGroup: timeGroup ?? this.timeGroup,
      isUnread: isUnread ?? this.isUnread,
      targetTaskId: targetTaskId ?? this.targetTaskId,
      opensAnnouncements: opensAnnouncements ?? this.opensAnnouncements,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      timestampLabel: json['timestampLabel'] as String? ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.system,
      ),
      timeGroup: NotificationTimeGroup.values.firstWhere(
        (e) => e.name == json['timeGroup'],
        orElse: () => NotificationTimeGroup.today,
      ),
      isUnread: json['isUnread'] as bool? ?? false,
      targetTaskId: json['targetTaskId'] as String?,
      opensAnnouncements: json['opensAnnouncements'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'timestampLabel': timestampLabel,
        'type': type.name,
        'timeGroup': timeGroup.name,
        'isUnread': isUnread,
        'targetTaskId': targetTaskId,
        'opensAnnouncements': opensAnnouncements,
      };
}

