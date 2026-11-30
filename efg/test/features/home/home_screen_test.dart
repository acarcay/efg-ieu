import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  testWidgets(
    'renders greeting, motivational banner, 4 metric cards, and upcoming tasks',
    (tester) async {
      await pumpApp(tester);
      await logIn(tester);

      // 1. Header
      expect(find.text('Günaydın Acar 👋'), findsOneWidget);
      expect(find.text('Kulübündeki güncel duruma göz at.'), findsOneWidget);
      expect(
        find.byKey(const Key('home_notifications_button')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('home_avatar_button')), findsOneWidget);

      // 2. Motivational Banner
      expect(find.textContaining('Daha iyi bir'), findsOneWidget);
      expect(find.text('IEU Engineering for Good'), findsOneWidget);

      // 3. Metric Counter Grid
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Aktif Görev'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Gecikmiş'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('Tamamlanan'), findsOneWidget);

      // 4. Upcoming Tasks Section
      expect(find.text('Yaklaşan Görevler'), findsOneWidget);
      expect(find.text('Tümünü Gör'), findsOneWidget);
      expect(find.text('Etkinlik web sayfasını tamamla'), findsOneWidget);
      expect(find.text('Instagram post tasarımı'), findsOneWidget);
      expect(find.text('Sponsor listesi güncelleme'), findsOneWidget);
      expect(find.text('Yazılım'), findsOneWidget);
      expect(find.text('Sosyal Medya'), findsOneWidget);
      expect(find.text('Sponsorluk'), findsOneWidget);
      expect(find.text('Yüksek'), findsNWidgets(2));
      expect(find.text('Orta'), findsOneWidget);
    },
  );

  testWidgets(
    'toggling a task checkbox updates completion state and counters',
    (tester) async {
      await pumpApp(tester);
      await logIn(tester);

      expect(find.text('12'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);

      await tester.tap(find.byKey(const Key('task_checkbox_task-1')));
      await tester.pumpAndSettle();

      // Active decremented to 11, completed incremented to 9
      expect(find.text('11'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping a metric card navigates to Tasks filtered by that metric',
    (tester) async {
      await pumpApp(tester);
      await logIn(tester);

      await tester.tap(find.byKey(const Key('metric_overdue')));
      await tester.pumpAndSettle();

      expect(find.text('Görevlerim'), findsWidgets);
      expect(find.text('Kulüp tüzüğü revizyonu'), findsOneWidget);
    },
  );

  testWidgets('tapping notification bell opens Notifications screen', (
    tester,
  ) async {
    await pumpApp(tester);
    await logIn(tester);

    await tester.tap(find.byKey(const Key('home_notifications_button')));
    await tester.pumpAndSettle();

    expect(find.text('Bildirimler'), findsWidgets);
  });
}
