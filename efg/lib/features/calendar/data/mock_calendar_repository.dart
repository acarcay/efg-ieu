import '../domain/calendar_event.dart';
import '../domain/calendar_repository.dart';

/// In-memory calendar repository seeded with October 2024 events matching Screen 10.
class MockCalendarRepository implements CalendarRepository {
  MockCalendarRepository({this.latency = const Duration(milliseconds: 180)});

  final Duration latency;

  List<CalendarEvent>? _cache;

  List<CalendarEvent> _seed() => [
        // 8 Ekim 2024 (Selected date in Screen 10)
        CalendarEvent(
          id: 'evt-1',
          title: 'Teknoloji ve Gelecek Paneli',
          date: DateTime(2024, 10, 8),
          timeLabel: '18:00 - 20:00',
          subtitle: 'A Blok Konferans Salonu',
          accent: EventAccent.orange,
        ),
        CalendarEvent(
          id: 'evt-2',
          title: 'Sponsor görüşmeleri listesi',
          date: DateTime(2024, 10, 8),
          timeLabel: 'Tüm gün',
          subtitle: 'Sponsorluk',
          accent: EventAccent.blue,
        ),
        // Other October 2024 dates with event markers
        CalendarEvent(
          id: 'evt-3',
          title: 'Etkinlik web sayfasını tamamla',
          date: DateTime(2024, 10, 3),
          timeLabel: 'Tüm gün',
          subtitle: 'Yazılım',
          accent: EventAccent.orange,
        ),
        CalendarEvent(
          id: 'evt-4',
          title: 'Genel Kurul Toplantısı',
          date: DateTime(2024, 10, 10),
          timeLabel: '18:00 - 19:30',
          subtitle: 'A Blok Konferans Salonu',
          accent: EventAccent.orange,
        ),
        CalendarEvent(
          id: 'evt-5',
          title: 'Flutter Mobil Geliştirme Atölyesi',
          date: DateTime(2024, 10, 15),
          timeLabel: '16:30 - 18:30',
          subtitle: 'M Blok Mac Lab',
          accent: EventAccent.blue,
        ),
        CalendarEvent(
          id: 'evt-6',
          title: 'Tasarım Ekibi Sprint Değerlendirmesi',
          date: DateTime(2024, 10, 22),
          timeLabel: '17:00 - 18:00',
          subtitle: 'Kulüp Odası',
          accent: EventAccent.green,
        ),
      ];

  @override
  Future<List<CalendarEvent>> fetchEvents() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<CalendarEvent>.unmodifiable(_cache ??= _seed());
  }

  @override
  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime date,
    required String timeLabel,
    required String subtitle,
    EventAccent accent = EventAccent.orange,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    final list = List<CalendarEvent>.of(_cache ?? _seed());
    final created = CalendarEvent(
      id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      date: DateTime(date.year, date.month, date.day),
      timeLabel: timeLabel.trim().isEmpty ? 'Tüm gün' : timeLabel.trim(),
      subtitle: subtitle.trim(),
      accent: accent,
    );
    list.add(created);
    _cache = list;
    return created;
  }
}

