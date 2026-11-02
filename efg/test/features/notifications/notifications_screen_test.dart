import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openNotificationsScreen(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    await tester.tap(find.byKey(const Key('home_notifications_button')));
    await tester.pumpAndSettle();
  }

  testWidgets('Screen 8: renders Bildirimler header, filter tabs, and grouped timeline notifications', (tester) async {
    await openNotificationsScreen(tester);

    expect(find.text('Bildirimler'), findsOneWidget);

    // Filter tabs
    expect(find.byKey(const Key('notification_filter_all')), findsOneWidget);
    expect(find.byKey(const Key('notification_filter_tasks')), findsOneWidget);
    expect(find.byKey(const Key('notification_filter_announcements')), findsOneWidget);
    expect(find.byKey(const Key('notification_filter_system')), findsOneWidget);

    // Grouped headers
    expect(find.text('Bugün'), findsOneWidget);
    expect(find.text('Dün'), findsOneWidget);

    // Bugün items
    expect(find.text('Sana bir görev atandı'), findsOneWidget);
    expect(find.text('Etkinlik web sayfasını tamamla'), findsOneWidget);
    expect(find.text('1 saat önce'), findsOneWidget);

    expect(find.text('Görevinin teslim tarihine 1 gün kaldı'), findsOneWidget);
    expect(find.text('Afiş tasarımları'), findsOneWidget);
    expect(find.text('3 saat önce'), findsOneWidget);

    expect(find.text('Yeni bir duyuru paylaşıldı'), findsOneWidget);
    expect(find.text('Genel Kurul Toplantısı'), findsOneWidget);
    expect(find.text('5 saat önce'), findsOneWidget);

    // Dün items
    expect(find.text('Görevin tamamlandı olarak işaretlendi'), findsOneWidget);
    expect(find.text('Logo revizyonu'), findsOneWidget);
    expect(find.text('Ali Demir senin görevine yorum yaptı'), findsOneWidget);
    expect(find.text('API entegrasyonunu tamamladım.'), findsOneWidget);
    expect(find.text('1 gün önce'), findsNWidgets(2));
  });

  testWidgets('filtering by Duyurular shows only announcement notifications', (tester) async {
    await openNotificationsScreen(tester);

    final announcementsTab = find.byKey(const Key('notification_filter_announcements'));
    await tester.ensureVisible(announcementsTab);
    await tester.pumpAndSettle();
    await tester.tap(announcementsTab);
    await tester.pumpAndSettle();

    expect(find.text('Yeni bir duyuru paylaşıldı'), findsOneWidget);
    expect(find.text('Sana bir görev atandı'), findsNothing);
  });

  testWidgets('tapping a task notification deep-links to the associated Task Detail screen', (tester) async {
    await openNotificationsScreen(tester);

    await tester.tap(find.byKey(const Key('notification_tile_notif-1')));
    await tester.pumpAndSettle();

    expect(find.text('Görev Detayı'), findsOneWidget);
    expect(find.text('Etkinlik web sayfasını tamamla'), findsOneWidget);
  });
}

