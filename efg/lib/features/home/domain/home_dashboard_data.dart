import 'package:flutter/foundation.dart';

import '../../tasks/domain/task_item.dart';

/// Aggregated counters & upcoming tasks displayed on the Home Dashboard (Screen 2).
@immutable
class HomeDashboardData {
  const HomeDashboardData({
    required this.activeTasksCount,
    required this.todayTasksCount,
    required this.overdueTasksCount,
    required this.completedTasksCount,
    required this.upcomingTasks,
    this.unreadNotificationsCount = 0,
  });

  final int activeTasksCount;
  final int todayTasksCount;
  final int overdueTasksCount;
  final int completedTasksCount;
  final List<TaskItem> upcomingTasks;
  final int unreadNotificationsCount;

  HomeDashboardData copyWith({
    int? activeTasksCount,
    int? todayTasksCount,
    int? overdueTasksCount,
    int? completedTasksCount,
    List<TaskItem>? upcomingTasks,
    int? unreadNotificationsCount,
  }) {
    return HomeDashboardData(
      activeTasksCount: activeTasksCount ?? this.activeTasksCount,
      todayTasksCount: todayTasksCount ?? this.todayTasksCount,
      overdueTasksCount: overdueTasksCount ?? this.overdueTasksCount,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      upcomingTasks: upcomingTasks ?? this.upcomingTasks,
      unreadNotificationsCount: unreadNotificationsCount ?? this.unreadNotificationsCount,
    );
  }

  factory HomeDashboardData.fromJson(Map<String, dynamic> json) {
    return HomeDashboardData(
      activeTasksCount: json['activeTasksCount'] as int? ?? 0,
      todayTasksCount: json['todayTasksCount'] as int? ?? 0,
      overdueTasksCount: json['overdueTasksCount'] as int? ?? 0,
      completedTasksCount: json['completedTasksCount'] as int? ?? 0,
      unreadNotificationsCount: json['unreadNotificationsCount'] as int? ?? 0,
      upcomingTasks: (json['upcomingTasks'] as List<dynamic>? ?? const [])
          .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

