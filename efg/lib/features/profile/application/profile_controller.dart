import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_user.dart';
import '../../tasks/application/tasks_controller.dart';
import '../../teams/application/teams_controller.dart';
import '../domain/user_profile_stats.dart';

/// Computes live statistics metrics shown on the floating Profile card from tasks & teams.
final userProfileStatsProvider = Provider<UserProfileStats>((ref) {
  final tasks = ref.watch(tasksControllerProvider).value ?? const [];
  final teams = ref.watch(teamsControllerProvider).value ?? const [];
  final user = ref.watch(authControllerProvider).user;

  final activeTasks = tasks.where((t) => !t.isCompleted).length;
  final completedTasks = tasks.where((t) => t.isCompleted).length;

  return UserProfileStats(
    activeTasks: activeTasks,
    completedTasks: completedTasks,
    teamsCount: teams.length,
    tenureLabel: user?.clubRole.label ?? 'Üye',
  );
});

/// Controls the app's appearance mode ("Açık" / "Koyu") and persists it.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  static const _storageKey = 'app_theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final saved = prefs.getString(_storageKey);
    return saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  void setMode(ThemeMode mode) {
    state = mode;
    ref
        .read(sharedPreferencesProvider)
        .setString(_storageKey, mode == ThemeMode.dark ? 'dark' : 'light');
  }

  void toggle() => setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  String get currentLabel => state == ThemeMode.dark ? 'Koyu' : 'Açık';
}

/// Notification settings preferences controlled from the Profile screen.
@immutable
class NotificationPreferences {
  const NotificationPreferences({
    this.taskAssignments = true,
    this.dueDateReminders = true,
    this.clubAnnouncements = true,
    this.commentMentions = true,
  });

  final bool taskAssignments;
  final bool dueDateReminders;
  final bool clubAnnouncements;
  final bool commentMentions;

  NotificationPreferences copyWith({
    bool? taskAssignments,
    bool? dueDateReminders,
    bool? clubAnnouncements,
    bool? commentMentions,
  }) {
    return NotificationPreferences(
      taskAssignments: taskAssignments ?? this.taskAssignments,
      dueDateReminders: dueDateReminders ?? this.dueDateReminders,
      clubAnnouncements: clubAnnouncements ?? this.clubAnnouncements,
      commentMentions: commentMentions ?? this.commentMentions,
    );
  }
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesController, NotificationPreferences>(
  NotificationPreferencesController.new,
);

class NotificationPreferencesController extends Notifier<NotificationPreferences> {
  static const _keyTasks = 'notif_pref_tasks';
  static const _keyDueDates = 'notif_pref_due_dates';
  static const _keyAnnouncements = 'notif_pref_announcements';
  static const _keyMentions = 'notif_pref_mentions';

  @override
  NotificationPreferences build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return NotificationPreferences(
      taskAssignments: prefs.getBool(_keyTasks) ?? true,
      dueDateReminders: prefs.getBool(_keyDueDates) ?? true,
      clubAnnouncements: prefs.getBool(_keyAnnouncements) ?? true,
      commentMentions: prefs.getBool(_keyMentions) ?? true,
    );
  }

  void update(NotificationPreferences next) {
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setBool(_keyTasks, next.taskAssignments);
    prefs.setBool(_keyDueDates, next.dueDateReminders);
    prefs.setBool(_keyAnnouncements, next.clubAnnouncements);
    prefs.setBool(_keyMentions, next.commentMentions);
  }
}
