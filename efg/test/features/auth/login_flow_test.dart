import 'package:efg/features/auth/data/mock_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  Finder navLabel(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('cold start without a session lands on the login screen', (tester) async {
    await pumpApp(tester);

    expect(find.text('Birlikte üret, birlikte geliştir.'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Kayıt Ol'), findsOneWidget);
    expect(find.text('Google ile giriş yap'), findsNothing);
    expect(find.text('Beni hatırla'), findsOneWidget);
    expect(find.text('Şifremi unuttum?'), findsOneWidget);
    expect(find.text('İzmir Ekonomi Üniversitesi'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('shows validation errors and does not submit', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('E-posta adresi gerekli.'), findsOneWidget);
    expect(find.text('Şifre gerekli.'), findsOneWidget);

    await logIn(tester, email: 'someone@gmail.com', password: '123');
    expect(find.textContaining('üniversite e-postanızı'), findsOneWidget);
    expect(find.textContaining('en az 6'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('wrong credentials show an error snackbar', (tester) async {
    await pumpApp(tester);

    await logIn(tester, password: MockAuthRepository.rejectedPassword);

    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await pumpApp(tester);

    TextField passwordField() => tester.widget<TextField>(
          find.descendant(of: find.byKey(const Key('login_password')), matching: find.byType(TextField)),
        );

    expect(passwordField().obscureText, isTrue);
    await tester.tap(find.byTooltip('Şifreyi göster'));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);
  });

  testWidgets('valid login opens the 5-tab shell; logout returns to login', (tester) async {
    await pumpApp(tester);
    await logIn(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in ['Ana Sayfa', 'Görevler', 'Takımlar', 'Duyurular', 'Profil']) {
      expect(navLabel(label), findsOneWidget);
    }

    await tester.tap(navLabel('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_menu_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const Key('login_submit')), findsOneWidget);
  });

  testWidgets('"Beni hatırla" stores the e-mail in secure storage, never the password', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('login_remember')));
    await logIn(tester, email: 'Acar.Acay@ieu.edu.tr', password: 'secret123');

    final stored = await const FlutterSecureStorage().readAll();
    expect(stored['remember_me'], 'true');
    expect(stored['remembered_email'], 'acar.acay@ieu.edu.tr');
    expect(stored.values, isNot(contains('secret123')));
    expect(stored['access_token'], isNotNull);
  });

  testWidgets('remembered session is restored on cold start', (tester) async {
    await pumpApp(
      tester,
      secureStorage: {'remember_me': 'true', 'remembered_email': 'a@ieu.edu.tr', 'access_token': 't'},
    );

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('token without "Beni hatırla" is discarded on cold start', (tester) async {
    await pumpApp(tester, secureStorage: {'access_token': 't'});

    expect(find.byType(NavigationBar), findsNothing);
    expect(await const FlutterSecureStorage().read(key: 'access_token'), isNull);
  });

  testWidgets('remembered e-mail is pre-filled after logout', (tester) async {
    await pumpApp(tester, secureStorage: {'remember_me': 'true', 'remembered_email': 'a@ieu.edu.tr'});

    final field = tester.widget<TextField>(
      find.descendant(of: find.byKey(const Key('login_email')), matching: find.byType(TextField)),
    );
    expect(field.controller!.text, 'a@ieu.edu.tr');
  });

  testWidgets('forgot password flow sends a reset link', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('login_email')), 'acar.acay@ieu.edu.tr');

    await tester.tap(find.text('Şifremi unuttum?'));
    await tester.pumpAndSettle();
    expect(find.text('Şifreni mi unuttun?'), findsOneWidget);

    await tester.tap(find.text('Bağlantı Gönder'));
    await tester.pumpAndSettle();
    expect(find.text('E-postanı kontrol et'), findsOneWidget);
    expect(find.textContaining('acar.acay@ieu.edu.tr'), findsOneWidget);
  });

  testWidgets('register flow validates fields and signs in as member', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('login_register_link')));
    await tester.pumpAndSettle();
    expect(find.text('Hesap Oluştur'), findsOneWidget);

    // Validation check
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Ad soyad gerekli.'), findsOneWidget);
    expect(find.text('E-posta adresi gerekli.'), findsOneWidget);

    // Valid registration
    await tester.enterText(find.byKey(const Key('register_full_name')), 'Deniz Kaya');
    await tester.enterText(find.byKey(const Key('register_email')), 'deniz.kaya@std.ieu.edu.tr');
    await tester.enterText(find.byKey(const Key('register_password')), 'secret123');
    await tester.enterText(find.byKey(const Key('register_confirm_password')), 'secret123');
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('register flow shows email verification state when confirmation is required', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('login_register_link')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('register_full_name')), 'Sıla Yılmaz');
    await tester.enterText(
      find.byKey(const Key('register_email')),
      MockAuthRepository.verificationEmail,
    );
    await tester.enterText(find.byKey(const Key('register_password')), 'secret123');
    await tester.enterText(find.byKey(const Key('register_confirm_password')), 'secret123');
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(find.text('E-postanı doğrula'), findsOneWidget);
    expect(find.textContaining(MockAuthRepository.verificationEmail), findsOneWidget);
  });
}

