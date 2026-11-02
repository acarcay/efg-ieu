import 'calendar_event.dart';

/// Contract for loading & creating calendar events.
abstract interface class CalendarRepository {
  Future<List<CalendarEvent>> fetchEvents();

  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime date,
    required String timeLabel,
    required String subtitle,
    EventAccent accent = EventAccent.orange,
  });
}

