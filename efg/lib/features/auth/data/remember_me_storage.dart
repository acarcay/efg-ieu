import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/storage/storage_providers.dart';

final rememberMeStorageProvider = Provider<RememberMeStorage>(
  (ref) => RememberMeStorage(ref.watch(secureStorageProvider)),
);

/// Remembered login preferences, kept in the platform keychain / keystore.
///
/// The password itself is never stored — "Beni hatırla" keeps the e-mail
/// pre-filled and keeps the session token alive across app restarts.
class RememberMeStorage {
  RememberMeStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _rememberKey = 'remember_me';
  static const _emailKey = 'remembered_email';

  Future<bool> isEnabled() async => await _storage.read(key: _rememberKey) == 'true';

  Future<String?> readEmail() => _storage.read(key: _emailKey);

  Future<void> save({required bool remember, required String email}) async {
    if (remember) {
      await _storage.write(key: _rememberKey, value: 'true');
      await _storage.write(key: _emailKey, value: email);
    } else {
      await clear();
    }
  }

  Future<void> clear() async {
    await _storage.delete(key: _rememberKey);
    await _storage.delete(key: _emailKey);
  }
}

