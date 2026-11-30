import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../domain/user_profile_stats.dart';

/// Provides the 4 statistics metrics shown on the floating Profile card (Screen 9).
final userProfileStatsProvider = Provider<UserProfileStats>((ref) {
  return const UserProfileStats(
    activeTasks: 12,
    completedTasks: 28,
    teamsCount: 4,
    tenureLabel: '1 yıl',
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
  @override
  NotificationPreferences build() => const NotificationPreferences();

  void update(NotificationPreferences next) => state = next;
}

