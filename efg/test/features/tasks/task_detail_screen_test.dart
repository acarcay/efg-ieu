import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openTask1Detail(WidgetTester tester) async {
    await pumpApp(tester);
    await logIn(tester);
    // Tap "Etkinlik web sayfasını tamamla" (task-1) directly from Home Upcoming Tasks
    await tester.tap(find.byKey(const Key('upcoming_task_task-1')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'renders Screen 4 header, metadata rows, description, attachments, and subtasks',
    (tester) async {
      await openTask1Detail(tester);

      // 1. AppBar & Header
      expect(find.text('Görev Detayı'), findsOneWidget);
      expect(find.byKey(const Key('task_detail_menu')), findsOneWidget);
      expect(find.text('Etkinlik web sayfasını tamamla'), findsOneWidget);

      // 2. Metadata Table Rows
      expect(find.text('Durum'), findsOneWidget);
      expect(find.text('Yapılıyor'), findsOneWidget);
      expect(find.text('Öncelik'), findsOneWidget);
      expect(find.text('Yüksek'), findsOneWidget);
      expect(find.text('Son Tarih'), findsOneWidget);
      expect(find.text('3 Ekim 2024'), findsOneWidget);
      expect(find.text('Takım'), findsOneWidget);
      expect(find.text('Yazılım'), findsOneWidget);
      expect(find.text('Atanan Kişi'), findsOneWidget);
      expect(find.text('Acar Acay'), findsOneWidget);

      // 3. Description Card
      expect(find.text('Açıklama'), findsOneWidget);
      expect(
        find.textContaining(
          'Kulübümüzün etkinlik sayfası için yeni tasarımın frontend geliştirmesi',
        ),
        findsOneWidget,
      );

      // 4. Attachments (Ekler (2))
      expect(find.text('Ekler (2)'), findsOneWidget);
      expect(find.text('design_v2.fig'), findsOneWidget);
      expect(find.text('2.4 MB'), findsOneWidget);
      expect(find.text('requirements.pdf'), findsOneWidget);
      expect(find.text('1.1 MB'), findsOneWidget);

      // 5. Subtasks Checklist (Alt Görevler (3/5) %60)
      expect(find.text('Alt Görevler (3/5)'), findsOneWidget);
      expect(find.text('%60'), findsOneWidget);
      expect(find.text('UI tasarımını hazırla'), findsOneWidget);
      expect(find.text('API entegrasyonu'), findsOneWidget);
      expect(find.text('Frontend geliştirme'), findsOneWidget);

      final progressBar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('subtasks_progress_bar')),
      );
      expect(progressBar.value, closeTo(0.6, 0.001));
    },
  );

  testWidgets(
    'tapping a subtask updates count, percentage, and animates progress bar',
    (tester) async {
      await openTask1Detail(tester);

      expect(find.text('Alt Görevler (3/5)'), findsOneWidget);
      expect(find.text('%60'), findsOneWidget);

      // Toggle "Frontend geliştirme" (sub-3) from false -> true
      final sub3Finder = find.byKey(const Key('subtask_tile_sub-3'));
      await tester.ensureVisible(sub3Finder);
      await tester.pumpAndSettle();
      await tester.tap(sub3Finder);
      await tester.pumpAndSettle();

      expect(find.text('Alt Görevler (4/5)'), findsOneWidget);
      expect(find.text('%80'), findsOneWidget);

      final progressBar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('subtasks_progress_bar')),
      );
      expect(progressBar.value, closeTo(0.8, 0.001));
    },
  );

  testWidgets('PopupMenuButton displays Düzenle, Paylaş, and Sil actions', (
    tester,
  ) async {
    await openTask1Detail(tester);

    await tester.tap(find.byKey(const Key('task_detail_menu')));
    await tester.pumpAndSettle();

    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Paylaş'), findsOneWidget);
    expect(find.text('Sil'), findsOneWidget);

    await tester.tap(find.text('Paylaş'));
    await tester.pumpAndSettle();
    expect(find.textContaining('panoya kopyalandı'), findsOneWidget);
  });

  testWidgets('tapping Düzenle opens edit sheet and updates the task title', (
    tester,
  ) async {
    await openTask1Detail(tester);

    await tester.tap(find.byKey(const Key('task_detail_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Düzenle'));
    await tester.pumpAndSettle();

    expect(find.text('Görevi Düzenle'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('create_task_title')),
      'Güncellenen Görev Başlığı',
    );
    await tester.tap(find.byKey(const Key('create_task_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Güncellenen Görev Başlığı'), findsOneWidget);
  });
}
