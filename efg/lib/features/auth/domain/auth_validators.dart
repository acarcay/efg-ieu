/// Form validators for auth. Return `null` when valid, otherwise a Turkish message.
abstract final class AuthValidators {
  /// Accepts any `*.edu.tr` address, e.g. `ad.soyad@ieu.edu.tr`, `no@std.ieu.edu.tr`.
  static final RegExp _institutionalEmail = RegExp(
    r'^[a-z0-9._%+\-]+@([a-z0-9\-]+\.)*edu\.tr$',
    caseSensitive: false,
  );

  static final RegExp _anyEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const int minPasswordLength = 6;

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ad soyad gerekli.';
    final parts = v.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length < 2 || v.length < 4) {
      return 'Lütfen adınızı ve soyadınızı girin.';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'E-posta adresi gerekli.';
    if (!_anyEmail.hasMatch(v)) return 'Geçerli bir e-posta adresi girin.';
    if (!_institutionalEmail.hasMatch(v)) {
      return 'Lütfen üniversite e-postanızı kullanın (ör. ad.soyad@ieu.edu.tr).';
    }
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Şifre gerekli.';
    if (v.length < minPasswordLength) return 'Şifre en az $minPasswordLength karakter olmalı.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'Şifre tekrarı gerekli.';
    if (v != password) return 'Şifreler eşleşmiyor.';
    return null;
  }
}

