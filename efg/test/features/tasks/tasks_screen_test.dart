import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openTasksTab(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Görevler')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders filter pills with counts and grouped task sections', (tester) async {
    await openTasksTab(tester);

    // Filter pills matching Screen 3
    expect(find.text('Tümü (12)'), findsOneWidget);
    expect(find.text('Bugün (3)'), findsOneWidget);
    expect(find.text('Yaklaşan (5)'), findsOneWidget);

    // Grouped sections and tasks from Screen 3
    expect(find.text('Bugün'), findsWidgets);
    expect(find.text('Yarın'), findsWidgets);
    expect(find.text('Sponsor listesi güncelleme'), findsOneWidget);
    expect(find.text('Etkinlik duyuru postu'), findsOneWidget);
    expect(find.text('Toplantı notlarını düzenle'), findsOneWidget);
    expect(find.text('Etkinlik web sayfasını tamamla'), findsOneWidget);
    expect(find.text('Afiş tasarımları'), findsOneWidget);
  });

  testWidgets('filtering by Bugün (3) shows only today tasks', (tester) async {
    await openTasksTab(tester);

    await tester.tap(find.byKey(const Key('filter_pill_today')));
    await tester.pumpAndSettle();

    expect(find.text('Sponsor listesi güncelleme'), findsOneWidget);
    expect(find.text('Etkinlik duyuru postu'), findsOneWidget);
    expect(find.text('Toplantı notlarını düzenle'), findsOneWidget);
    expect(find.text('Afiş tasarımları'), findsNothing);
  });

  testWidgets('expanding search filters tasks and shows empty state when no match', (tester) async {
    await openTasksTab(tester);

    await tester.tap(find.byKey(const Key('tasks_search_toggle')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('tasks_search_field')), 'Afiş');
    await tester.pumpAndSettle();
    expect(find.text('Afiş tasarımları'), findsOneWidget);
    expect(find.text('Sponsor listesi güncelleme'), findsNothing);

    await tester.enterText(find.byKey(const Key('tasks_search_field')), 'bulunamayacak_kelime_xyz');
    await tester.pumpAndSettle();
    expect(find.text('Görev bulunamadı'), findsOneWidget);
  });

  testWidgets('FAB opens Quick Task Creation sheet and creates a new task', (tester) async {
    await openTasksTab(tester);

    await tester.tap(find.byKey(const Key('tasks_fab')));
    await tester.pumpAndSettle();

    expect(find.text('Yeni Görev Oluştur'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('create_task_title')),
      'Hackathon jüri listesini tamamla',
    );
    await tester.tap(find.byKey(const Key('priority_high')));
    await tester.tap(find.byKey(const Key('create_task_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Hackathon jüri listesini tamamla'), findsOneWidget);
    expect(find.text('Tümü (13)'), findsOneWidget);
  });

  testWidgets('tapping a task card navigates to Task Detail screen', (tester) async {
    await openTasksTab(tester);

    await tester.tap(find.byKey(const Key('task_card_task-3')));
    await tester.pumpAndSettle();

    expect(find.text('Görev Detayı'), findsOneWidget);
    expect(find.text('Sponsor listesi güncelleme'), findsOneWidget);
  });
}

