import 'package:efg/features/auth/domain/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.email', () {
    test('accepts institutional addresses', () {
      for (final email in [
        'acar.acay@ieu.edu.tr',
        'ACAR@IUE.EDU.TR',
        '20201234@std.ieu.edu.tr',
        'someone@metu.edu.tr',
        '  padded@ieu.edu.tr  ',
      ]) {
        expect(AuthValidators.email(email), isNull, reason: email);
      }
    });

    test('rejects empty, malformed and non-university addresses', () {
      expect(AuthValidators.email(''), 'E-posta adresi gerekli.');
      expect(AuthValidators.email(null), 'E-posta adresi gerekli.');
      expect(AuthValidators.email('not-an-email'), 'Geçerli bir e-posta adresi girin.');
      expect(AuthValidators.email('a@gmail.com'), contains('üniversite e-postanızı'));
      expect(AuthValidators.email('a@ieu.edu.tr.evil.com'), contains('üniversite e-postanızı'));
      expect(AuthValidators.email('a@fakeedu.tr'), contains('üniversite e-postanızı'));
    });
  });

  group('AuthValidators.fullName', () {
    test('requires at least first and last name', () {
      expect(AuthValidators.fullName(''), 'Ad soyad gerekli.');
      expect(AuthValidators.fullName(null), 'Ad soyad gerekli.');
      expect(AuthValidators.fullName('Acar'), 'Lütfen adınızı ve soyadınızı girin.');
      expect(AuthValidators.fullName('Acar Acay'), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('requires a value of minimum length', () {
      expect(AuthValidators.password(''), 'Şifre gerekli.');
      expect(AuthValidators.password('12345'), contains('en az 6'));
      expect(AuthValidators.password('123456'), isNull);
    });
  });

  group('AuthValidators.confirmPassword', () {
    test('checks that confirmation matches password', () {
      expect(AuthValidators.confirmPassword('', '123456'), 'Şifre tekrarı gerekli.');
      expect(AuthValidators.confirmPassword('654321', '123456'), 'Şifreler eşleşmiyor.');
      expect(AuthValidators.confirmPassword('123456', '123456'), isNull);
    });
  });
}

