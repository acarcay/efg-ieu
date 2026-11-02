import 'package:efg/features/calendar/domain/calendar_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openCalendarScreen(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Görevler')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tasks_calendar_button')));
    await tester.pumpAndSettle();
  }

  testWidgets('Screen 10: renders Takvim header, view toggles, TableCalendar (Ekim 2024), and 8 Ekim 2024 events', (tester) async {
    await openCalendarScreen(tester);

    // 1. Header & view toggle buttons
    expect(find.text('Takvim'), findsOneWidget);
    expect(find.byKey(const Key('calendar_view_month')), findsOneWidget);
    expect(find.byKey(const Key('calendar_view_week')), findsOneWidget);
    expect(find.byKey(const Key('calendar_view_list')), findsOneWidget);

    // 2. TableCalendar widget & Ekim 2024 header
    expect(find.byType(TableCalendar<CalendarEvent>), findsOneWidget);
    expect(find.text('Ekim 2024'), findsOneWidget);

    // 3. Daily Agenda Section for 8 Ekim 2024
    expect(find.text('8 Ekim 2024'), findsOneWidget);
    expect(find.byKey(const Key('calendar_add_event')), findsOneWidget);

    // Card 1
    expect(find.text('18:00 - 20:00'), findsOneWidget);
    expect(find.text('Teknoloji ve Gelecek Paneli'), findsOneWidget);
    expect(find.text('A Blok Konferans Salonu'), findsOneWidget);

    // Card 2
    expect(find.text('Tüm gün'), findsOneWidget);
    expect(find.text('Sponsor görüşmeleri listesi'), findsOneWidget);
    expect(find.text('Sponsorluk'), findsOneWidget);
  });

  testWidgets('selecting another date dynamically updates the daily agenda list', (tester) async {
    await openCalendarScreen(tester);

    // Tap day 10 on the calendar grid -> 10 Ekim 2024 has "Genel Kurul Toplantısı"
    await tester.tap(find.text('10').first);
    await tester.pumpAndSettle();

    expect(find.text('10 Ekim 2024'), findsOneWidget);
    expect(find.text('Genel Kurul Toplantısı'), findsOneWidget);
    expect(find.text('Teknoloji ve Gelecek Paneli'), findsNothing);

    // Tap day 12 on the calendar grid -> empty state
    await tester.tap(find.text('12').first);
    await tester.pumpAndSettle();

    expect(find.text('12 Ekim 2024'), findsOneWidget);
    expect(find.text('Bu tarihte planlanmış etkinlik bulunmuyor.'), findsOneWidget);
  });

  testWidgets('+ Etkinlik Ekle opens sheet and adds a new event to the selected day', (tester) async {
    await openCalendarScreen(tester);

    await tester.tap(find.byKey(const Key('calendar_add_event')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('create_event_title')),
      'Yapay Zeka Çalıştayı',
    );
    await tester.tap(find.byKey(const Key('create_event_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Yapay Zeka Çalıştayı'), findsOneWidget);
  });
}
