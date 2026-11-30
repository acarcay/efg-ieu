import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../domain/calendar_event.dart';
import '../domain/calendar_repository.dart';
import 'mock_calendar_repository.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (AppConfig.useMockApi) return MockCalendarRepository();
  return SupabaseCalendarRepository(
    ref.watch(supabaseClientProvider),
    MockCalendarRepository(latency: Duration.zero),
  );
});

/// Supabase PostgreSQL implementation for calendar events (`calendar_events`).
class SupabaseCalendarRepository implements CalendarRepository {
  SupabaseCalendarRepository(this._supabase, this._fallback);

  final SupabaseClient _supabase;
  final MockCalendarRepository _fallback;

  @override
  Future<List<CalendarEvent>> fetchEvents() {
    return withSupabaseFallback(
      () async {
        final rows = await _supabase
            .from('calendar_events')
            .select()
            .order('event_date', ascending: true);

        return (rows as List<dynamic>)
            .map((row) => _mapRow(row as Map<String, dynamic>))
            .toList();
      },
      _fallback.fetchEvents,
    );
  }

  @override
  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime date,
    required String timeLabel,
    required String subtitle,
    EventAccent accent = EventAccent.orange,
  }) {
    return withSupabaseFallback(
      () async {
        final id = 'evt-${DateTime.now().millisecondsSinceEpoch}';
        final normalizedDate = DateTime(date.year, date.month, date.day);
        final cleanTime = timeLabel.trim().isEmpty ? 'Tüm gün' : timeLabel.trim();

        await _supabase.from('calendar_events').insert({
          'id': id,
          'title': title.trim(),
          'event_date': normalizedDate.toIso8601String(),
          'time_label': cleanTime,
          'subtitle': subtitle.trim(),
          'accent': accent.name,
        });

        return CalendarEvent(
          id: id,
          title: title.trim(),
          date: normalizedDate,
          timeLabel: cleanTime,
          subtitle: subtitle.trim(),
          accent: accent,
        );
      },
      () => _fallback.createEvent(
        title: title,
        date: date,
        timeLabel: timeLabel,
        subtitle: subtitle,
        accent: accent,
      ),
    );
  }

  static CalendarEvent _mapRow(Map<String, dynamic> row) {
    final parsedDate = DateTime.parse(row['event_date'] as String).toLocal();
    return CalendarEvent(
      id: row['id'] as String,
      title: row['title'] as String,
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      timeLabel: row['time_label'] as String? ?? 'Tüm gün',
      subtitle: row['subtitle'] as String? ?? '',
      accent: EventAccent.values.firstWhere(
        (e) => e.name == row['accent'],
        orElse: () => EventAccent.orange,
      ),
    );
  }
}
