import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/calendar_event.dart';
import '../domain/calendar_repository.dart';
import 'mock_calendar_repository.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (AppConfig.useMockApi) return MockCalendarRepository();
  return RemoteCalendarRepository(ref.watch(apiClientProvider));
});

/// REST implementation for calendar events.
class RemoteCalendarRepository implements CalendarRepository {
  RemoteCalendarRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<CalendarEvent>> fetchEvents() async {
    final list = await _api.get<List<dynamic>>('/events');
    return list.map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime date,
    required String timeLabel,
    required String subtitle,
    EventAccent accent = EventAccent.orange,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/events',
      data: {
        'title': title.trim(),
        'date': date.toIso8601String(),
        'timeLabel': timeLabel.trim(),
        'subtitle': subtitle.trim(),
        'accent': accent.name,
      },
    );
    return CalendarEvent.fromJson(json);
  }
}

