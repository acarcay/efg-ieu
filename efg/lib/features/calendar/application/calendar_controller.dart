import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/calendar_repository_impl.dart';
import '../domain/calendar_event.dart';

/// Default selected date matching Screen 10 ("8 Ekim 2024").
final defaultCalendarDate = DateTime(2024, 10, 8);

/// Holds the currently selected date on the Calendar screen.
final selectedCalendarDateProvider =
    NotifierProvider<SelectedCalendarDateNotifier, DateTime>(SelectedCalendarDateNotifier.new);

class SelectedCalendarDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => defaultCalendarDate;

  void select(DateTime day) {
    state = DateTime(day.year, day.month, day.day);
  }
}

/// Holds the active view mode (Month, Week, List) on the Calendar screen.
final calendarViewModeProvider =
    NotifierProvider<CalendarViewModeNotifier, CalendarViewMode>(CalendarViewModeNotifier.new);

class CalendarViewModeNotifier extends Notifier<CalendarViewMode> {
  @override
  CalendarViewMode build() => CalendarViewMode.month;

  void select(CalendarViewMode mode) => state = mode;
}

final calendarControllerProvider =
    AsyncNotifierProvider<CalendarController, List<CalendarEvent>>(CalendarController.new);

class CalendarController extends AsyncNotifier<List<CalendarEvent>> {
  @override
  Future<List<CalendarEvent>> build() {
    return ref.watch(calendarRepositoryProvider).fetchEvents();
  }

  Future<void> refresh() async {
    final repo = ref.read(calendarRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchEvents);
  }

  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime date,
    required String timeLabel,
    required String subtitle,
    EventAccent accent = EventAccent.orange,
  }) async {
    final created = await ref.read(calendarRepositoryProvider).createEvent(
          title: title,
          date: date,
          timeLabel: timeLabel,
          subtitle: subtitle,
          accent: accent,
        );
    final current = state.value ?? const <CalendarEvent>[];
    state = AsyncData([...current, created]);
    return created;
  }

  /// Returns all events scheduled on [day].
  static List<CalendarEvent> eventsForDay(List<CalendarEvent> all, DateTime day) {
    return all
        .where(
          (e) =>
              e.date.year == day.year &&
              e.date.month == day.month &&
              e.date.day == day.day,
        )
        .toList();
  }
}

