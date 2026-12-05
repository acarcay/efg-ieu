import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openAnnouncementsTab(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Duyurular'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Screen 6: renders Duyurular header, filter chips, and announcement cards',
    (tester) async {
      await openAnnouncementsTab(tester);

      expect(find.text('Duyurular'), findsWidgets);

      // Filter chips
      expect(find.byKey(const Key('announcement_filter_all')), findsOneWidget);
      expect(
        find.byKey(const Key('announcement_filter_general')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('announcement_filter_team')), findsOneWidget);
      expect(
        find.byKey(const Key('announcement_filter_important')),
        findsOneWidget,
      );

      // Card 1
      expect(find.text('Genel Kurul Toplantısı'), findsOneWidget);
      expect(find.text('1 Ekim 2024 · Yönetim'), findsOneWidget);
      expect(
        find.textContaining(
          'Kulübümüzün genel kurul toplantısı 4 Ekim Cuma günü saat 18:00\'da',
        ),
        findsOneWidget,
      );
      expect(find.text('12'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      // Card 2
      expect(find.text('Yeni Üye Başvuruları Açıldı'), findsOneWidget);
      expect(find.text('30 Eylül 2024 · İK'), findsOneWidget);
      expect(
        find.textContaining(
          '2024-2025 dönemi yeni üye başvuruları açılmıştır.',
        ),
        findsOneWidget,
      );
      expect(find.text('8'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping like button optimistically toggles like state and counter',
    (tester) async {
      await openAnnouncementsTab(tester);

      expect(find.text('12'), findsOneWidget);

      await tester.tap(find.byKey(const Key('announcement_like_ann-1')));
      await tester.pumpAndSettle();
      expect(find.text('13'), findsOneWidget);

      await tester.tap(find.byKey(const Key('announcement_like_ann-1')));
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
    },
  );

  testWidgets('filtering by Önemli shows only urgent announcements', (
    tester,
  ) async {
    await openAnnouncementsTab(tester);

    final importantChip = find.byKey(
      const Key('announcement_filter_important'),
    );
    await tester.ensureVisible(importantChip);
    await tester.pumpAndSettle();
    await tester.tap(importantChip);
    await tester.pumpAndSettle();

    expect(find.text('Genel Kurul Toplantısı'), findsOneWidget);
    expect(find.text('Yeni Üye Başvuruları Açıldı'), findsNothing);
  });

  testWidgets('FAB opens sheet and publishes a new announcement', (
    tester,
  ) async {
    await openAnnouncementsTab(tester);

    await tester.tap(find.byKey(const Key('announcements_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('create_announcement_title')),
      'Hackathon Kayıtları Başladı',
    );
    await tester.enterText(
      find.byKey(const Key('create_announcement_content')),
      '48 saatlik yazılım maratonu için takımını kur ve hemen başvur!',
    );
    await tester.tap(find.byKey(const Key('create_announcement_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Hackathon Kayıtları Başladı'), findsOneWidget);
  });

  testWidgets(
    'tapping comment button opens comments bottom sheet and adds a comment',
    (tester) async {
      await openAnnouncementsTab(tester);

      await tester.tap(find.byKey(const Key('announcement_comment_ann-1')));
      await tester.pumpAndSettle();

      expect(find.text('Yorumlar (0)'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('announcement_comment_input')),
        'Harika haber, oradayız!',
      );
      await tester.tap(find.byKey(const Key('announcement_comment_send')));
      await tester.pumpAndSettle();

      expect(find.text('Yorumlar (1)'), findsOneWidget);
      expect(find.text('Harika haber, oradayız!'), findsOneWidget);
    },
  );
}
