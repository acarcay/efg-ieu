import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openTeamsTab(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Takımlar')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Screen 5: renders all 6 club teams with member counts, stacked avatars, and CircularPercentIndicator', (tester) async {
    await openTeamsTab(tester);

    expect(find.text('Takımlar'), findsWidgets);
    expect(find.byKey(const Key('teams_add_button')), findsOneWidget);

    expect(find.text('Sosyal Medya Takımı'), findsOneWidget);
    expect(find.text('9 üye'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);

    expect(find.text('Etkinlik Takımı'), findsOneWidget);
    expect(find.text('Sosyal Proje Takımı'), findsOneWidget);
    expect(find.text('İş Birliği Takımı'), findsOneWidget);
    expect(find.text('Denetim Kurulu'), findsOneWidget);
    expect(find.text('Sponsorluk ve Finansman Takımı'), findsOneWidget);
  });

  testWidgets('Screen 7: tapping a team card opens Team Detail with hero header, 5 tabs, Hakkında, and members', (tester) async {
    await openTeamsTab(tester);

    await tester.tap(find.byKey(const Key('team_card_social-media')));
    await tester.pumpAndSettle();

    // Hero Header
    expect(find.text('Sosyal Medya Takımı'), findsOneWidget);
    expect(find.text('9 üye'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);

    // 5 Tabs
    for (final tab in ['Genel', 'Görevler', 'Üyeler', 'Duyurular', 'Dosyalar']) {
      expect(
        find.descendant(of: find.byType(TabBar), matching: find.text(tab)),
        findsOneWidget,
      );
    }

    // Genel Tab Content
    expect(find.text('Hakkında'), findsOneWidget);
    expect(
      find.textContaining('Kulübün dijital mecralardaki iletişim stratejisini'),
      findsOneWidget,
    );
    expect(find.text('Takım Üyeleri'), findsOneWidget);
    expect(find.text('Tümünü Gör'), findsOneWidget);

    // Team Members
    expect(find.text('Acar Acay'), findsOneWidget);
    expect(find.text('👑 Takım Yöneticisi'), findsOneWidget);
    expect(find.text('Ali Demir'), findsOneWidget);
    expect(find.text('Zeynep Kaya'), findsOneWidget);
    expect(find.text('Üye'), findsNWidgets(2));
  });

  testWidgets('Screen 7: switching to Görevler tab lists the team tasks', (tester) async {
    await openTeamsTab(tester);
    await tester.tap(find.byKey(const Key('team_card_social-media')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text('Görevler')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Etkinlik duyuru postu'), findsOneWidget);
  });
}
