import 'package:flutter/foundation.dart';

/// Statistics displayed on the floating card in Screen 9 (Profile & Settings).
@immutable
class UserProfileStats {
  const UserProfileStats({
    required this.activeTasks,
    required this.completedTasks,
    required this.teamsCount,
    required this.tenureLabel,
  });

  final int activeTasks;
  final int completedTasks;
  final int teamsCount;
  final String tenureLabel;
}

