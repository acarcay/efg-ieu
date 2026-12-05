import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Future<void> openProfileTab(WidgetTester tester) async {
    await pumpApp(
      tester,
      secureStorage: {
        'remember_me': 'true',
        'remembered_email': 'acar.acay@ieu.edu.tr',
        'access_token': 'mock-token',
      },
    );

    final profileTab = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profil'),
    );
    await tester.tap(profileTab);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'renders blue gradient header, floating stats card, and settings menu items',
    (tester) async {
      await openProfileTab(tester);

      // 1. Blue Gradient Header with user name, club role, and Düzenle button
      expect(find.byKey(const Key('profile_gradient_header')), findsOneWidget);
      expect(find.text('Acar Acay'), findsOneWidget);
      expect(find.text('Yazılım Takımı · Takım Yöneticisi'), findsOneWidget);
      expect(find.byKey(const Key('profile_edit_button')), findsOneWidget);
      expect(find.text('Düzenle'), findsOneWidget);

      // 2. Floating Statistics Card (4 columns computed dynamically from live tasks & teams)
      expect(find.byKey(const Key('profile_stats_card')), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('Aktif Görev'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Tamamlanan'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('Takım'), findsOneWidget);
      expect(find.text('Takım Başkanı'), findsOneWidget);
      expect(find.text('Rol'), findsOneWidget);

      // 3. Settings Menu Options
      expect(find.byKey(const Key('profile_menu_info')), findsOneWidget);
      expect(find.text('Profil Bilgileri'), findsOneWidget);

      expect(
        find.byKey(const Key('profile_menu_notifications')),
        findsOneWidget,
      );
      expect(find.text('Bildirim Ayarları'), findsOneWidget);

      expect(find.byKey(const Key('profile_menu_appearance')), findsOneWidget);
      expect(find.text('Görünüm'), findsOneWidget);
      expect(find.text('Açık'), findsOneWidget);

      expect(find.byKey(const Key('profile_menu_help')), findsOneWidget);
      expect(find.text('Yardım & Destek'), findsOneWidget);

      expect(find.byKey(const Key('profile_menu_privacy')), findsOneWidget);
      expect(find.text('Gizlilik Politikası & KVKK'), findsOneWidget);

      expect(find.byKey(const Key('profile_menu_logout')), findsOneWidget);
      expect(find.text('Çıkış Yap'), findsOneWidget);

      expect(
        find.byKey(const Key('profile_menu_delete_account')),
        findsOneWidget,
      );
      expect(find.text('Hesabı Sil'), findsOneWidget);
    },
  );

  testWidgets('tapping Görünüm allows switching between Açık and Koyu mode', (
    tester,
  ) async {
    await openProfileTab(tester);

    expect(find.text('Açık'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_menu_appearance')));
    await tester.pumpAndSettle();

    expect(find.text('Görünüm Seçimi'), findsOneWidget);
    await tester.tap(find.byKey(const Key('appearance_option_dark')));
    await tester.pumpAndSettle();

    expect(find.text('Koyu'), findsOneWidget);
  });

  testWidgets(
    'tapping Çıkış Yap opens confirmation dialog and clears token on confirm',
    (tester) async {
      await openProfileTab(tester);

      // Open confirmation dialog
      await tester.tap(find.byKey(const Key('profile_menu_logout')));
      await tester.pumpAndSettle();

      expect(
        find.text('Hesabınızdan çıkış yapmak istediğinize emin misiniz?'),
        findsOneWidget,
      );

      // Cancel keeps user on Profile
      await tester.tap(find.byKey(const Key('logout_cancel_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile_gradient_header')), findsOneWidget);

      // Confirm signs out and clears access token from secure storage
      await tester.tap(find.byKey(const Key('profile_menu_logout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_submit')), findsOneWidget);
      expect(
        await const FlutterSecureStorage().read(key: 'access_token'),
        isNull,
      );
    },
  );

  testWidgets(
    'tapping Hesabı Sil opens confirmation dialog and deletes session on confirm',
    (tester) async {
      await openProfileTab(tester);

      final deleteTile = find.byKey(const Key('profile_menu_delete_account'));
      await tester.ensureVisible(deleteTile);
      await tester.pumpAndSettle();
      await tester.tap(deleteTile);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Hesabınızı ve kulüp profil verilerinizi kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        findsOneWidget,
      );

      // Cancel keeps user on Profile
      await tester.tap(find.byKey(const Key('delete_account_cancel_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile_gradient_header')), findsOneWidget);

      // Confirm deletes account and clears stored credentials
      await tester.ensureVisible(deleteTile);
      await tester.pumpAndSettle();
      await tester.tap(deleteTile);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_account_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_submit')), findsOneWidget);
      expect(
        await const FlutterSecureStorage().read(key: 'access_token'),
        isNull,
      );
    },
  );
}
